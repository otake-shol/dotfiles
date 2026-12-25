# Visual forms

Read this when a slide's claim calls for a chart or an editable diagram and a plain bar, line, table, or layout component does not show the claim directly.
Decide first in `design-system.md`'s Visual evidence selection whether the slide needs a visual at all.
This file only selects the form. Colors, fonts, type floors, and motion stay with `design-system.md` and `marp-output.md`.

## Choose by claim

Start from the sentence in the slide title. Keep the simplest form that shows it; a familiar bar beats a rarer form that shows the same thing, because the audience does not have to learn how to read it.

| The claim is about | Form | Conditions that keep it honest | Build with |
|---|---|---|---|
| The gap between two values for each of several items | Dumbbell | Both values share one unit and one axis. Label both ends and sort by the gap or by the later value. When the claim is a change of rank, use a slope chart instead | Inline SVG |
| Whether each result reached its own target | Bullet | Show the actual value as a bar and the target as a short Deep Navy line. Add good/poor bands only when the supplied material defines them. Without a target, use `.bars` | Inline SVG |
| How composition differs between groups or periods | 100% stacked bar | Every bar totals 100% of the same kind of whole. Print the base size, because equal bar lengths hide different totals. Highlight one segment and keep the segment order fixed | Inline SVG |
| How values spread, or where most cases fall | Histogram | Needs the individual records, not only an average. Use equal bin widths, start counts at zero, and state the number of cases. Mark the median only when it was computed | Inline SVG |
| Where people or items drop out across ordered stages | Funnel | Every stage counts the same population within the same period. Label the count and the share that remains from the previous stage, and say which rate it is; when the claim is about loss, state the number and share lost in the annotation. Highlight the stage the claim names. Draw bar lengths in proportion, not a decorative cone | `.bars`, one `.bar` per stage |
| Which factor moves a number | Driver tree | Parents equal their children by an explicit `×` or `+`, and the units work out. Put values only where the material supplies them. Highlight the one branch the talk acts on | Inline SVG |
| Which smaller questions settle a large question | Issue tree | Children are questions at one level of detail, without overlap. Mark the branch the deck answers. Do not present it as a finding: it organizes questions and proves nothing | Inline SVG |
| Where work waits or changes hands between roles | Swimlane | One lane per role, time in one direction, and an arrow only for a real handoff. Highlight the handoff the claim names. Put waiting time on it only when measured | L11 `.lanes` for two roles; inline SVG for more |

Before drawing by hand, check whether OVS already provides the form with `ovs list charts` and `ovs list pm`. It covers bar, line, stacked bar, dot, slope, scatter, heatmap, waterfall, small multiples, progress, Gantt, RACI, and others. For the forms above that OVS does not draw, the lint's `slide/hand-svg` info is expected; generate the SVG coordinates from the data instead of placing marks by eye.

## Mark what the audience should notice

| Need | Treatment | Conditions |
|---|---|---|
| Separate a forecast or unconfirmed value from actuals | Solid mark for actuals; dashed outline or line for the forecast, with the words `実績` and `見通し` on the chart | State whose forecast it is and its assumption. Never extend a line past the data without a supplied forecast |
| Point to one row or column of a table | Fill that row or column with Primary Soft, or outline it; leave the rest plain | One row or one column per table, matching the title. Keep Ink text on the fill and say in words why it is marked, so that color is not the only cue |

In Marp, mark a table column or row on that slide only:

```html
<style scoped>
/* Third column; for a row, use tbody tr:nth-child(3) td */
th:nth-child(3), td:nth-child(3) { background: #DCE8F6; }
</style>
```

## Leave these out

- **Broken or shortened bars:** bar length is the comparison, so cutting one bar falsifies it. State the outlier in the title, or split the chart.
- **Gears, scales, and pillars as metaphors:** they look like a mechanism, a measurement, or a structure without showing one. Use L07, L06, or a short list.
- **A named framework (SWOT, 3C, 7S, and similar) as a default frame:** filling every box produces an inventory instead of a claim. Use one only when the user supplies or asks for it.
- **A form chosen for variety:** repeating the same clear form is better than making the audience learn a new one.
