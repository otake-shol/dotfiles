# Design system

## Contents

- Visual character, canvas, color, and surface balance
- Typography and copy
- Density and pacing
- Diagrams, images, icons, and logos
- Charts, screenshots, and evidence
- QA

## Visual character

Aim for calm, concrete, technically credible slides. Combine the readability of an internal operating proposal with the narrative polish of a conference talk. Use warm light pages for explanation, Primary Blue for the ordinary cover, and Deep Navy selectively for section turns, destination blocks, or major conclusions. Do not default every full-bleed slide to the darkest tone.

## Canvas and grid

- Use a 16:9 canvas. For programmatic authoring, prefer 1280 x 720.
- Keep left and right margins near 72 px and top/bottom margins near 56 px.
- Align elements to an 8 px grid.
- Reserve the top-left area for a small section label and the top-right for a page number on light slides. When N01 is active, let the persistent phase navigator own this top orientation area, suppress the redundant section label, and move the page number to a consistent non-conflicting position.
- Place the takeaway title below the active orientation element: the section label or N01. Allocate roughly the lower 55-65% of the slide to the primary visual or evidence.
- Keep dark cover, section, and end slides free of routine page chrome unless it improves navigation. Never put a page number on L18.

## Color tokens

| Token | Hex | Use |
|---|---:|---|
| Primary blue | `#2C63B4` | Ordinary covers, active navigation, key paths, decisive numbers |
| Deep navy | `#123858` | Destination blocks, major conclusions, high-confidence anchors |
| Primary soft | `#DCE8F6` | Supporting text on Primary Blue, secondary emphasis |
| Pale blue | `#ECF2F9` | Quiet bands, inactive states, contextual surfaces |
| Accent orange | `#E86A50` | Tension, exception, inflection, intervention, action |
| Accent soft | `#FBECE7` | Exception surfaces that need dark readable text |
| Warm canvas | `#FAF8F3` | Default light-slide background |
| Mist gray | `#D5DDE6` | Dividers, borders, secondary paths |
| Ink | `#17202A` | Main text on light slides |
| Muted ink | `#65717E` | Supporting copy and source labels |
| White | `#FFFFFF` | Text on Primary Blue or Deep Navy; evidence surfaces used sparingly |

Use no more than three dominant colors on one slide. Treat Accent Orange as a scarce semantic signal, not decoration. Prefer Warm Canvas over pure white for the page background; use white as a local evidence surface rather than turning the slide into a grid of cards.

The verified core contrast pairs are White on Primary Blue `5.91:1`, White on Deep Navy `12.12:1`, Ink on Warm Canvas `15.50:1`, and Muted Ink on Warm Canvas `4.69:1`. Accent Orange on Warm Canvas is only `2.99:1`, so do not use orange for body text. Use an orange line or border, or use Accent Soft with Ink or Deep Navy text instead. If a large orange label is necessary, verify that specific text and background combination independently.

## Color allocation and surface roles

For an ordinary Standard deck, use this deck-level balance as a starting point:

| Color role | Approximate share |
|---|---:|
| Warm Canvas and White | 66% |
| Primary Blue | 18% |
| Deep Navy | 9% |
| Primary Soft, Pale Blue, and Mist Gray | 5% |
| Accent Orange and Accent Soft | 2% |

Treat these values as an overall balance, not a per-slide quota. A cover may be mostly Primary Blue, an evidence slide may be mostly Warm Canvas, and a major conclusion may use more Deep Navy. Across the deck, keep the warm canvas dominant, let Primary Blue carry orientation and the main route, reserve Deep Navy for weight and arrival, and keep orange rare enough that it continues to signal a real exception or intervention.

Use these surface rules consistently:

- Default cover: Primary Blue with White title and Primary Soft supporting copy.
- Standard content slide: Warm Canvas page, Ink title, and Primary Blue for the decisive number or path.
- Evidence surface: White with a Mist Gray boundary; use only where the separation improves reading.
- Destination or conclusion block: Deep Navy with White text.
- Context or inactive state: Primary Soft or Pale Blue with Deep Navy or Muted Ink text.
- Exception or intervention: Accent Orange as a line or boundary, or Accent Soft with Deep Navy text.
- Related items: show items in the same group with tints of one hue, such as Primary Blue, Primary Soft, and Pale Blue, and separate groups by hue. Show ordered steps or levels by tint strength rather than by a new color. Each extra hue adds information the audience must decode.
- Personal message or quote: Pale Blue with a 6 px Primary Blue left bar and Ink or Deep Navy text. Do not give a message Accent Orange or Accent Soft unless the message itself is an exception or a call to action.

