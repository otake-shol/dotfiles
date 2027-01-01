# 根拠と更新の手順

指針を更新するときに読む。スライドを作るだけなら読まなくてよい。

## 更新の手順

1. 新しい知見の一次情報（論文・公式ドキュメント・原著者の記事）を開き、主張と適用条件を確認する。
   二次情報の要約だけで規則を足さない。
2. 既存の規則との関係（補強・修正・新規・不採用）を決める。数値の目安は根拠と一緒に書き、根拠のない数値を足さない。
3. このスキルの該当する参照文書へ反映し、下の一覧に行を足す（確認日を更新する）。
   旧OVS側の転送文書には規則を追加しない。媒体共通の原則は `.agents/design/` で管理する。
4. 機械で判定できる規則はOVSの `scripts/deck.mjs`（静的）か `scripts/deck-check.mjs`（実測）に実装し、
   OVSの `test/deck.test.mjs` にテストを書く。閾値は定数に根拠のコメントを付けて定義する。
5. 過去の発表資料に `ovs deck verify` を実行し、誤検知が増えていないことを確かめる。
   制作判断を変えた場合は [evaluation.md](evaluation.md) の実践評価も使う。
6. `make validate` を通してからコミットする。

## 根拠の一覧（2027-01-01 確認）

2026-10-02 に旧OVS指針から移した調査記録を含む。移した行は移動時に外部情報を再検証していない。
表中のstoryは `story-modes.md`、designは `design-system.md`、marpは `marp-output.md`、
reviewは `review.md` に対応する。数値や媒体固有の条件は現在の各仕様を優先し、
この一覧の要約だけで規則を上書きしない。

