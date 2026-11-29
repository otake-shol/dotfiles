#!/usr/bin/env node
/**
 * 案件の記録ファイル（references/record-format.md の形）を読み、
 * 種類ごとの次の ID と未完の項目を JSON で出す。--check では ID と状態の値を検査する。
 * 判定は references/record-format.md に合わせる（record-format.md が正）。
 *
 * 使い方:
 *   node record-ids.mjs <記録ファイル>          # 次の ID と未完の項目
 *   node record-ids.mjs --check <記録ファイル>  # 検査。エラーがあれば終了コード 1
 * 終了コード: 0 正常 / 1 検査エラー / 2 読めない入力
 */
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

/** 節の見出しと ID の接頭辞・状態の値の対応。 */
export const SECTIONS = {
  決定事項: { prefix: "D", open: null, done: null },
  宿題: { prefix: "T", open: ["未着手", "対応中", "待ち"], done: ["完了", "取り下げ"] },
  論点: { prefix: "Q", open: ["未決"], done: ["解決", "取り下げ"] },
  リスク: { prefix: "R", open: ["監視中", "発生"], done: ["解消", "取り下げ"] },
};

const ID_PATTERN = /^([DTQR])-(\d{3,})$/;

/**
 * Markdown の表の1行をセルに分ける。区切り行と表以外の行は null。
 * @param {string} line
 * @returns {string[] | null}
 */
export function splitRow(line) {
  const t = line.trim();
  if (!t.startsWith("|") || !t.endsWith("|")) return null;
  const cells = t.slice(1, -1).split("|").map((c) => c.trim());
  if (cells.every((c) => /^:?-{3,}:?$/.test(c))) return null;
  return cells;
}

/**
 * 記録ファイルを読み、節ごとの行を返す。各行は見出しの列名をキーにしたオブジェクト。
 * @param {string} text
 * @returns {{section: string, line: number, row: Record<string, string>}[]}
 */
export function parseRecord(text) {
  const items = [];
  let section = null;
  let header = null;
  text.split(/\r?\n/).forEach((line, i) => {
    const h = line.match(/^##\s+(.+?)\s*$/);
    if (h) {
      section = h[1] in SECTIONS ? h[1] : null;
      header = null;
      return;
    }
    if (!section) return;
    const cells = splitRow(line);
    if (!cells) {
      if (!line.trim().startsWith("|")) header = null;
      return;
    }
    if (!header) {
      header = cells;
      return;
    }
    const row = {};
    header.forEach((name, j) => (row[name] = cells[j] ?? ""));
    items.push({ section, line: i + 1, row });
  });
  return items;
}

/**
 * 種類ごとの次の ID と未完の項目を求める。
 * @param {ReturnType<typeof parseRecord>} items
 */
export function summarize(items) {
  const max = { D: 0, T: 0, Q: 0, R: 0 };
  const open = [];
  for (const { section, row } of items) {
    const m = (row.ID ?? "").match(ID_PATTERN);
    if (m) max[m[1]] = Math.max(max[m[1]], Number(m[2]));
    const spec = SECTIONS[section];
    if (spec.open && spec.open.includes(row["状態"])) {
      open.push({ section, ...row });
    }
  }
  const next = Object.fromEntries(
    Object.entries(max).map(([p, n]) => [p, `${p}-${String(n + 1).padStart(3, "0")}`]),
  );
  return { next, open };
}

/**
 * ID の形・接頭辞・重複と、状態の値を検査する。
 * @param {ReturnType<typeof parseRecord>} items
 * @returns {string[]} エラーの一覧
 */
export function checkRecord(items) {
  const errors = [];
  const seen = new Map();
  for (const { section, line, row } of items) {
    const spec = SECTIONS[section];
    const id = row.ID ?? "";
    const m = id.match(ID_PATTERN);
    if (!m) {
      errors.push(`${line}行目: ${section}の ID「${id}」が形に合わない`);
    } else if (m[1] !== spec.prefix) {
      errors.push(`${line}行目: ${section}の ID「${id}」の接頭辞は ${spec.prefix}`);
    }
    if (id && seen.has(id)) {
      errors.push(`${line}行目: ID「${id}」が${seen.get(id)}行目と重複`);
    } else if (id) {
      seen.set(id, line);
    }
    if (spec.open) {
      const state = row["状態"] ?? "";
      if (![...spec.open, ...spec.done].includes(state)) {
        errors.push(`${line}行目: ${section}の状態「${state}」は使えない値`);
      }
    }
  }
  return errors;
}

function main(argv) {
  const check = argv.includes("--check");
  const file = argv.find((a) => !a.startsWith("--"));
  if (!file) {
    console.error("使い方: record-ids.mjs [--check] <記録ファイル>");
    return 2;
  }
  let text;
  try {
    text = readFileSync(file, "utf8");
  } catch (e) {
    console.error(`読めません: ${file} (${e.message})`);
    return 2;
  }
  const items = parseRecord(text);
  if (check) {
    const errors = checkRecord(items);
    if (errors.length) {
      errors.forEach((e) => console.error(e));
      return 1;
    }
    console.log(`OK: ${items.length}件`);
    return 0;
  }
  console.log(JSON.stringify(summarize(items), null, 2));
  return 0;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  process.exitCode = main(process.argv.slice(2));
}