## Typography

In the Standard profile, assign fonts by role. Latin letters follow the family of the text they sit in; do not add a separate Latin font.

| Role | Typeface name | Bold |
|---|---|---|
| Deck, section, and slide titles; mid-level labels and callouts | `Zen Maru Gothic` | on |
| Section labels and N01 navigation labels | `Zen Maru Gothic Medium` | off |
| Body copy, sources, tables, and chart text | `Noto Sans JP` | only for the conclusion inside a sentence |
| Figure numbers: the decisive number of a KPI or L14, the L03 section number, L12 takeaway numbers, and page numbers | `Plus Jakarta Sans` | on |

- The Marp theme reaches Medium as `Zen Maru Gothic` at weight 500 and bold at weight 700. `Noto Sans JP` and `Plus Jakarta Sans` are variable fonts and render their true Bold, so a PDF font name such as `PlusJakartaSans-Regular_Bold` does not indicate synthetic bold.
- Set only the figure itself in `Plus Jakarta Sans`, including numeric symbols and Latin units such as `%` or `h`. Put a Japanese unit such as `件` or `倍` in a separate span (`<span class="unit">`) set in `Zen Maru Gothic` bold; Plus Jakarta Sans has no Japanese glyphs.
- Keep numbers inside titles, labels, body copy, tables, and charts in the surrounding family.
- `assets/story-slides.css` declares these families. In an inline SVG chart or diagram, set labels in `Zen Maru Gothic` and other text in `Noto Sans JP`.
- If a font is unavailable in the rendering runtime, substitute `Noto Sans JP`, then `Yu Gothic`. Disclose the substitution in the handoff and do not claim the intended typography.
- Kanji-only navigation labels look almost identical in `Zen Maru Gothic` and `Noto Sans JP` at 10-13 pt. Do not enlarge or embolden them to make the rounded face visible.
- Deck title: 50-58 pt, bold.
- Section title: 40-48 pt, bold.
- Slide title: 35-42 pt, bold.
- Mid-level labels and callouts: 20-26 pt, bold.
- Body: 18-22 pt for core explanatory copy. Use 16 pt only for secondary labels that do not carry the slide's primary argument.
- Section labels, page numbers, and sources: 10-13 pt.
- Use bold for the conclusion inside a sentence, not for whole paragraphs. Emphasize at most one phrase per content area, such as one bullet group, callout, or diagram; when everything is emphasized, nothing stands out, and the audience can no longer find the point at a glance.
- Keep titles to one or two intentional lines. Prefer a manual break at a meaningful phrase boundary.

## Copy

- In a told deck (a talk, LT, kickoff, share session, or proposal that the audience follows once), write titles as claims a presenter can say aloud, not topic labels. In a reference deck (a living plan, operating rules, or a briefing that asks other teams for help, which the audience comes back to), use short noun labels for what the slide holds and carry the point in a one-line lead. Decide the type once per deck before writing titles. Give structural slides plain labels in both types, such as `目次`, `自己紹介`, `Appendix`, `改定履歴`, and `用語集`.
- Keep a typical Japanese claim title around 20-42 characters when possible, and a label title within about 16.
- Use two to four short bullets or one concise explanatory paragraph per content area.
- Add a bottom callout only when the slide's point would be lost without it, and make it state the implication or what the audience should do. Put sources, decision history, and navigation in the speaker notes instead of footnotes; keep a visible source line only on a slide that quotes or excerpts a source.
- Avoid slogans, repeated parallel phrasing, and abstract noun chains such as `〇〇の高度化推進`. Concrete work compounds such as `対応要否` and `PR作成担当` are not abstract; prefer them to soft paraphrases.
- In Japanese schedules and roadmaps, call dated project checkpoints `マイルストーン`, and use the same word in lane names, legends, labels, and notes.
- When the author's private voice skill (`my-voice`) is installed, read its `references/slides.md` for the author's own edits; it extends these rules with examples.
- Write chapter names, agenda items, titles, and labels in plain written Japanese. Keep community slang, nicknames, and spoken fillers out of them; when a nickname such as `草` is the topic, use it in body copy with a short explanation. Check every such string before showing an outline, because wording fixes requested after a draft cost a review round each.
- Match the audience's vocabulary. Replace an acronym, internal system name, or specialist term that the audience may not know with plain words, or define it in a few words where it first appears. When a claim depends on a concept the audience may lack, establish that concept on an earlier slide. Unknown words stop the audience from picturing the claim; keep a term undefined only for an audience that uses it daily.
- Pair an abstract definition, principle, or rule with one concrete example on the same slide, and place the example first when the concept is new to the audience. An example raises the resolution of the claim; a definition alone is hard to picture. Keep the example small and faithful: avoid an example that produces huge values when worked through, and avoid a simplification that contradicts how the real process behaves. Take the example from the supplied material, or use a generic illustration labelled `例` that makes no claim about the subject's facts, such as a sample entry or an everyday situation. When neither is possible or the user asks for definition text only, keep the definition alone; never invent an incident, number, or outcome to supply an example. Apply the same limit to term definitions: explain a term in general words without adding subject-specific facts that the material does not state.

