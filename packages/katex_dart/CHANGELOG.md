# Changelog

## 0.2.0

Tracks KaTeX **0.19.1** (was 0.17.0). Fonts, font metrics, symbols, spacing tables and SVG
geometry are unchanged upstream.

- New: `\reflectbox{…}`, `\mathreflectbox{…}`, `\mapsfrom` and `↤` (KaTeX 0.18.7).
  `SpanNode.reflect` marks a horizontally mirrored span; the SVG serializer emits
  `transform="matrix(-1,0,0,1,w,0)"`.
- New: braced delimiter arguments such as `\big{(}` (0.18.3).
- New: `\htmlData` accepts `{,}` as an escaped comma (0.18.1); raw arguments (`\htmlClass`,
  `\htmlId`, …) keep a literal `%` (0.19.1); `\url`/`\href` restore the caller's catcodes.
- New: strict mode reports missing character metrics as `symbolNotInFont`, and a strict
  function returning `null` now warns instead of ignoring (0.18.11 / 0.19.0). Non-ASCII input
  is reported as `unknownSymbol` / `unicodeTextInMathMode` at parse time, as in KaTeX.
- Fix: thick space after a relation built through a fragment (`\html@mathml`, e.g.
  `\mapsfrom`) was dropped — the spacing pass now carries the previous atom out of
  fragments, as KaTeX does.
- Fix: `\char` accepts U+10FFFF (0.18.5); invalid environment names and non-numeric or zero
  `alignedat` column counts raise `ParseError` instead of a type/format error (0.18.4).
- Fix: numbered `align` keeps a final row ended with `\\` and manually tagged empty final
  rows (0.18.6 / 0.18.8).
- Breaking (SVG `class` attributes only): internal classes follow KaTeX 0.18's `katex-`
  prefix — `katex-accent`, `katex-overline`, `katex-underline`, `katex-root`,
  `katex-newline`.

## 0.1.1

- Bump `args` to ^2.7.0, `meta` to ^1.18.3

## 0.1.0

Initial release. A fresh pure-Dart port of [KaTeX](https://katex.org) — no Flutter dependency.

- Pipeline: Lexer → MacroExpander → Parser → parse-node AST → builders → backend-agnostic
  **box tree** → SVG.
- Public API: `renderToBox(tex, {options})` and `renderToSvg(tex, {options})` + `KatexOptions`.
- CLI: `dart run katex_dart "\frac{a}{b}"` emits self-contained SVG.
- Coverage: fractions, sub/superscripts (+ primes), roots (+ index), big operators
  (`\sum`/`\int`/`\prod`/`\oint`/`\bigcup`) with limits/nolimits, `\left…\right` and sized
  delimiters, accents (incl. stretchy `\widehat`/`\vec`/`\overrightarrow`), fonts
  (`\mathbf`/`\mathbb`/`\mathcal`/…), colors, sizing/styling, spacing, and environments
  (`matrix`/`pmatrix`/`bmatrix`/`aligned`/`cases`).
- Verified against original KaTeX (pinned 0.17.0): box dimensions match the KaTeX oracle on the
  full test gallery within tolerance (most exactly).
- Vendored KaTeX fonts (SIL OFL) embedded in SVG output via `@font-face`.

Stretchy delimiters/accents beyond the Size4 glyph and the full macro set are incremental
follow-ups.
