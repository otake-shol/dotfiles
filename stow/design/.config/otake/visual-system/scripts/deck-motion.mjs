// HTML発表用のMarpデッキを1ステップずつ進め、遷移（View Transition）の途中と終わりを撮影して測る。
// PDFには動きが出ないため、HTMLで発表するデッキだけが対象。

import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync, existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { dirname, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { withPage } from "./browser.mjs";

/** 遷移の長さの目安。短すぎると追えず、長すぎると待たされる（slide-craft の規範: 200〜400ms） */
export const MOTION_MIN_MS = 200;
export const MOTION_MAX_MS = 400;
/** 境目の半分を超えて遷移があれば、山場に絞れていないとみなす。境目が少ないデッキでは判定しない */
const EVERYWHERE_RATIO = 0.5;
const EVERYWHERE_MIN_BOUNDARIES = 3;
/** 終わりの見えないデッキで止まらないための上限 */
const MAX_STEPS = 300;

export const motionRules = {
  "motion/duration": { severity: "warn", summary: `遷移が${MOTION_MIN_MS}〜${MOTION_MAX_MS}msの範囲外` },
  "motion/everywhere": { severity: "warn", summary: "ほとんどの境目に遷移がある（山場に絞れていない）" },
  "motion/whole-page": { severity: "warn", summary: "要素の変形と同時にページ全体も組み込みの遷移で動く" },
};

/** ページ全体（root）以外に名前を付けた要素。bespokeの操作パネルは除く */
const isNamedGroup = (target) => /^::view-transition-group\((?!root\)|__bespoke)/.test(target);

function bespokeHtml(markdownPath, workDir, theme) {
  const output = resolve(workDir, "deck.html");
  const args = ["--no-stdin", "--html", "--bespoke.osc=false"];
  if (theme) {
    if (!existsSync(theme)) throw new Error(`テーマが見つかりません: ${theme}`);
    args.push("--theme-set", dirname(theme), "--theme", theme);
  }
  args.push(markdownPath, "--output", output);
  const result = spawnSync("marp", args, { encoding: "utf8" });
  if (result.error) {
    throw new Error(
      result.error.code === "ENOENT" ? "marpが見つかりません（brew install marp-cli）" : `marpを実行できません: ${result.error.message}`,
    );
  }
  if (result.status !== 0 || !existsSync(output)) {
    throw new Error(`Marpの変換に失敗しました: ${(result.stderr ?? "").trim()}`);
  }
  const base = pathToFileURL(`${dirname(resolve(markdownPath))}/`).href;
  writeFileSync(output, readFileSync(output, "utf8").replace(/<head>/i, `<head><base href="${base}">`), "utf8");
  return output;
}

// ページ内で評価する式。遷移は非同期に始まるため、最大150ms待って動いている遷移の名前と長さを集める
const RUNNING = `(async () => {
  const collect = () => document.getAnimations()
    .filter((a) => a.effect && String(a.effect.pseudoElement || "").startsWith("::view-transition"))
    .map((a) => ({ target: a.effect.pseudoElement, name: a.animationName || "", duration: Number(a.effect.getTiming().duration) || 0 }));
  for (let waited = 0; waited < 150; waited += 25) {
    const found = collect();
    if (found.length) return found;
    await new Promise((done) => setTimeout(done, 25));
  }
  return collect();
})()`;
// 起動直後はbespokeの初期化とフォントの読み込みが終わっておらず、最初のキー操作が効かないことがある
const READY = `document.fonts.ready.then(() => new Promise((done) => setTimeout(done, 300)))`;
const SETTLED = `Promise.race([
  Promise.all(document.getAnimations().map((a) => a.finished.catch(() => null))),
  new Promise((done) => setTimeout(done, 3000)),
]).then(() => new Promise((done) => setTimeout(done, 50))).then(() => location.href)`;

/**
 * デッキをHTMLで進めて遷移を測る。
 * @param {string} markdownPath
 * @param {{theme?: string, shots?: string}} options shotsを指定すると遷移のあるステップの途中と終わりを保存する
 */
export async function checkMotion(markdownPath, options = {}) {
  const workDir = mkdtempSync(resolve(tmpdir(), "ovs-motion-"));
  try {
    const htmlPath = bespokeHtml(markdownPath, workDir, options.theme);
    if (options.shots) mkdirSync(options.shots, { recursive: true });
    return await withPage(pathToFileURL(htmlPath).href, { width: 1280, height: 720 }, async (page) => {
      const clip = { x: 0, y: 0, width: 1280, height: 720 };
      const boundaries = await page.evaluate(`document.querySelectorAll("svg[data-marpit-svg]").length - 1`);
      const steps = [];
      const shots = [];
      await page.evaluate(READY);
      let previous = await page.evaluate(SETTLED);
      for (let index = 1; index <= MAX_STEPS; index += 1) {
        for (const type of ["keyDown", "keyUp"]) {
          await page.send("Input.dispatchKeyEvent", { type, key: "ArrowRight", code: "ArrowRight", windowsVirtualKeyCode: 39 });
        }
        const running = await page.evaluate(RUNNING);
        const longest = Math.max(0, ...running.map((entry) => entry.duration));
        if (options.shots && running.length) {
          await new Promise((done) => setTimeout(done, Math.max(0, longest / 2 - 30)));
          const path = resolve(options.shots, `step-${String(index).padStart(2, "0")}-mid.png`);
          writeFileSync(path, await page.screenshot(clip));
          shots.push(path);
        }
        const current = await page.evaluate(SETTLED);
        if (current === previous && !running.length) break;
        if (options.shots && running.length) {
          const path = resolve(options.shots, `step-${String(index).padStart(2, "0")}-end.png`);
          writeFileSync(path, await page.screenshot(clip));
          shots.push(path);
        }
        const slideChanged = new URL(current).hash !== new URL(previous).hash;
        steps.push({ step: index, url: current, slideChanged, transitions: running });
        previous = current;
      }

      const issues = [];
      const moving = steps.filter((entry) => entry.transitions.length);
      for (const entry of moving) {
        const durations = [...new Set(entry.transitions.map((item) => item.duration))];
        const outside = durations.filter((value) => value < MOTION_MIN_MS || value > MOTION_MAX_MS);
        // 組み込みの遷移（fade など）はページ全体を動かすため、見出しや本文まで同時に変わって見える
        const wholePage = entry.transitions.find((item) => item.target === "::view-transition-new(root)" && item.name.includes("__builtin__"));
        if (wholePage && entry.transitions.some((item) => isNamedGroup(item.target))) {
          issues.push({
            rule: "motion/whole-page",
            step: entry.step,
            message: `${entry.step}ステップ目で要素を変形させながら、ページ全体も組み込みの遷移で動く。_transition を morph にする`,
          });
        }
        if (outside.length) {
          issues.push({
            rule: "motion/duration",
            step: entry.step,
            message: `${entry.step}ステップ目の遷移が${outside.map((value) => `${value}ms`).join("・")}`,
          });
        }
      }
      const movingBoundaries = moving.filter((entry) => entry.slideChanged).length;
      if (boundaries >= EVERYWHERE_MIN_BOUNDARIES && movingBoundaries / boundaries > EVERYWHERE_RATIO) {
        issues.push({
          rule: "motion/everywhere",
          step: null,
          message: `スライドの境目${boundaries}か所のうち${movingBoundaries}か所に遷移がある。前付けの transition をやめ、状態をつなぐ境目だけに _transition を付ける`,
        });
      }
      for (const entry of issues) entry.severity = motionRules[entry.rule].severity;
      return { boundaries, steps, issues, shots };
    });
  } finally {
    rmSync(workDir, { recursive: true, force: true });
  }
}

export function formatMotion(fileName, result) {
  const moving = result.steps.filter((entry) => entry.transitions.length);
  const lines = [`${fileName}: ${result.steps.length}ステップ、遷移のあるステップ ${moving.length}`];
  for (const entry of result.issues) {
    lines.push(`  ▲ ${entry.severity.padEnd(5)} ${entry.rule.padEnd(18)} ${entry.message}`);
  }
  if (result.shots.length) lines.push(`  途中と終わりの画像: ${dirname(result.shots[0])}`);
  const errors = result.issues.filter((entry) => entry.severity === "error").length;
  const warns = result.issues.filter((entry) => entry.severity === "warn").length;
  lines.push(`  error ${errors} / warn ${warns}`);
  return lines.join("\n");
}
