import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, rmSync, writeFileSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { resolve } from "node:path";
import test from "node:test";
import { browserExecutable } from "../scripts/browser.mjs";
import { rootDir } from "../scripts/core.mjs";
import {
  BODY_CHARS,
  MAX_BULLETS,
  SPEAKING_CHARS_PER_MINUTE,
  deckRules,
  displayWidth,
  estimateSeconds,
  lintDeck,
  outlineDeck,
  parseDeck,
  parseDirectiveComment,
  spokenNotes,
} from "../scripts/deck.mjs";

const cli = resolve(rootDir, "scripts", "ovs.mjs");

function deckOf(slides, frontMatter = "marp: true\ntheme: otake-visual\nlang: ja\npaginate: true") {
  return `---\n${frontMatter}\n---\n\n${slides.join("\n\n---\n\n")}\n`;
}

function rulesOf(markdown, options) {
  return lintDeck(parseDeck(markdown), options).issues.map((entry) => entry.rule);
}

const cleanDeck = deckOf([
  `<!-- _class: lead -->
<!-- _paginate: false -->

# 問い合わせ対応の属人化

一次回答の待ち時間を半分にする提案

<div class="meta">

**竹内 尊紀**
社内勉強会・2026-10-30

</div>

<!-- メモ: 5分。結論は手順書と当番制 -->`,
  `<!-- _footer: '出典: サポート窓口の対応記録（2026-04〜09）' -->

# 一次回答まで平均26時間の待ち

- 担当者の不在時に回答が止まる
- 手順が個人のメモにしかない
- 同じ質問に毎回調べ直す

<!--
話す: 待ち時間の原因は人ではなく仕組み。
つなぎ: では何を変えればよいか。
根拠: 対応記録 412件の平均 https://example.com/report
-->`,
  `<!-- _class: invert -->

# 手順書と当番制で待ちを半減

- 手順書を共有の場所へ
- 当番を週替わりで決める

<!-- 話す: 来週から当番表を試す。決めてほしいのは試行の承認だけ。 -->`,
]);

test("Marp Markdownをスライド単位に分け、ディレクティブとノートを分離する", () => {
  const deck = parseDeck(cleanDeck);
  assert.equal(deck.frontMatter.lang, "ja");
  assert.equal(deck.slides.length, 3);
  const [cover, problem, closing] = deck.slides;
  assert.equal(cover.className, "lead");
  assert.equal(cover.paginate, false);
  assert.equal(cover.title, "問い合わせ対応の属人化");
  assert.equal(problem.footer, "出典: サポート窓口の対応記録（2026-04〜09）");
  assert.equal(problem.listItems.length, 3);
  assert.match(problem.notes, /話す: 待ち時間/);
  assert.equal(closing.className, "invert");
  assert.equal(problem.startLine, 25);
});

test("下線なしのディレクティブ（class:）は後続スライドにも引き継ぐ", () => {
  const deck = parseDeck(deckOf(["<!-- class: invert -->\n\n# 引き継ぐ見出し", "# 次の見出し", "<!-- _class: lead -->\n\n# 一枚だけ上書き", "# 元に戻る見出し"]));
  assert.deepEqual(
    deck.slides.map((slide) => slide.className),
    ["invert", "invert", "lead", "invert"],
  );
});

test("コードブロックとHTMLコメント内の --- ではスライドを分けない", () => {
  const deck = parseDeck(
    deckOf([
      "# コードを含む見出し\n\n```yaml\n---\nkey: value\n---\n```",
      "# ノートを含む見出し\n\n<!--\n説明\n\n---\n\n続き\n-->",
    ]),
  );
  assert.equal(deck.slides.length, 2);
  assert.match(deck.slides[1].notes, /続き/);
});

test("ディレクティブとノートを区別する", () => {
  assert.deepEqual(parseDirectiveComment(" _class: lead "), { _class: "lead" });
  assert.deepEqual(parseDirectiveComment("_footer: '出典: A'\n_paginate: false"), {
    _footer: "出典: A",
    _paginate: false,
  });
  assert.equal(parseDirectiveComment("出典: 公式ドキュメント"), null);
  assert.equal(parseDirectiveComment("ここは発表者ノート"), null);
});

