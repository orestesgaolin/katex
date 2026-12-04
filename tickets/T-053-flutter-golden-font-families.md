# T-053 — Flutter golden harness registers the wrong font family names

**Milestone:** M10  **Status:** todo  **Depends on:** —

`packages/katex/pubspec.yaml` declares one family per variant (`KaTeX_Main-Regular`,
`KaTeX_Main-Bold`, …) and the painter selects `packages/katex/KaTeX_<Family>-<Variant>`,
but `test/golden_test.dart` / `svg_glyph_golden_test.dart` register `KaTeX_Main` etc. The
goldens therefore render fallback glyphs, and 7 golden tests fail on `main` (2026-12-04).
Registering each `.ttf` under `packages/katex/<file stem>` renders real glyphs.

## Acceptance criteria
- Loader registers the variant family names; goldens regenerated and reviewed; 0 failures.
