#!/usr/bin/env node
/**
 * Mac のメモリ逼迫（スワップ・圧縮メモリ）の内訳を集計し、止める候補を出す。
 * 何も止めない。読み取り専用のコマンド（sysctl・top・ps・lsof・simctl・watchman）だけを使う。
 *
 * 使い方: node memory-report.mjs [--json]
 */
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';

/** 長時間起動のままの claude セッションとみなす秒数（3日） */
export const STALE_SECONDS = 3 * 24 * 3600;

/**
 * top の MEM 列（例: "5597M", "12K", "2G", "512M+"）を MB に変換する。
 * @param {string} s
 * @returns {number}
 */
export function parseMem(s) {
  const m = /^([\d.]+)([BKMG])?[+-]?$/.exec(String(s).trim());
  if (!m) return 0;
  const n = Number(m[1]);
  const unit = { B: 1 / 1048576, K: 1 / 1024, M: 1, G: 1024 }[m[2] ?? 'B'];
  return n * unit;
}

/**
 * ps の etime（"dd-hh:mm:ss" / "hh:mm:ss" / "mm:ss"）を秒に変換する。
 * @param {string} s
 * @returns {number}
 */
export function parseEtime(s) {
  const [d, rest] = s.includes('-') ? s.split('-') : ['0', s];
  const parts = rest.split(':').map(Number);
  while (parts.length < 3) parts.unshift(0);
  const [h, mi, se] = parts;
  return Number(d) * 86400 + h * 3600 + mi * 60 + se;
}

/**
 * `sysctl vm.swapusage` の出力から総量と使用量（MB）を取り出す。
 * @param {string} text
 * @returns {{totalMB: number, usedMB: number}}
 */
export function parseSwap(text) {
  const total = /total = ([\d.]+)M/.exec(text);
  const used = /used = ([\d.]+)M/.exec(text);
  return { totalMB: total ? Number(total[1]) : 0, usedMB: used ? Number(used[1]) : 0 };
}

/**
 * `top -l 1 -stats pid,mem,command` の出力を pid→MB の Map にする。
 * @param {string} text
 * @returns {Map<number, number>}
 */
export function parseTop(text) {
  const map = new Map();
  for (const line of text.split('\n')) {
    const m = /^\s*(\d+)\s+(\S+)\s/.exec(line);
    if (m) map.set(Number(m[1]), parseMem(m[2]));
  }
  return map;
}

/**
 * `ps -axo pid=,etime=,command=` の出力を行ごとのオブジェクトにする。
 * @param {string} text
 * @returns {{pid: number, etime: string, command: string}[]}
 */
export function parsePs(text) {
  const rows = [];
  for (const line of text.split('\n')) {
    const m = /^\s*(\d+)\s+(\S+)\s+(.*)$/.exec(line);
    if (m) rows.push({ pid: Number(m[1]), etime: m[2], command: m[3] });
  }
  return rows;
}

/**
 * プロセスの起動コマンドから分類を決める。上から順に最初に当たったものを使う。
 * @param {string} command
 * @returns {string}
 */
export function classify(command) {
  if (/\/CoreSimulator\/|\/Simulator\.app\/|launchd_sim/.test(command)) return 'simulator';
  if (/next-server|\bvite\b|webpack|\bmetro\b|expo start|storybook|astro dev|nuxt dev/.test(command)) return 'devServer';
  if (/\bwatchman\b/.test(command)) return 'watchman';
  if (/^(\S*\/)?claude(\s|$)/.test(command)) return 'claude';
  if (/\/Xcode\.app\/|xcodebuild|DTServiceHub|DeviceHub|swift-frontend/.test(command)) return 'xcode';
  if (/Google Chrome|\/Dia\.app\/|Safari|Arc\.app|Browser Helper/.test(command)) return 'browser';
  if (/\/Orca\.app\/|Orca Agents/.test(command)) return 'orca';
  if (/\bnode\b/.test(command)) return 'nodeOther';
  return 'other';
}

/**
 * `xcrun simctl list devices booted` の出力から起動中の端末を取り出す。
 * @param {string} text
 * @returns {{name: string, udid: string}[]}
 */
export function parseBootedSims(text) {
  const sims = [];
  for (const line of text.split('\n')) {
    const m = /^\s*(.+?) \(([0-9A-F-]{36})\) \(Booted\)/.exec(line);
    if (m) sims.push({ name: m[1], udid: m[2] });
  }
  return sims;
}

/**
 * 集計の本体。外部コマンドの出力を受け取り、分類別の合計と止める候補を返す。
 * @param {{top: string, ps: string, swap: string, sims: string, watchRoots: number|null, cwdOf: (pid:number)=>string}} input
 */