test("話さない行（根拠・メモ・URL）を時間の換算から外す", () => {
  const notes = "話す: これは話す\n根拠: 412件\nメモ: 間を取る\n参照 https://example.com\nつなぎ: 次へ";
  assert.equal(spokenNotes(notes), "話す: これは話す\nつなぎ: 次へ");
  const slide = { notesChars: SPEAKING_CHARS_PER_MINUTE };
  assert.equal(estimateSeconds(slide), 60);
});

test("全角1・半角0.5で表示幅を数える", () => {
  assert.equal(displayWidth("日本語"), 3);
  assert.equal(displayWidth("max"), 1.5);
  assert.equal(displayWidth("Opus 5.5の既定"), 7);
});

test("整ったデッキは警告を出さない", () => {
  const result = lintDeck(parseDeck(cleanDeck), { minutes: 5 });
  assert.deepEqual(
    result.issues.filter((entry) => entry.severity !== "info"),
    [],
    JSON.stringify(result.issues, null, 2),
  );
});

test("lang未指定・埋め残し・話題名の見出し・句点を検出する", () => {
  const rules = rulesOf(
    deckOf(
      [
        "<!-- _class: lead -->\n\n# 新機能の提案\n\n〈イベント名〉・〈YYYY-MM-DD〉",
        "# 背景\n\n- 現行の手順\n\n<!-- 話す -->",
        "# 待ち時間を半分にします。\n\n- 当番制\n\n<!-- 話す -->",
      ],
      "marp: true\ntheme: otake-visual",
    ),
  );
  for (const rule of ["deck/lang", "slide/placeholder", "slide/topic-title", "slide/title-period"]) {
    assert.ok(rules.includes(rule), `${rule} を検出しない: ${rules.join(", ")}`);
  }
});

test("箇条書きはリストごとに数え、2カラムの左右を合算しない", () => {
  const items = (count) => Array.from({ length: count }, (_, index) => `- 項目${index + 1}`).join("\n");
  const twoColumns = `<!-- _class: columns -->\n\n# 足した道具と引いた道具\n\n<div>\n\n${items(4)}\n\n</div>\n<div>\n\n${items(4)}\n\n</div>\n\n<!-- 話す -->`;
  assert.ok(!rulesOf(deckOf([twoColumns])).includes("slide/bullets"));
  const tooMany = `# 多すぎる箇条書きの例\n\n${items(MAX_BULLETS + 1)}\n\n<!-- 話す -->`;
  assert.ok(rulesOf(deckOf([tooMany])).includes("slide/bullets"));
  const deep = "# 深すぎる入れ子の例\n\n- 一段目\n  - 二段目\n    - 三段目\n\n<!-- 話す -->";
  assert.ok(rulesOf(deckOf([deep])).includes("slide/bullets"));
});

test("数値の出典はフッターで判定し、表紙・自己紹介・参考資料は対象外にする", () => {
  const withoutSource = "# 継続率は68%で横ばい\n\n- 前年比 +2pt\n\n<!-- 話す -->";
  assert.ok(rulesOf(deckOf([withoutSource])).includes("slide/source"));
  const withSource = `<!-- _footer: '出典: 社内ダッシュボード（2026-09）' -->\n\n${withoutSource}`;
  assert.ok(!rulesOf(deckOf([withSource])).includes("slide/source"));
  const profile = "<!-- _class: profile -->\n\n# 自己紹介\n\n- 最大20名をリード\n\n<!-- 話す -->";
  assert.ok(!rulesOf(deckOf([profile])).includes("slide/source"));
  const references = "# 参考資料\n\n- 調査 2,000件 https://example.com";
  assert.ok(!rulesOf(deckOf([references])).includes("slide/source"));
});

test("明示した提案の割当・目標値と、同居する実績値を区別する", () => {
  const sourceIssues = (body) => lintDeck(parseDeck(deckOf([`# 次の検証\n\n${body}\n\n<!-- 話す -->`]))).issues.filter((issue) => issue.rule === "slide/source");
  for (const proposal of ["提案: 当番を1日1人決める", "提案：担当を2名配置する。", "提案: 次のPRを1件記録する", "目標: 継続率80%", "目標：月10件"]) {
    assert.equal(sourceIssues(proposal).length, 0, proposal);
  }
  for (const claim of [
    "当番を1日1人決めた", // 過去の実績
    "提案: 当番を1日1人決める。実績は20件",
    "提案: 当番を1日1人決める\n\n実績は20件",
    "提案: 前年20件だったので当番を1人配置する",
    "提案: 当番を1人配置すると効率が30%向上する",
    "目標: 継続率80%\n\n現状は60%",
    "目標: 現状60%から80%への改善",
    "# 提案\n\n継続率80%", // 見出しだけで全ページを免除しない
  ]) {
    assert.equal(sourceIssues(claim).length, 1, claim);
  }
  assert.match(sourceIssues("提案: 当番を1日1人決める。実績は20件")[0].message, /20件/);
});

