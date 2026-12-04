# T-052 — Close root-width gaps found by the width oracle

**Milestone:** M10  **Status:** todo  **Depends on:** T-051

The width oracle added in T-051 (`pixelBox.width / 58.08`) matches the port to ~0.001em
on 25/30 gallery entries. Known gaps (width-only known-approx in
`oracle_dimension_test.dart`):

- Fractions are 0.24em narrow (`frac-a-b`, `left-right-frac`, `mathreflectbox-frac`,
  `cases`): KaTeX wraps `\frac` in two 0.12em `nulldelimiter` spans.
- `greek-alpha-beta` is 0.057em narrow: KaTeX adds the math-italic correction
  (β 0.0528em, α 0.0037em) as `margin-right`.

## Acceptance criteria
- `_knownApproxWidth` is empty; width gated for all gallery entries.
