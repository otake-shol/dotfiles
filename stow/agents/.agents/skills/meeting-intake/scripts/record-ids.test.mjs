/**
 * record-ids.mjs の回帰テスト。
 *
 * | 観点 | 代表テスト | 意図 |
 * | --- | --- | --- |
 * | 表の読み取り | parseRecord reads rows by header name | 節ごとに列名で読む。対象外の節と区切り行を読まない |
 * | 次の ID | next id per prefix / empty record | 種類ごとの最大値+1。空の記録は 001 から |
 * | 未完の項目 | open items exclude done states | 完了・解決・解消・取り下げを除く |
 * | 検査 | duplicate / prefix / bad state | 重複、節と接頭辞の不一致、使えない状態の値 |
 * | 雛形 | template passes check | 空の雛形がそのまま検査を通る |
 * | 終了コード | CLI exit codes | 正常0、検査エラー1、読めない入力2 |
 */
import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { parseRecord, summarize, checkRecord } from "./record-ids.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const script = join(here, "record-ids.mjs");
const template = join(here, "..", "assets", "project-record.template.md");

const sample = `# 記録

## 決定事項

| ID | 日付 | 内容 | 由来 |
| --- | --- | --- | --- |
| D-001 | 2026-12-03 | 写真は先方の撮影分 | 2026-12-03 定例 |

## 宿題

| ID | 内容 | 担当 | 期限 | 状態 | 由来 |
| --- | --- | --- | --- | --- | --- |
| T-001 | ドメイン移管 | 竹内 | 12/5 | 完了 | 2026-11-26 定例 |
| T-007 | 素材の受け渡し | |  | 未着手 | 2026-12-03 定例 |

## 論点

| ID | 問い | 状態 | 由来 |
| --- | --- | --- | --- |
| Q-002 | 採用ページを分けるか | 未決 | 2026-12-03 定例 |

## メモ

| ID | 内容 |
| --- | --- |
| X-1 | 対象外の節 |
`;

test("parseRecord reads rows by header name", () => {
  const items = parseRecord(sample);
  assert.equal(items.length, 4);
  assert.deepEqual(
    items.map((i) => i.row.ID),
    ["D-001", "T-001", "T-007", "Q-002"],
  );
  assert.equal(items[2].row["状態"], "未着手");
  assert.equal(items[2].row["担当"], "");
});

test("next id per prefix", () => {
  const { next } = summarize(parseRecord(sample));
  assert.deepEqual(next, { D: "D-002", T: "T-008", Q: "Q-003", R: "R-001" });
});

test("empty record starts at 001", () => {
  const { next, open } = summarize(parseRecord(""));
  assert.equal(next.T, "T-001");
  assert.deepEqual(open, []);
});

test("open items exclude done states", () => {
  const { open } = summarize(parseRecord(sample));
  assert.deepEqual(
    open.map((o) => o.ID),
    ["T-007", "Q-002"],
  );
});

test("check passes a valid record", () => {
  assert.deepEqual(checkRecord(parseRecord(sample)), []);
});

test("check finds duplicate, prefix mismatch and bad state", () => {
  const bad = `## 宿題

| ID | 内容 | 担当 | 期限 | 状態 | 由来 |
| --- | --- | --- | --- | --- | --- |
| T-001 | a | | | 未着手 | x |
| T-001 | b | | | 済み | x |
| Q-001 | c | | | 完了 | x |
`;
  const errors = checkRecord(parseRecord(bad));
  assert.equal(errors.length, 3);
  assert.match(errors[0], /重複/);
  assert.match(errors[1], /済み/);
  assert.match(errors[2], /接頭辞は T/);
});

test("template passes check", () => {
  const r = spawnSync(process.execPath, [script, "--check", template], { encoding: "utf8" });
  assert.equal(r.status, 0, r.stderr);
});

test("CLI exit codes", () => {
  const dir = mkdtempSync(join(tmpdir(), "record-ids-"));
  const bad = join(dir, "bad.md");
  writeFileSync(bad, "## 論点\n\n| ID | 問い | 状態 | 由来 |\n| --- | --- | --- | --- |\n| Q-1 | a | 未決 | x |\n");
  assert.equal(spawnSync(process.execPath, [script, "--check", bad]).status, 1);
  assert.equal(spawnSync(process.execPath, [script, join(dir, "none.md")]).status, 2);
  const ok = spawnSync(process.execPath, [script, template], { encoding: "utf8" });
  assert.equal(ok.status, 0);
  assert.equal(JSON.parse(ok.stdout).next.D, "D-001");
});