// 表の列を塗る <style scoped> のCSSが本文の字数に数えられ、slide/dense が誤って出た（2026-12-26）
test("styleブロックのCSSを本文に数えず、後ろの本文とコード例は数える", () => {
  const css = `th:nth-child(3),\ntd:nth-child(3) { background: #DCE8F6; }\n\n/* ${"あ".repeat(BODY_CHARS.present)} */`;
  const styled = parseDeck(deckOf([`# 列を強調した表の例\n\n<style scoped>\n${css}\n</style>\n\n本文です`])).slides[0];
  assert.equal(styled.bodyText, "本文です");
  const oneLine = parseDeck(deckOf(["# 一行の例\n\n<style scoped>td { color: red; }</style>\n\n本文です"])).slides[0];
  assert.equal(oneLine.bodyText, "本文です");
  const fenced = parseDeck(deckOf(["# コード例\n\n```html\n<style>\ntd {}\n```\n\n本文です"])).slides[0];
  assert.equal(fenced.codeLines, 2);
  assert.equal(fenced.bodyText, "本文です");
});

test("本文の量・alt・色の直書き・手書きSVG・フッターURLを検出する", () => {
  const dense = `# 量が多いスライドの例\n\n${"あ".repeat(BODY_CHARS.present + 1)}\n\n<!-- 話す -->`;
  assert.ok(rulesOf(deckOf([dense])).includes("slide/dense"));
  assert.ok(!rulesOf(deckOf([dense]), { mode: "read" }).includes("slide/dense"));
  const media = `<!-- _footer: 'https://example.com' -->\n\n# 図を置いたスライドの例\n\n![](chart.png)\n\n<span style="color:#ff0000">赤</span>\n\n<svg viewBox="0 0 10 10"></svg>\n\n<!-- 話す -->`;
  const rules = rulesOf(deckOf([media]));
  for (const rule of ["slide/image-alt", "slide/inline-color", "slide/hand-svg", "slide/footer-url"]) {
    assert.ok(rules.includes(rule), `${rule} を検出しない: ${rules.join(", ")}`);
  }
  const emoji = lintDeck(parseDeck(deckOf(["# 絵文字を並べたスライドの例\n\n- 🚀 速い\n- ✅ 安全\n- 1️⃣ 手順\n\n<!-- 話す -->"]))).issues.find((entry) => entry.rule === "slide/emoji");
  assert.match(emoji.message, /3個/);
  // 文字として表示される記号とコード内の絵文字は対象外
  assert.ok(!rulesOf(deckOf(["# 記号を使うスライドの例\n\n- 入力 → 出力 ✓\n- 第1章 © 2026\n\n```\nconsole.log(\"🚀\")\n```\n\n<!-- 話す -->"])).includes("slide/emoji"));
  const background = "![bg right:40%](photo.jpg)\n\n# 背景画像はaltを求めない\n\n<!-- 話す -->";
  assert.ok(!rulesOf(deckOf([background])).includes("slide/image-alt"));
});

test("Standardと既存OVSのテーマを許容し、人物紹介と内容の数値を区別する", () => {
  for (const theme of ["story-slides", "otake-visual"]) {
    const front = `marp: true\ntheme: ${theme}\nlang: ja`;
    for (const role of ["l01 event", "l17 lt", "l18 event"]) {
      const slide = `<!-- _class: ${role} -->\n\n# 開発運用の紹介\n\n20名のチームを担当\n\n<!-- 話す -->`;
      const rules = rulesOf(deckOf([slide], front));
      assert.ok(!rules.includes("deck/theme"), theme);
      assert.ok(!rules.includes("slide/source"), role);
    }
    const claim = "<!-- _class: l10 -->\n\n# 応答時間の半減\n\n改善率50%\n\n<!-- 話す -->";
    assert.ok(rulesOf(deckOf([claim], front)).includes("slide/source"), theme);
  }
  assert.ok(rulesOf(deckOf(["# 題名"], "theme: custom\nlang: ja")).includes("deck/theme"));
});