export function buildReport({ top, ps, swap, sims, watchRoots, cwdOf }) {
  const mem = parseTop(top);
  const procs = parsePs(ps).map((p) => ({
    ...p,
    mb: mem.get(p.pid) ?? 0,
    group: classify(p.command),
    seconds: parseEtime(p.etime),
  }));

  const groups = {};
  for (const p of procs) {
    groups[p.group] ??= { mb: 0, count: 0 };
    groups[p.group].mb += p.mb;
    groups[p.group].count += 1;
  }

  // xcodebuild や simctl の起動コマンドに UDID が出ている端末はテストなどで使用中とみなす
  const busyText = procs
    .filter((p) => /xcodebuild|simctl|swift-test|maestro|detox/.test(p.command))
    .map((p) => p.command)
    .join('\n');
  const bootedSims = parseBootedSims(sims).map((s) => ({ ...s, inUse: busyText.includes(s.udid) }));

  const devServers = procs
    .filter((p) => p.group === 'devServer')
    .sort((a, b) => b.mb - a.mb)
    .map((p) => ({ pid: p.pid, mb: Math.round(p.mb), etime: p.etime, command: p.command.slice(0, 80), cwd: cwdOf(p.pid) }));

  const staleClaude = procs
    .filter((p) => p.group === 'claude' && p.seconds >= STALE_SECONDS)
    .sort((a, b) => b.seconds - a.seconds)
    .map((p) => ({ pid: p.pid, mb: Math.round(p.mb), etime: p.etime }));

  const watchmanMB = Math.round(groups.watchman?.mb ?? 0);

  const topProcs = [...procs]
    .sort((a, b) => b.mb - a.mb)
    .slice(0, 10)
    .map((p) => ({ pid: p.pid, mb: Math.round(p.mb), etime: p.etime, group: p.group, command: p.command.slice(0, 90) }));

  return {
    swap: parseSwap(swap),
    groups: Object.fromEntries(
      Object.entries(groups)
        .sort((a, b) => b[1].mb - a[1].mb)
        .map(([k, v]) => [k, { mb: Math.round(v.mb), count: v.count }]),
    ),
    bootedSims,
    devServers,
    watchman: { mb: watchmanMB, roots: watchRoots },
    staleClaude,
    topProcs,
  };
}

const GROUP_LABEL = {
  simulator: 'シミュレーター',
  devServer: '開発サーバー',
  watchman: 'watchman',
  claude: 'claude セッション',
  xcode: 'Xcode 関連',
  browser: 'ブラウザ',
  orca: 'Orca',
  nodeOther: 'node（その他）',
  other: 'その他',
};

/**
 * 人が読む形の文面にする。
 * @param {ReturnType<typeof buildReport>} r
 * @returns {string}
 */
export function formatReport(r) {
  const gb = (mb) => `${(mb / 1024).toFixed(1)}GB`;
  const lines = [];
  lines.push(`スワップ: ${gb(r.swap.usedMB)} / ${gb(r.swap.totalMB)}`);
  lines.push('', '分類別（圧縮分を含む）:');
  for (const [k, v] of Object.entries(r.groups)) {
    lines.push(`  ${GROUP_LABEL[k] ?? k}: ${gb(v.mb)}（${v.count}個）`);
  }
  lines.push('', '個別の上位10:');
  for (const p of r.topProcs) lines.push(`  PID ${p.pid} ${gb(p.mb)} ${p.etime} ${p.command}`);
  lines.push('', `起動中のシミュレーター: ${r.bootedSims.length}台`);
  for (const s of r.bootedSims) lines.push(`  ${s.name} ${s.udid}${s.inUse ? ' ［使用中］' : ''}`);
  lines.push('', `開発サーバー: ${r.devServers.length}個`);
  for (const d of r.devServers) lines.push(`  PID ${d.pid} ${gb(d.mb)} ${d.etime} ${d.cwd || '(cwd 不明)'}`);
  lines.push('', `watchman: ${gb(r.watchman.mb)}、監視 ${r.watchman.roots ?? '?'}フォルダ`);
  lines.push('', `3日以上前からの claude セッション: ${r.staleClaude.length}個`);
  for (const c of r.staleClaude) lines.push(`  PID ${c.pid} ${gb(c.mb)} ${c.etime}`);
  return lines.join('\n');
}

/** コマンドを実行して標準出力を返す。失敗したら空文字。 */
function run(cmd, args) {
  try {
    return execFileSync(cmd, args, { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024, stdio: ['ignore', 'pipe', 'ignore'] });
  } catch {
    return '';
  }
}

function main() {
  const watchList = run('watchman', ['watch-list']);
  let watchRoots = null;
  try {
    watchRoots = JSON.parse(watchList).roots.length;
  } catch {
    watchRoots = null;
  }
  const report = buildReport({
    top: run('top', ['-l', '1', '-o', 'mem', '-stats', 'pid,mem,command']),
    ps: run('ps', ['-axo', 'pid=,etime=,command=']),
    swap: run('sysctl', ['vm.swapusage']),
    sims: run('xcrun', ['simctl', 'list', 'devices', 'booted']),
    watchRoots,
    cwdOf: (pid) =>
      run('lsof', ['-a', '-p', String(pid), '-d', 'cwd', '-Fn'])
        .split('\n')
        .find((l) => l.startsWith('n'))
        ?.slice(1) ?? '',
  });
  process.stdout.write(process.argv.includes('--json') ? JSON.stringify(report, null, 2) + '\n' : formatReport(report) + '\n');
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) main();
