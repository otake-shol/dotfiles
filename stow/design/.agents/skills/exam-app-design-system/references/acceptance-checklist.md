# Acceptance checklist

## Audit

対象アプリで次を確認する。

- `constants/theme.tokens.js` が色、文字、余白、角丸、影の正本か。
- `constants/theme.ts` と `tailwind.config.js` が同じトークンを参照しているか。
- ルートでNativeWindのテーマ変数が供給されているか。
- `constants/Colors.ts`、`dark:`、画面内HEXの旧経路が残っていないか。
- `components/ui/` のButton、Card、Chip、ListRow、EmptyStateなどが再利用されているか。
- `components/icons/` のアイコンが意味を持ち、既成セットだけに依存していないか。
- `docs/design-system.md` に未置換の `{{...}}` が無いか。
- QGuideの役割、登場箇所、非表示時の代替、Reduced Motionが定義されているか。
- 状態がラベルと視覚表現の2経路以上で伝わるか。
- 「生成UIの癖」の兆候が理由なく残っていないか。
- ライト、ダーク、本文サイズ、iPad、アクセシビリティのテストがあるか。

代表的な探索:

```bash
rg -n 'dark:|#[0-9A-Fa-f]{6}' app components
rg -n 'Colors|theme\.tokens|useTheme|useThemeVars' app components constants hooks tailwind.config.js
rg -n '\{\{[^}]+\}\}' docs/design-system.md
rg --files components/ui components/icons components/character __tests__
```

検索結果は自動修正せず、SVG path、コメント、テストfixtureなどの誤検出を確認する。

## 生成UIの癖

兆候・直し方・残してよい場合は [共通レビューの「生成UIの癖」](../../../design/design-intent.md) を正本とする。
変更した画面と監査対象の画面に共通の表を当てはめ、下の試験アプリ固有の補足を合わせて判断する
（癖は全アプリへ同じ形で広がるため、1画面ごとの手直しではなく監査の項目として持つ）。

監査で見る画面は、タブの各画面、問題を解く画面、解説、課金画面、起動時に出るモーダルとする。

| 共通の表の兆候 | 試験アプリでの補足 |
| --- | --- |
| 左端の色付きの線 | 正誤・分野・解説の種別を示し、文字のラベルもある線は残してよい。お知らせや特典の囲みを目立たせるだけの線は外す |
| 読まなくても操作できる文 | 問題文と解説が目に入りやすいかで判断する |
| 売り文句・内部の用語 | 試験の正式名称は残してよい |
| 集計タイル・絞り込み・補足行 | 対象の作業は「解く・読む・復習へ戻る」とする |
| 全行のバッジ | 無料・有料の区別は残してよい。学習の状態（済み・苦手・未着手）は状態表現として扱い、数えない |
| 右端だけが押せる行 | `components/ui` に ListRow があれば使い、無ければ行全体を `Pressable` で包む |
| 参考画面の確認 | 取り入れた点はプロフィールに残す。プロフィールが無いアプリの監査では「記録なし」と報告する |
| スケルトン | 2026-12-25 時点でどのアプリも使っていない。導入するときに適用する |

代表的な探索:

```bash
rg -n 'borderLeftWidth|border-l-[0-9]' app components
rg -n '<Modal' app components
rg -n -i 'badge|rounded-full|rounded-pill' app components
```

検索で分かるのは左線・モーダル・バッジの所在だけで、癖かどうかは画面を見て判断する。
残りの項目は代表画面の目視で確認する。件数だけを見て一括で置き換えない。
Tailwind の既定色（`amber-400` など）での色分けを見つけたら、癖かどうかとは別に Audit の旧経路として報告する。

追加時点（2026-12-25）の実測は試験アプリ21個の `*.tsx` で、左線（`borderLeftWidth|border-l-[0-9]`）が203箇所、`Badge` を含む行が251箇所。
試運転の記録は [evals/2026-12-25-generated-ui-habits.md](../evals/2026-12-25-generated-ui-habits.md)。

## Required architecture

- [ ] 共通仕様とアプリ固有プロフィールが分離されている。
- [ ] `theme.tokens.js` が唯一の値の正本である。
- [ ] classNameとReact Native propsが同じトークンを参照する。
- [ ] light/darkでsemantic keyが一致する。
- [ ] 分野色と状態色の衝突をテストで禁止する。
- [ ] 本文サイズ設定が問題文・解説・補助本文だけへ適用される。
- [ ] 主要UIがプリミティブを通して一貫している。
- [ ] 状態が色や透明度だけに依存しない。
- [ ] QGuideを非表示にしても情報と操作が成立する。
- [ ] 共通素材の正本とアプリ固有素材の境界がプロフィールに記録されている。

## Verification

lockfileと `package.json` に従ってコマンドを選ぶ。最低限、次を確認する。

1. 型チェック
2. Lint
3. theme tokenとデザイン規約のユニットテスト
4. 変更したUIの関連テスト
5. 代表画面のlight/dark、本文サイズ、iPhone/iPadの目視
6. 動きがある場合はReduced Motion

変更した画面には [意図と利用者負担の共通レビュー](../../../design/design-intent.md)
の「選択と操作の公平性」「完成物の確認」も適用する。問題を解く、解説を読む、復習へ戻る
などの対象操作を通し、装飾や割り込みが妨げないことを確認する。
通知・同意・登録の要求を変更した場合は拒否・後で・取消の経路も確認する。

教材図解を変更した場合は、対象アプリ固有のregistry生成、参照整合、
React Native非対応要素、ファイルサイズの検証も実行する。

## Completion evidence

完了は次の証拠が揃ったときだけ報告する。

- 実装ファイルとプロフィールの差分
- 残存する旧経路の検索結果、または意図的に残す理由
- 実行した検証コマンドの終了コード
- 代表画面の確認対象と結果
- 「生成UIの癖」で見つけた兆候と、直した・残した（理由つき）・未判断の区別
- 未移行項目の一覧と完了条件