test("氏名と主張があるLT用自己紹介では、仕様どおり見出しを省略できる", () => {
  const content = '<p class="name">検証用人物<small>（架空）</small></p>\n<p class="affil">開発担当</p>\n<p class="claim">小さく変更する手順の紹介</p>';
  const intro = `<!-- _class: l17 lt -->\n\n${content}`;
  for (const theme of ["story-slides", "otake-visual"]) {
    const front = `theme: ${theme}\nlang: ja`;
    assert.ok(!rulesOf(deckOf([intro], front)).includes("slide/no-title"), theme);
    const alternate = intro.replace('class="name"', "class='name extra'").replace('class="claim"', "class='extra claim'");
    assert.ok(!rulesOf(deckOf([alternate], front)).includes("slide/no-title"));
    for (const invalid of [
      intro.replace("l17 lt", "l17"),
      intro.replace("l17 lt", "l02 lt"),
      intro.replace("l17 lt", "l17 lt-other"),
      '<!-- _class: l17 lt -->',
      '<!-- _class: l17 lt -->\n<p class="name">検証用人物</p>',
      '<!-- _class: l17 lt -->\n<p class="name"></p>\n<p class="claim">主張</p>',
      '<!-- _class: l17 lt -->\n<p class="name">検証用人物</p>\n<p class="claim"> &nbsp;<br> </p>',
      `<!-- _class: l17 lt -->\n<!-- ${content} -->`,
      intro.replace('class="name"', 'data-class="name"'),
      `<!-- _class: l17 lt -->\n\n\`\`\`html\n${content}\n\`\`\``,
    ]) {
      assert.ok(rulesOf(deckOf([invalid], front)).includes("slide/no-title"), invalid);
    }
    const placeholder = intro.replace("検証用人物", "〈氏名〉");
    assert.ok(rulesOf(deckOf([placeholder], front)).includes("slide/placeholder"));
    const adjacent = lintDeck(parseDeck(deckOf([intro, '<!-- _class: l02 -->\n\n通常ページの本文'], front)));
    assert.deepEqual(adjacent.issues.filter((entry) => entry.rule === "slide/no-title").map((entry) => entry.slide), [2]);
  }
  assert.ok(rulesOf(deckOf([intro], "theme: custom\nlang: ja")).includes("slide/no-title"));
});

test("結論を伴うStandardの終了ページだけを挨拶の警告から除外する", () => {
  const conclusion = "<!-- _class: l12 dark -->\n\n# 来週の試行開始\n\n- 当番表を共有し、次回の会議で結果を確認\n\n<!-- 話す -->";
  const end = "<!-- _class: l18 event -->\n\n# ご清聴ありがとう<br>ございました\n\n<!-- 話す -->";
  for (const theme of ["story-slides", "otake-visual"]) {
    const front = `theme: ${theme}\nlang: ja`;
    const rules = rulesOf(deckOf([conclusion, end], front));
    assert.ok(!rules.includes("deck/closing"), theme);
    assert.ok(!rules.includes("slide/topic-title"), theme);
    assert.ok(!rules.includes("slide/title-taigen"), theme);
    for (const slides of [[end], ["# 単なる説明", end], ["<!-- _class: l12 -->\n\n# 結論", end], [conclusion, end, end]]) {
      assert.ok(rulesOf(deckOf(slides, front)).includes("deck/closing"));
    }
  }
  assert.ok(rulesOf(deckOf([conclusion, end], "theme: custom\nlang: ja")).includes("deck/closing"));
});

test("同じレイアウトの3連続と、挨拶だけの最終スライドを検出する", () => {
  const table = (title) => `# ${title}\n\n| 項目 | 値 |\n| --- | --- |\n| 甲 | 乙 |\n\n<!-- 話す -->`;
  const rules = rulesOf(deckOf([table("一つ目の表の主張"), table("二つ目の表の主張"), table("三つ目の表の主張"), "# ご清聴ありがとうございました"]));
  assert.ok(rules.includes("deck/repeat-layout"));
  assert.ok(rules.includes("deck/closing"));
});