| 出典 | 採用した考え方 | 反映先 |
| --- | --- | --- |
| [Alley「Checklist for Assertion–Evidence Slides」](http://www.writing.engr.psu.edu/AE_checklist.pdf)（Penn State） | 見出しは主張の文で2行まで。証拠は視覚的に示し箇条書きを避ける。リストは2〜4項目。見出し28pt・本文18〜24pt・出典12〜14pt | story、marp、`deck.mjs` |
| [Garner & Alley (2013)](https://pure.psu.edu/en/publications/how-the-design-of-presentation-slides-affects-audience-comprehens/) International Journal of Engineering Education 29(6) | 主張と証拠型のスライドで理解が深まり、誤解と認知負荷が減り、遅延テストの記憶も上回った（工学部生110名） | story |
| [Mayer (2014)「Multimedia Instruction」](https://eddl.tru.ca/wp-content/uploads/2020/01/mayer-multimedia-instruction.pdf) Handbook of Research on Educational Communications and Technology 第31章 | 一貫性（余計なものを除く）、信号化（要点と構成を示す）、空間的近接（語を図の近くに置く）、冗長性（話す文と同じ文を映さない。要所の短い語を図の近くに置けば影響は小さい）、分割、予期（先に問いを示す） | story、design |
| [Duarte「The Glance Test」](https://www.duarte.com/resources/guides-tools/the-glance-test/) | 3秒で意味が分かるか | design、review |
| [Duarte「Resonate」](https://www.duarte.com/resources/books/resonate/)・[Presentation Sparkline](https://www.duarte.com/blog/ultimate-guide-to-contrast/) | 現状と変化後の姿を往復する構成。聞き手が主人公、発表者は案内役 | story |
| [Storytelling with Data「horizontal logic」](https://www.storytellingwithdata.com/blog/2013/12/horizontal-logic) | タイトル列だけで話が通る。冒頭の要約の各項目を後続のタイトルと対応させる | story |
| [Doumont (2002)「The Three Laws of Professional Communication」](https://users.cs.utah.edu/~dejohnso/threelaws.pdf) IEEE Transactions on Professional Communication 45(4) | 聞き手に合わせる。信号対雑音比を最大化する。情報（売上15%減）ではなくメッセージ（広告を増やすべき）を伝える | story、design |
| Minto『The Pyramid Principle』（書籍） | 結論を先に置く。状況→困りごと→問い→答え（SCQA）で導入する | story |
| [前田鎌利「13＋40の法則」](https://diamond.jp/articles/-/301341)・[「キーメッセージは13文字以内」](https://diamond.jp/articles/-/79233)（ダイヤモンド・オンライン） | 一度に知覚できる文字数は9〜13字、40字なら約10秒で理解できる、4桁超の数値は丸める、社内プレゼンは5〜9枚 | story、`deck.mjs` |
| [前田鎌利 氏 直伝！ 資料作成＆プレゼンの極意](https://www.softbank.jp/business/content/blog/202401/presentation-techniques)（ソフトバンク、2024-01） | 本編5〜9枚。課題→原因→解決策→効果。接続詞でスライドをつなぐ。発表3分・議論10分・決断2分 | story |
| [矢野香「『早口』と『ゆっくり』、どちらの話し方がいい？」](https://president.jp/articles/-/19697?page=2)（PRESIDENT Online、2016） | NHKのアナウンサーがニュースを読む速さは1分300字 | story、`deck.mjs` |
| [How Jeff Bezos Turned Narrative into Amazon's Competitive Advantage](https://slab.com/blog/jeff-bezos-writing-management-strategy/)（Slab、2004-06-09のメールを引用） | 文章のメモは何が何より重要か、どう関係するかの理解を強いる | story |
| [FT Visual Vocabulary](https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary) | 伝えたい関係（偏差・相関・順位・分布・時間変化・大きさ・部分と全体・空間・流れ）からチャートを選ぶ | design |
| [W3C「Understanding SC 1.4.3: Contrast (Minimum)」](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)（WCAG 2.2） | 本文4.5:1。大きな文字（18pt、太字14pt）は3:1 | design、`deck-check.mjs` |
| [Chrome for Developers「Introducing four new international features in CSS」](https://developer.chrome.com/blog/css-i18n-features) | `word-break: auto-phrase` はChrome 119以降、`lang="ja"` が必要 | marp、テーマ |
| [Marp CLI README](https://github.com/marp-team/marp-cli)（v4.4.0。2027-01-01 に v4.5.2 で各オプションの存在を確認） | `--notes`、`--pdf-notes`、`--pdf-outlines`、段階表示（`*`・`1)`）、発表者ビュー（`p`）、`--pptx-editable` の制約 | marp、review |
| [伝わるデザイン](https://tsutawarudesign.com/) | レイアウト、表とグラフ、文字組み、配色、配色のバリアフリー | design |
| [高橋メソッド](https://ja.wikipedia.org/wiki/%E9%AB%98%E6%A9%8B%E3%83%A1%E3%82%BD%E3%83%83%E3%83%89)（Wikipedia） | 巨大な文字と最小限の言葉だけで進める。LTの選択肢 | story |
| [Zheng ほか (2025)「PPTAgent」](https://arxiv.org/abs/2501.03936) EMNLP 2025 | 生成したスライドを内容・デザイン・一貫性の3観点で評価する | review |
| [Chen ほか (2026)「X+Slides」](https://arxiv.org/abs/2606.19256) | 聞き手に必要な情報の網羅と出典に基づく正確さを見た目と分けて評価する | review |
| [Anthropic「Skill authoring best practices」](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices) | 目次となる本体と1階層の参照、コピーして使うチェックリスト、検証と修正の繰り返し、決まった処理はスクリプトへ | 本指針の構成、`ovs deck` |
| Anthropic pptx スキル・OpenAI Google Slides スキル・Figma Slides スキル（各社のAI向け手順書、2026-10時点） | 代表の数枚を先に作る。修正後の新しい画像で確かめる。同じ構造の反復・何でも枠で囲む表現・飾りの足し算を避ける | design、review |
| [Anthropic pptx スキル](https://github.com/anthropics/skills/blob/main/skills/pptx/SKILL.md)（2026-11-16 更新版の Visual QA） | 同じ型のスライド同士を比べ、見出しの位置とグラフのラベルの書式をそろえる。数字と単位、数字の桁を別の行に分けない | design、`deck-check.mjs` |

## 説明文の短縮に関する補強（2026-11-01 確認）

| 出典 | 採用した考え方 | 反映先 |
| --- | --- | --- |
| [Kazuki Ota「AI の謎な説明文を直すスキル」](https://zenn.dev/microsoft/articles/explain-before-shorten) | 本文・キャプションの短縮後も動作・因果関係・重要な条件を確認し、禁止や例外の意味を保つ | review |

既存の可読性確認を補強する。見出しの文体や字数の目安は維持し、筆者の実践上の提案を効果が実証された規則とは扱わない。

## 説明のわかりやすさに関する補強（2026-11-29 確認）

| 出典 | 採用した考え方 | 反映先 |
| --- | --- | --- |
| [米田優峻「わかりやすい説明のための10の鉄則」](https://speakerdeck.com/e869120/wakariyasuisetsumei-10-tessoku)（Speaker Deck、2023-04-01） | 難しい言葉と前提知識を聞き手に合わせる。抽象的な説明に具体例を添える。似たグループは似た色にし、段階は濃淡で示す。強調は要点に絞る | design |

既存の規則（1枚1メッセージ、色数の上限、余白、図の1系列強調、現在位置の表示）と重なる鉄則は追加しない。
強調量の目安「5〜10%」と「400文字に図1つ」は筆者の主観と明記されているため数値としては採用せず、強調は内容ブロックごとに1か所までとした。
中高生向けの講演であり、効果が実証された規則とは扱わない。

## 説明の配分と動きに関する補強（2026-12-01 確認）

| 出典 | 採用した考え方 | 反映先 |
| --- | --- | --- |
| [cp-20「slide-craft」](https://github.com/cp-20/slide-craft)（MIT、2026-12-01 時点の SKILL.md と references/anti-patterns.md） | 指摘を他のスライドへ横展開し、繰り返す指摘は手順書や検査に落とす。変換は前・規則・後を1画面に並べる。自明なことを省き、疑われる箇所と全ケースに紙面を使う。例は小さく実際に忠実に。動きは2つの状態をつなぐときだけ使い、200〜400ms、1クリック1変化、動かす前に強調する（ease-out はMarpのテーマから指定できないため採用しない） | SKILL、patterns、design、marp、`deck-motion.mjs` |
| [Marp CLI「Bespoke transitions」](https://github.com/marp-team/marp-cli/blob/main/docs/bespoke-transitions/README.md)（v4.4.0 で動作確認） | `_transition` はその次の境目だけに効く。同じ `view-transition-name` の要素は境目をまたいで変形する。PDFには動きが出ない | marp、`deck-motion.mjs` |

構成案の合意を先に取る、パンくずとプログレスバーを置かない、体言止めの羅列を避ける、全角括弧を警告する、の4点は採用しない。
それぞれ、素材がそろえば初稿まで進む方針、章ラベルとN01の現在位置表示、利用者の文体ルール（見出しは体言止め）、利用者の表記（全角括弧）と衝突するため。
deck-check の重なり・はみ出し・小さな文字は既存の描画検査と重なるため移植しない。
200〜400msは筆者の実践上の目安であり、効果が実証された数値とは扱わない。

## 図の選び方に関する補強（2026-12-26 確認）

| 出典 | 採用した考え方 | 反映先 |
| --- | --- | --- |
| [風林火山「スライド表現集」](https://consul-ai.jp/heihou/slide-expressions/)（146件。名前・用途・見本の文言は全件、プロンプト本文は5件を確認） | 伝えたいことから図を引く並べ方と、手元に案内がなかった8つの図・2つの添え方の候補 | visual-forms |

図の候補を探す入口として使った。各図の条件と使わない理由はこの環境で書いた制作上の判断であり、効果が実証された規則とは扱わない。
利用条件の記載が見当たらなかったため、プロンプトと見本は転載していない。
配色・書体・登場アニメーションはStandardと衝突するため採用しない。省略の波線、歯車・天秤・柱の比喩、戦略の枠組みの常用も採用しない。
