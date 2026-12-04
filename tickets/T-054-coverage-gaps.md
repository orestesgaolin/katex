# T-054 — Coverage gaps seen while porting 0.19.1

**Milestone:** M6 (expansion)  **Status:** todo  **Depends on:** —

- `gather` / `gather*` environments are not implemented ("No such environment: gather").
- `\notag` / `\nonumber` are undefined.
- Accented Unicode letters (e.g. `é`) are not decomposed via KaTeX's `unicodeSymbols`, so
  strict mode reports `unknownSymbol` where KaTeX reports `unicodeTextInMathMode`.