## Motion (HTML presentations only)

PDF and images show each slide's final state, so every slide must make sense without motion. Use motion only when the deck is presented as HTML and the motion connects two states of the same thing.

- Default to no motion. Use it to show a state change of a shared element: the active stage moving along a reused anchor diagram, an emphasis moving to the next point, or a before/after change of the same object. Do not animate decoratively or add a transition to every slide boundary; motion attracts attention, so it must point where the audience should look.
- Move only the shared element's position, size, or color between the two states. Keep unrelated elements still, and move linked parts together.
- Make one click produce one change. Reveal list items one by one only when each item is discussed separately.
- Emphasize the target before moving it, and make the emphasized element the one the audience should watch.
- Keep each transition at 200-400 ms, and reserve motion for the climax or for state changes that are hard to follow otherwise. A longer animation makes the audience wait; a deck full of motion loses the signal.

## Density and pacing

- Alternate explanation, evidence, and synthesis. Do not make every slide equally dense.
- Use a sparse slide only for a real narrative turn: constraint, contradiction, decision, or outcome.
- After two dense evidence slides, prefer a synthesis or model slide before adding more detail.
- Keep working-session detail in the appendix when the audience can inspect it later; do not make a projected slide behave like a document page.
- At 25% thumbnail size, the title and primary visual relationship must remain recognizable.

## Diagrams

### Visual evidence selection

During slide planning, choose the representation that best supports the claim:

| Claim or audience need | Preferred representation | Decision criterion |
|---|---|---|
| Relationship, branching, boundary, or mechanism | Editable diagram | The audience needs to see how parts connect |
| Quantity, trend, or measured comparison | Chart or small table | Supported data and comparable conditions are available |
| UI operation, observed behavior, or an exact documented statement | Real screenshot or artifact | The actual appearance or wording is evidence |
| A definition, premise, question, instruction, or synthesis | Concise text | The audience can understand it directly; a visual would add no useful relationship or evidence |

When the claim needs a more specific form than a bar, line, or simple flow, such as a gap, a target, a distribution, drop-off, or a handoff between roles, choose it with `visual-forms.md`.

Record a compact visual plan with slide number, representation, purpose, asset source or capture conditions, and status (available / to create / missing). Keep it in the outline or deck README. Inspect existing project assets first. When evidence is missing, finish independent diagrams and copy, then request only the material needed for the claim; do not invent an interface, screenshot, output, or measurement.

For an observed UI change, prefer comparable before/after captures and record the version, operation, and session conditions. A documentation screenshot supports the documented rule, not proof that the user reproduced it. Clearly distinguish real captures, schematic diagrams, and measured results. Do not draw rising performance curves without measured data.

### Visual pass

After drafting, review every content slide's representation. Choose a visual only when it makes a relationship easier to understand, supplies evidence, or helps identify the subject. Use these options according to the claim, not as a mandatory ranking:

1. **Real artifact first:** the presenter's own repository, terminal output, settings file, issue, or documentation page whose exact appearance or wording is evidence. Prefer it over a rebuilt mock.
2. **Chart from real data:** counts, trends, or shares that the presenter can recompute from a source such as git history. One highlighted series, values labelled on the bars.
3. **Editable diagram:** a relationship, boundary, or mechanism, such as how a link points to its target or how parts connect.
4. **Concept icons:** familiar marks that help distinguish parallel roles or items. Omit icons that merely repeat clear labels.

Keep concise text when it communicates the claim directly, including definitions and instructions. There is no minimum number or proportion of slides with images or diagrams. Record the chosen representation and its reason in the visual plan; a text-only choice is a valid completed pass. Review existing visuals too: remove decoration and retain diagrams only when the relationships carry meaning. Missing evidence calls for narrowing the claim or recording the gap, not inventing an asset.