test("通常の発表用検査では台本を要求せず、時間推定を指定した場合だけ未記入を知らせる", () => {
  const deck = deckOf(["# 次の検証\n\n提案: 当番を1人決める\n\n<!-- 根拠: 依頼内容 -->"]);
  assert.ok(!rulesOf(deck).includes("slide/notes"));
  assert.ok(rulesOf(deck, { minutes: 5 }).includes("slide/notes"));
  assert.ok(!rulesOf(deck, { mode: "read", minutes: 5 }).includes("slide/notes"));
  assert.ok(!rulesOf(deckOf(["# 次の検証\n\n<!-- 提供された発表者ノート -->"]), { minutes: 5 }).includes("slide/notes"));
  assert.ok(rulesOf(deckOf(["# 参考となる実績\n\n実測で30%改善"])).includes("slide/source"));
});

test("ノートの推定時間が持ち時間の9割を超えると警告する", () => {
  const long = `# 話す量の多いスライド\n\n- 要点\n\n<!-- ${"あ".repeat(SPEAKING_CHARS_PER_MINUTE * 2)} -->`;
  assert.ok(rulesOf(deckOf([long]), { minutes: 2 }).includes("deck/timing"));
  assert.ok(!rulesOf(deckOf([long]), { minutes: 3 }).includes("deck/timing"));
  for (const minutes of ["abc", 0, "0", -1, true, false, Infinity, ""]) {
    assert.throws(() => lintDeck(parseDeck(deckOf([long])), { minutes }), /正の数/);
  }
  assert.ok(!rulesOf(deckOf([long]), { minutes: 2 / 0.9 }).includes("deck/timing"));
  assert.ok(rulesOf(deckOf([long]), { minutes: 2.1 }).includes("deck/timing"));
});

test("見出しの用言止めは問いかけを除いて知らせる", () => {
  for (const title of ["待ち時間が半分になる", "手順書で回答を早めます", "当番制を使う"]) {
    assert.ok(rulesOf(deckOf([`# ${title}\n\n<!-- 話す -->`])).includes("slide/title-taigen"), title);
  }
  for (const title of ["全部maxでよくない？", "待ち時間の半減", "ultracodeとの違い", "最初の一歩はどう"]) {
    assert.ok(!rulesOf(deckOf([`# ${title}\n\n<!-- 話す -->`])).includes("slide/title-taigen"), title);
  }
});

test("全ルールに重大度・要約・根拠がある", () => {
  for (const [id, rule] of Object.entries(deckRules)) {
    assert.match(rule.severity, /^(error|warn|info)$/, id);
    assert.ok(rule.summary && rule.why, id);
  }
});

test("アウトラインにタイトル列と推定時間を出す", () => {
  const text = outlineDeck(parseDeck(cleanDeck), { minutes: 5 });
  assert.match(text, /問い合わせ対応の属人化/);
  assert.match(text, /一次回答まで平均26時間の待ち/);
  assert.match(text, /持ち時間5:00/);
  const markdown = outlineDeck(parseDeck(cleanDeck), { format: "md" });
  assert.match(markdown, /^\| No \| 型 \| タイトル/);
});

test("CLIのlintはerrorがあると終了コード1を返す", () => {
  const tempDir = mkdtempSync(resolve(tmpdir(), "ovs-deck-"));
  try {
    const clean = resolve(tempDir, "clean.md");
    writeFileSync(clean, cleanDeck);
    const ok = spawnSync(process.execPath, [cli, "deck", "lint", clean, "--minutes", "5"], { encoding: "utf8" });
    assert.equal(ok.status, 0, ok.stdout + ok.stderr);
    assert.match(ok.stdout, /error 0/);

    const broken = resolve(tempDir, "broken.md");
    writeFileSync(broken, deckOf(["<!-- _class: lead -->\n\n# 題名\n\n〈イベント名〉"]));
    const ng = spawnSync(process.execPath, [cli, "deck", "lint", broken], { encoding: "utf8" });
    assert.equal(ng.status, 1, ng.stdout + ng.stderr);
    assert.match(ng.stdout, /slide\/placeholder/);

    const outline = spawnSync(process.execPath, [cli, "deck", "outline", clean], { encoding: "utf8" });
    assert.equal(outline.status, 0, outline.stderr);
    assert.match(outline.stdout, /本編3枚/);
  } finally {
    rmSync(tempDir, { recursive: true, force: true });
  }
});

