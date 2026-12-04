# T-051 — Track KaTeX 0.19.1 (from 0.17.0)

**Milestone:** M10 (upstream sync)  **Status:** done  **Depends on:** —

## Scope
Bump the oracle (`reference/`) and the site's vendored KaTeX to 0.19.1 and port every
upstream change that affects parsing or the box tree. Upstream fonts, font metrics,
symbols, spacing tables and SVG geometry are unchanged (regenerated and compared).

Ported: `\reflectbox`/`\mathreflectbox`/`\mapsfrom`/`↤` (0.18.7), braced `\big{(}`
(0.18.3), `\htmlData` `{,}` escape (0.18.1), literal `%` in raw arguments (0.19.1),
`\char` U+10FFFF (0.18.5), character-group validation for environment names /
`alignedat` / `\@char` (0.18.4), trailing tagged/numbered rows in `align` (0.18.6/0.18.8),
`symbolNotInFont` strict reporting and `null`-returning strict callbacks warning
(0.18.11/0.19.0), `katex-` class prefixes on emitted classes (0.18.0).
Not applicable: CSS-only changes, TypeScript typings, prototype-pollution hardening.

Found and fixed on the way: the spacing pass dropped `prev` after recursing into a
fragment (lost the thick space after `\mapsfrom`); the fixture harness loaded fonts via
`file://`, which headless Chromium now blocks, so every committed PNG and `pixelBox`
had been rendered with fallback fonts.

## Acceptance criteria
- Oracle dimension gate 30/30, now also gating root width (pixel-derived oracle) with
  the pre-existing gaps listed as known-approx (→ T-052).
- `dart analyze --fatal-infos` clean; `dart test` all green.
- `katex` Flutter tests: no new failures vs `main` (7 pre-existing golden failures → T-053).