- Use diagrams only when relationships, sequence, boundaries, or tradeoffs are clearer visually.
- Prefer flat rectangles, wedge arrows, straight connectors, lanes, and one highlighted exception.
- Create connectors before nodes so lines remain behind objects.
- Keep connector meanings consistent: Primary Blue for the main path, Mist Gray for context, and Accent Orange for friction or intervention. Use Deep Navy for a destination or integration gate, not as a second competing route.
- Avoid tiny labels, decorative or excessive icons, and nested boxes. Split a dense diagram across slides instead. Follow "Icons and logos" for when a mark helps.
- Keep simple diagrams editable as theme components or inline SVG in the Markdown source. Use a generated illustration only for a cover, section atmosphere, or a concept that cannot be expressed cleanly with those shapes.
- When a process, lifecycle, system map, or operating model recurs, preserve its geometry and labels across slides. Change only the active stage, highlighted path, annotation, or before/after scale.
- Use the repeated diagram as navigation and accumulated evidence, not as decorative repetition.
- Distinguish a content-area anchor diagram from page chrome. Use L13 when the process itself is the primary visual; use N01 from `navigation-components.md` when the whole path and current phase must remain visible above different primary layouts.

## Images and illustrations

- Prefer editorial illustrations with matte textures, restrained depth, and ample negative space.
- Keep the palette close to Deep Navy, Warm Canvas, Mist Gray, Primary Blue, and Accent Orange.
- Do not put text inside generated images.
- Place the visual opposite the main text column and preserve useful negative space for the title or explanation.
- Do not reuse the same hero image on multiple slides except as a deliberate background motif.

## Icons and logos

Use a mark when it lets the audience recognize an item before reading its label. A slide that names a recognizable service but shows only text counts as a defect, not a style choice.

- **Logos for named products and services (required):** when a slide names a concrete external product, service, tool, or channel that the audience recognizes by its mark, such as Datadog, Slack, GitHub, an AWS service, or an AI tool, place its official mark next to that item. This applies inside tables and flows too: put the mark beside the column header that names the product, or at the start of the cell or line that names it. Name the product in the same item's text; a logo never stands alone. Use one mark per product.
- **Concept icons for labeled items:** add a line icon to a flow step, list item, fact, or function only when the icon maps one-to-one to that item's label and reinforces it. A short table whose rows are kinds, roles, channels, or steps, up to about five rows, gets one icon per row beside the label in its first column. Do not use icons as decoration, to fill space, or to signal status, success, or severity.
- **Scannable categories:** when a column repeats a few categories, such as workspaces, environments, or teams, show each category as a colored chip instead of plain text. Give all chips in that column the same width so the text that follows them lines up.
- **One family, one size, one color rule:** use one icon family for the whole deck, such as Lucide (ISC). On one slide, give every mark in the same role the same displayed size, usually 20-36 px, and align it with its label. Draw concept icons in the profile's primary blue on light surfaces and in White on primary-blue or dark fills; keep logos in their own brand colors.
- **Density:** keep to about five or six marks per slide. Do not add icons to every bullet of a long list, to dense numeric tables with many rows, or to slide titles. When the required logos and the row icons exceed the limit, keep the logos and drop the least useful concept icon.
- **Slides without marks:** keep L01, L03, L12, L14, L17, and L18 free of concept icons and third-party logos; their title and structure already carry them.
- **How to obtain marks:** fetch concept icons with `scripts/fetch-icons.sh <assets-dir> <name>...`, which downloads the current `lucide-static` package, recolors the stroke to Primary Blue (or White with `ICON_COLOR=#FFFFFF`), and copies only the named icons into `<assets-dir>/icons`. Export product logos with `node scripts/export-brand-marks.mjs <assets-dir> <id>...`, which writes the bundled catalogue entry (`assets/brand-marks/`) unchanged into `<assets-dir>/logos` and prints its provenance. Record the Lucide version and each logo's provenance in the deck README. Delete fetched icons the deck does not use.
- **Sources and integrity:** prefer assets already in the project, then a vetted local catalogue that records provenance, such as the brand-mark catalogue in `assets/brand-marks/`, then the owner's official media kit. Do not recolor, crop, stretch, outline, or redraw a logo, and follow the owner's brand guidelines. When no licensed source is available, omit the mark instead of drawing an imitation. Use SVG directly; when only a raster source exists, use one of at least four times the displayed size. Give every mark alt text, and record logo and icon sources in the speaker notes or the deck README.
- **Organization logos:** add an organization's own logo only when the user supplies it with its brand rules for the deck, and never pair it with third-party logos, which identify tools only.