// CIにも日本語フォント・Chrome・Marpを用意し、同じ描画検査を実行する。
const marpAvailable = spawnSync("marp", ["--version"], { encoding: "utf8" }).status === 0;
const canRender = Boolean(browserExecutable()) && marpAvailable;
if (process.env.CI === "true") assert.ok(canRender, "CIの描画検査にはChrome系ブラウザとmarpが必須です");

test(
  "描画してはみ出し・画像切れ・コントラスト・言語を検出し、画像を保存する",
  { skip: canRender ? false : "Chrome系ブラウザとmarpが必要" },
  async () => {
    const { checkDeck } = await import("../scripts/deck-check.mjs");
    const tempDir = mkdtempSync(resolve(tmpdir(), "ovs-deck-check-"));
    try {
      const file = resolve(tempDir, "slide.md");
      writeFileSync(
        file,
        deckOf(
          [
            "# 枠からはみ出す要素の例\n\n<div style=\"min-height:900px\">最小高さ900pxの箱</div>",
            "# 読み込めない画像の例\n\n<img src=\"missing.png\" alt=\"存在しない画像\">",
            "# 薄い文字の例\n\n<p style=\"color: rgb(200, 200, 200)\">背景に溶ける薄い灰色の本文</p>",
            // 試運転（2026-11-29）で図のラベルがSVGの端で切れたが、描画検査はerror 0だった
            "# 図のラベルが切れる例\n\n<svg width=\"400\" height=\"200\" viewBox=\"0 0 400 200\"><text x=\"300\" y=\"100\" font-size=\"28\">次の担当が確かめる</text></svg>",
            "# 図のラベルが収まる例\n\n<svg width=\"400\" height=\"200\" viewBox=\"0 0 400 200\"><text x=\"20\" y=\"100\" font-size=\"28\">収まるラベル</text></svg>",
            // AI生成の定型: 広い字間、1辺だけの線＋角丸、色が連続して変わる背景
            "# 装飾の定型を並べた例\n\n<p style=\"letter-spacing:0.2em\">字間を広げた日本語の本文</p>\n\n<div style=\"border-left:4px solid currentColor;border-radius:8px;padding:8px\">左だけ線のカード</div>\n\n<div style=\"background:linear-gradient(135deg, rgb(102,126,234), rgb(118,75,162));padding:8px\">紫の背景</div>",
            // 対象外: 欧文の広い字間、角丸のない線、4辺の線＋角丸、同じ位置で切り替わる帯、テーマの引用
            // 数値の分断（Anthropic pptx スキルの目視QA、2026-11）と、同じ行に収まる対照
            "# 数値が行をまたぐ例\n\n<p style=\"width:9em;font-size:32px;word-break:normal\">対象は合計１２３０件</p>\n\n<p>対象は合計１２３０件です</p>",
            "# 装飾の定型に当たらない例\n\n<p style=\"letter-spacing:0.2em\">TRACKED LABEL</p>\n\n<div style=\"border-left:4px solid currentColor;padding:8px\">角丸のない線</div>\n\n<div style=\"border:2px solid currentColor;border-radius:8px;padding:8px\">4辺の線</div>\n\n<div style=\"background:linear-gradient(rgb(102,126,234) 0 6px, rgb(240,240,240) 6px);padding:8px\">同じ位置で切り替わる帯</div>\n\n> テーマの引用",
          ],
          "marp: true\ntheme: otake-visual\npaginate: true",
        ),
      );
      const shots = resolve(tempDir, "shots");
      const result = await checkDeck(file, { shots });
      const found = (rule, slide) => result.issues.some((entry) => entry.rule === rule && entry.slide === slide);
      assert.ok(found("render/overflow", 1), JSON.stringify(result.issues, null, 2));
      assert.ok(found("render/broken-image", 2), JSON.stringify(result.issues, null, 2));
      assert.ok(found("render/contrast", 3), JSON.stringify(result.issues, null, 2));
      assert.ok(found("render/clipped", 4), JSON.stringify(result.issues, null, 2));
      assert.ok(!found("render/clipped", 5), JSON.stringify(result.issues, null, 2));
      assert.ok(result.issues.some((entry) => entry.rule === "render/lang"));
      for (const rule of ["render/tracking", "render/side-stripe", "render/gradient"]) {
        assert.ok(found(rule, 6), `${rule} を検出しない: ${JSON.stringify(result.issues, null, 2)}`);
        assert.ok(!found(rule, 8), `${rule} を誤検出: ${JSON.stringify(result.issues, null, 2)}`);
      }
      const split = result.issues.filter((entry) => entry.rule === "render/split-number");
      assert.equal(split.length, 1, JSON.stringify(result.issues, null, 2));
      assert.equal(split[0].slide, 7);
      assert.ok(!found("render/split-number", 8), JSON.stringify(result.issues, null, 2));
      assert.equal(result.shots.length, 8);
      assert.ok(result.shots.every((path) => existsSync(path)));
      assert.ok(existsSync(result.sheet));
    } finally {
      rmSync(tempDir, { recursive: true, force: true });
    }
  },
);

