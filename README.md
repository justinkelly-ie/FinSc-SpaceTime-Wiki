---
title: FinSc-Space-Wiki README
---

# FinSc-Space-Wiki

**Literate Idris 2 specifications and `QTT 0` proofs for [`FinSc-Space`](../FinSc-Space).**

## Pages

- [`SpaceSterlingSpec.md`](Library/Wiki/SpaceSterlingSpec.md) — Overview of `FinSc-Space` and full Sterling Definition Audit (Recognition + Equality across every `data`/`record` type).
- [`SpaceGeometrySpec.md`](Library/Wiki/SpaceGeometrySpec.md) — Literate walkthrough and `QTT 0 Refl` proofs covering Rational Chromogeometry, the Triple Quad Formula, the Spread/Cross/Triple Spread Laws, Special Relativity (`redMetric` Twin Paradox, $\gamma^2$, Einstein velocity addition, non-commuting $SO(3;\mathbb{Q})$ vs. $SO(1,2;\mathbb{Q})$ `frameActionBox` frames, coordinate-free `classifyPlaneOn` & $\mathbb{Z}_2$ bipartite grading), and intrinsic Regge discrete curvature (`det`).
- [`SpaceDynamicsSpec.md`](Library/Wiki/SpaceDynamicsSpec.md) — Literate walkthrough and `QTT 0 Refl` proofs covering frame-blind local quadratic exchange (`EvolutionState`, `DynamicsParams`, `loadBox`, Bresenham `throttleBox`), zero-tag 5-shape `Configuration` packing, and closed linear `App1` universe handles.

## Building & Running

```bash
cd FinSc-Space-Wiki
idris2 --build finsc-space-wiki.ipkg
./build/exec/finsc-space-wiki
```

## License

Released under the MIT License.