## Charts and evidence

- Show only the data needed to support the current claim.
- Highlight one ordinary series in Primary Blue. Use Accent Orange only when the highlighted point is an exception, intervention, or inflection; mute the rest.
- Remove chart junk, heavy borders, unnecessary legends, and redundant labels.
- Put the meaning in the title or an adjacent callout instead of making the audience infer it.
- Add the source in speaker notes and, when audience-relevant, a small visible source line.
- Prefer one decisive metric, comparison, or inflection per slide. Move full KPI tables to the appendix unless the audience must inspect the table to decide.
- Distinguish observation, interpretation, and causal claim. Use cautious language when the evidence shows correlation or timing but not causality.
- Build charts from real data in the theme's `.bars` component (horizontal comparison) or as an inline SVG generated from the data (time series). Label values directly on the marks, mute the context bars in Primary Soft, and record the query or command that produced the numbers in the speaker notes. Recompute the numbers just before the talk and keep the as-of date in the source line.

## Screenshots and reference artifacts

- Never shrink a full schedule, spreadsheet, chat thread, code editor, architecture canvas, or web screen and expect the audience to read it.
- Crop to the decisive region, enlarge it, and add one annotation that explains what to notice.
- Capture web pages in a logged-out browser at deviceScaleFactor 2. When the decisive region is a list or table inside a wide page, narrow the viewport (about 760 px) so the page reflows and the text becomes large relative to the crop; then crop the rows that carry the claim. At its displayed size on the slide, body text in the capture should read at about 18 px or larger; if it does not, crop fewer rows or columns instead of shrinking.
- Reuse captures the presenter already published, such as screenshots attached to their own issue or pull request, before staging a new capture. Record where they came from.
- Preserve the source meaning when cropping or annotating. Keep the original capture separately and record the URL or supplied file, capture date, and relevant version or conditions in notes or the deck README. Keep annotation text separate from the source image so it remains editable.
- When both overview and detail matter, use an overview slide followed by a zoom slide or use one overview thumbnail plus one readable crop.
- Rebuild small tables and simple flows with Markdown tables or theme components. Use a raw screenshot only when authenticity is evidence.
- Replace raw URLs with a short source label or speaker-note link. Do not let URLs become visual content.
- Remove or redact names, avatars, internal identifiers, and confidential data unless the user explicitly authorizes their inclusion.

## QA

- Check intentional title wrapping, body overflow, object overlap, page-number consistency, and source legibility.
- Compare slides of the same layout with each other: titles sit at the same position, and chart axis and data labels share one color, font, and size.
- Keep each figure on the same line as its unit and its other digits; `ovs deck verify` warns with `render/split-number` when they wrap apart.
- Inspect every slide at full size after rendering, using the images that `scripts/build.sh` writes.
- Confirm that the visual hierarchy is obvious at a glance: section, claim, evidence, implication.
- Confirm that orange always has a meaning.
- For an HTML presentation with motion, inspect the mid-transition and settled frames: confirm that each step changes one thing, unrelated elements stay still, and the emphasized element is the one that moves.
- Confirm that each content area has at most one emphasized phrase, that items in one group share a hue, and that every acronym or specialist term is either familiar to the audience or defined where it first appears.
- In the Standard profile, confirm that titles, labels, and navigation use `Zen Maru Gothic`, body and chart text use `Noto Sans JP`, only figure numbers use `Plus Jakarta Sans`, and any font substitution is disclosed.
- Confirm that the deck-level color balance remains warm and light overall, Primary Blue carries the main orientation, and Deep Navy is selective rather than the default full-page background.
- Confirm that no small text relies on Accent Orange against Warm Canvas.
- When N01 applies, confirm that its coordinates, phase labels, order, active-state treatment, and omission rules remain consistent across the deck.
- Confirm that no title, bottom note, screenshot, or diagram label is clipped by the canvas edge.
- Confirm that every screenshot annotation and every table cell needed for the argument is readable at fit-to-window size.
- Confirm that every logo has its product named in the same item, uses official unmodified artwork, and has its source recorded.
- Confirm that concept icons come from one family, map one-to-one to labeled items, share one size per role on each slide, and stay off L01, L03, L12, L14, L17, and L18.
- For a new presented Standard deck, confirm that exactly one L18 follows L12 and adds no new content. Preserve existing decks' structure unless migration is requested.
- Confirm that draft prompts, empty section pages, asset-library pages, and duplicate agenda slides are not present in the audience-facing deck.
