/**
 * memory-report.mjs のテスト。確認すること:
 * - top の MEM 列の単位変換（B/K/M/G と末尾の +/-）
 * - ps の etime の秒換算（日付つき・時なし）
 * - sysctl vm.swapusage の読み取り
 * - プロセスの分類（シミュレーター内の node を開発サーバーに数えない、など）
 * - テストなどで使用中のシミュレーターの判定
 * - 3日以上前からの claude セッションの抽出
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseMem, parseEtime, parseSwap, classify, buildReport } from './memory-report.mjs';

test('parseMem: 単位を MB に揃える', () => {
  assert.equal(parseMem('5597M'), 5597);
  assert.equal(parseMem('2G'), 2048);
  assert.equal(parseMem('512K'), 0.5);
  assert.equal(parseMem('300M+'), 300);
  assert.equal(parseMem('abc'), 0);
});

test('parseEtime: 秒に換算する', () => {
  assert.equal(parseEtime('01-21:50:08'), 86400 + 21 * 3600 + 50 * 60 + 8);
  assert.equal(parseEtime('07:19:16'), 7 * 3600 + 19 * 60 + 16);
  assert.equal(parseEtime('00:22'), 22);
});

test('parseSwap: 総量と使用量を読む', () => {
  const s = parseSwap('vm.swapusage: total = 39936.00M  used = 38701.31M  free = 1234.69M  (encrypted)');
  assert.deepEqual(s, { totalMB: 39936, usedMB: 38701.31 });
});

test('classify: 分類の優先順位', () => {
  assert.equal(classify('next-server (v16.5.1)'), 'devServer');
  // シミュレーターの中で動くプロセスは開発サーバーより先にシミュレーターとして数える
  assert.equal(classify('/Users/x/Library/Developer/CoreSimulator/Devices/ABC/data/node metro'), 'simulator');
  assert.equal(classify('/opt/homebrew/bin/watchman --foreground'), 'watchman');
  assert.equal(classify('claude --resume 123'), 'claude');
  assert.equal(classify('/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild test'), 'xcode');
  assert.equal(classify('/Applications/Orca.app/Contents/MacOS/Orca'), 'orca');
  assert.equal(classify('/usr/sbin/cfprefsd agent'), 'other');
});

const UDID_BUSY = 'E949ABC0-3CE9-4070-9EB5-09463A27EE80';
const UDID_IDLE = '922FEB92-41F8-4EE9-8544-E567123CD87D';

function fixture() {
  return {
    top: ['PID    MEM   COMMAND', '100  5597M next-server', '200  3153M watchman', '300  320M  claude', '400  100M  claude', '500  2490M Simulator'].join('\n'),
    ps: [
      '100 01-21:50:08 next-server (v16.5.1)',
      '200 19-01:07:56 /opt/homebrew/bin/watchman --foreground',
      '300 17-04:02:38 claude --resume a',
      '400 08:22 claude --resume b',
      '500 02:00:00 /Applications/Xcode.app/Contents/Developer/Applications/Simulator.app/Contents/MacOS/Simulator',
      `600 24:58 /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild test -destination id=${UDID_BUSY}`,
    ].join('\n'),
    swap: 'vm.swapusage: total = 39936.00M  used = 38701.31M  free = 1234.69M',
    sims: [
      '== Devices ==',
      '-- iOS 27.2 --',
      `    iPhone 17e (${UDID_BUSY}) (Booted) `,
      `    iPhone 17 Pro (${UDID_IDLE}) (Booted) `,
    ].join('\n'),
    watchRoots: 44,
    cwdOf: (pid) => (pid === 100 ? '/tmp/portfolio' : ''),
  };
}

test('buildReport: 使用中のシミュレーターに印を付ける', () => {
  const r = buildReport(fixture());
  assert.deepEqual(
    r.bootedSims.map((s) => [s.udid, s.inUse]),
    [
      [UDID_BUSY, true],
      [UDID_IDLE, false],
    ],
  );
});

test('buildReport: 開発サーバーと古い claude セッションを拾う', () => {
  const r = buildReport(fixture());
  assert.deepEqual(r.devServers.map((d) => [d.pid, d.mb, d.cwd]), [[100, 5597, '/tmp/portfolio']]);
  assert.deepEqual(r.staleClaude.map((c) => c.pid), [300]);
  assert.equal(r.watchman.mb, 3153);
  assert.equal(r.watchman.roots, 44);
  assert.equal(r.groups.claude.count, 2);
  assert.deepEqual(r.topProcs.map((p) => p.pid).slice(0, 2), [100, 200]);
});
