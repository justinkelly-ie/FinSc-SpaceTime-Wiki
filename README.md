---
title: FinSc-SpaceTime-Wiki README
---

# FinSc-SpaceTime-Wiki

**Literate Idris 2 specifications and `QTT 0` proofs for [`FinSc-SpaceTime`](../FinSc-SpaceTime).**

> **Overview Essay:** [Arc I.3 — Geometry Generates Its Own Time](https://justinkelly-ie.github.io/2026/12/20/geometry-generates-its-own-time-rational-spacetime-and-goh-fuel.html) · [Wiki & Proof Index](https://justinkelly-ie.github.io/wiki/)

## Pages

- [`SpaceSterlingSpec.md`](Library/Wiki/SpaceSterlingSpec.md) — Overview of `FinSc-SpaceTime` and full Sterling Definition Audit (Recognition + Equality across every `data`/`record` type).
- [`SpaceGeometrySpec.md`](Library/Wiki/SpaceGeometrySpec.md) — Literate walkthrough and `QTT 0 Refl` proofs covering Rational Chromogeometry, the Triple Quad Formula, the Spread/Cross/Triple Spread Laws, `GohSpread`, Special Relativity (`redMetric` Twin Paradox, $\gamma^2$, Einstein velocity addition, non-commuting $SO(3;\mathbb{Q})$ vs. $(1+3)D$ $SO(1,3;\mathbb{Q})$ `rotorMatrixOn` / `rotatePlanarVector` frames, coordinate-free `classifyPlaneOn` & $\mathbb{Z}_2$ bipartite grading), and intrinsic Regge discrete curvature (`det`).
- [`SpaceDynamicsSpec.md`](Library/Wiki/SpaceDynamicsSpec.md) — Literate walkthrough and `QTT 0 Refl` proofs covering parameter-free frame-blind local quadratic exchange (`EvolutionState`, `1/(2D+1)` retarded `loadBox`, mutual interior Bresenham `throttleBox` / `paceStreamStep`, uniform operator-axis closure `nextEmergentAxis` / `isAxisAlgebraClosed`), zero-tag 5-shape `Configuration` packing, and closed linear `App1` universe handles.

## Building & Running

```bash
cd FinSc-SpaceTime-Wiki
idris2 --build finsc-spacetime-wiki.ipkg
./build/exec/finsc-spacetime-wiki
```

## License

Released under the MIT License.