test(
  "HTML発表の遷移を1ステップずつ測り、長すぎる遷移と全境目への遷移を知らせる",
  { skip: canRender ? false : "Chrome系ブラウザとmarpが必要" },
  async () => {
    const { checkMotion } = await import("../scripts/deck-motion.mjs");
    const tempDir = mkdtempSync(resolve(tmpdir(), "ovs-deck-motion-"));
    const box = (left) => `<div style="position:absolute;left:${left}px;top:300px;width:120px;height:80px;background:#2C63B4;view-transition-name:stage"></div>`;
    try {
      // 状態をつなぐ境目だけに遷移を付けたデッキ。3枚目から4枚目は長すぎる
      const scoped = resolve(tempDir, "scoped.md");
      writeFileSync(
        scoped,
        deckOf(
          [
            `<!-- _transition: fade 300ms -->\n\n# 段階1\n\n${box(100)}`,
            `# 段階2\n\n${box(500)}`,
            `<!-- _transition: fade 1s -->\n\n# 段階3\n\n* 1つ目\n* 2つ目`,
            "# 段階4",
            "# 段階5",
          ],
          "marp: true\ntheme: otake-visual\nlang: ja",
        ),
      );
      const shots = resolve(tempDir, "shots");
      const result = await checkMotion(scoped, { shots });
      const moving = result.steps.filter((entry) => entry.transitions.length);
      assert.equal(result.boundaries, 4);
      assert.ok(moving.some((entry) => entry.transitions.some((item) => item.target === "::view-transition-group(stage)")), JSON.stringify(result.steps, null, 2));
      assert.ok(result.steps.some((entry) => !entry.slideChanged), "箇条書きの段階表示をステップとして数える");
      assert.deepEqual(result.issues.map((entry) => entry.rule), ["motion/whole-page", "motion/duration"]);
      assert.ok(result.shots.length >= 4 && result.shots.every((path) => existsSync(path)));

      // 前付けの transition で全境目に遷移が付いたデッキ
      const everywhere = resolve(tempDir, "everywhere.md");
      writeFileSync(everywhere, deckOf(["# 1", "# 2", "# 3", "# 4"], "marp: true\ntheme: otake-visual\nlang: ja\ntransition: fade 300ms"));
      const global = await checkMotion(everywhere);
      assert.deepEqual(global.issues.map((entry) => entry.rule), ["motion/everywhere"]);

      // ページ全体を動かさないカスタム遷移（Standardテーマの morph と同じ定義）なら警告しない
      const morph = resolve(tempDir, "morph.md");
      const keyframes = "style: |\n  @keyframes marp-incoming-transition-morph { from { opacity: 1; } to { opacity: 1; } }\n  @keyframes marp-outgoing-transition-morph { from { opacity: 0; } to { opacity: 0; } }";
      writeFileSync(
        morph,
        deckOf([`<!-- _transition: morph 300ms -->\n\n# 段階1\n\n${box(100)}`, `# 段階2\n\n${box(500)}`], `marp: true\ntheme: otake-visual\nlang: ja\n${keyframes}`),
      );
      const morphed = await checkMotion(morph);
      assert.ok(morphed.steps[0].transitions.some((item) => item.target === "::view-transition-group(stage)"), JSON.stringify(morphed.steps, null, 2));
      assert.deepEqual(morphed.issues, []);
    } finally {
      rmSync(tempDir, { recursive: true, force: true });
    }
  },
);
