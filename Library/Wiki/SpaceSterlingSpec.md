# Sterling Definitions in `FinSc-SpaceTime`

`FinSc-SpaceTime` is the **Layer 2** `Time.{Horizon, Stream}`, observer-free geometry, and blind evolution library built directly over `FinSc-Box`. Its modules divide cleanly into five roles:
- `FinScSpaceTime.Time.Horizon` — intrinsic `GohBound`/`selfBoundOfRecBox`, `Time` horizons, `frozenHorizonTime`, `zoomTime`/`zoomSpace`, `applyZoom`/`invertZoom`, and zero-sum `packZoomSpec`/`unpackZoomSpec`.
- `FinScSpaceTime.Time.Stream` — `StreamStep`, `Stream`, generic `streamNatBox`, Bresenham `paceStreamStep`/`paceStreamSteps`, labeled `SolidifiedStream` (`StreamStats = Box BoxInt (Fin 6)`), and `freezeStateStreamWith`/`freezeStreamWith`.
- `FinScSpaceTime.Geometry.Affine` — emergent spatial atoms (`axisAtom`), sparse coordinate stencils (`spaceUnitAxes`, `configUnitAxes`, `activeAxisAtomsOf`), dimension-polymorphic nested `Box` metric pairings (`blueMetric`, `redMetric`, `greenMetric`), `quadreaPoly` (historically Archimedes' quadrea), intrinsic $3\times 3$ vertex Gram determinants (`FinScBox.NestedBox.det`), and universal polynomial-ring `QTT 0` theorems over `Box BoxInt (Space n)`.
- `FinScSpaceTime.Geometry.Projective` — division-free projective `Proportion`s, metric-polymorphic spreads and crosses (`spreadBetween`, `crossBetween`, `spreadFromQuadrances`), universal `QTT 0` proofs of the Spread Law, Cross Law, and Blue+Red Triple Spread Laws, coordinate-free `reflectionMatrixOn`/`reflectVector` and `rotorMatrixOn`/`rotatePlanarVector` unifying $SO(n;\mathbb{Q})$ and $(1+3)D$ $SO(1,3;\mathbb{Q})$, `CausalLorentzType` / `classifyPlaneOn`, general $\mathbb{Z}_2$ bipartite `filterNestedBox` + `partitionDiagOffNested` collapse, and `RecBox` Caret laws.
- `FinScSpaceTime.Geometry.GohSpread` — Rational Trigonometry `PolyNumber` instances (`spreadZ`, `gohDivisorBox`, `gohPsiFactor`, `gohDivisorFactors`) with zero `Time` imports.
- `FinScSpaceTime.Dynamics.{Evolution, Universe}` — frame-blind parameter-free local quadratic exchange (`EvolutionState`, `Universe = ClosedBox Configuration`). Crucially, `Dynamics` may import `Time.{Horizon, Stream}`, `Geometry.Affine`, and `Geometry.GohSpread` and **never** imports `Geometry.Projective`.

```idris
module Wiki.SpaceSterlingSpec

import FinScBox
import FinScSpaceTime

%default total
```

## Sterling Definition Audit Table (`FinSc-SpaceTime`)

Following *Rebuilding Pure Mathematics*, each named `data` or `record` type in `FinSc-SpaceTime` is classified below against its explicit **Recognition** and **Equality** procedures:

| Type                       | Module & Definition                                                                        | Sterling?              | Recognition, Equality & Rationale                                                                                                                                                                                                                             |
| :------------------------- | :----------------------------------------------------------------------------------------- | :--------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `GohBound`                 | `Time.Horizon` — `record GohBound (boundSteps : Nat)`                                      | **Yes**                | Finite `Nat` yield bound; `Eq GohBound`.                                                                                                                                                                                                                      |
| `Time`                     | `Time.Horizon` — 6-way horizon classifier                                                  | **Yes**                | **Recognition:** `isValidTime` (`low <= high` on `StaticTime low high`). **Equality:** `Eq Time`.                                                                                                                                                             |
| `StreamStep a`             | `Time.Stream` — `StreamDone \| StreamSkip \| StreamYield a`                                | **Yes**                | Sterling whenever `a` has `Eq` (`Eq a => Eq (StreamStep a)`).                                                                                                                                                                                                 |
| `StreamFreezeReason`       | `Time.Stream` — 3-way freeze outcome                                                       | **Yes**                | Finite 3-constructor enumeration; `Eq StreamFreezeReason`.                                                                                                                                                                                                    |
| `StreamStats`              | `Time.Stream` — `Box BoxInt (Fin 6)`                                                       | **Yes**                | Canonical `Fin 6`-indexed `Box` summarizing freeze tick, yields, steps, skips, and remaining budgets; `Eq`, `Ord`, `Show`.                                                                                                                                    |
| `SolidifiedStream a`       | `Time.Stream` — 3-field static freeze residue `(residueState, freezeReason, streamStats)`  | **Yes**                | Sterling whenever `a` has `Eq`: all 3 fields checked in `Eq` (`StreamStats` includes `RemYield` & `RemSteps`).                                                                                                                                                |
| `Stream t a`               | `Time.Stream` — `(startTick : Nat, stepAt : Nat -> StreamStep a)`                          | **No (Procedure)**     | Wraps an unbounded generating procedure `Nat -> StreamStep a`; extensional equality over all `Nat` is not finitely decidable until frozen into a `SolidifiedStream`.                                                                                          |
| `Proportion`               | `Geometry.Projective` — `record Proportion (propNum, propDen : BoxInt)`                    | **Yes**                | **Recognition:** `isValidProportion` excludes `[0 : 0]` (`isAffineRatio` additionally excludes `den == 0`). **Equality:** cross-multiplication `p1.propNum * p2.propDen == p2.propNum * p1.propDen` restricted to valid proportions, preserving transitivity. |
| `CausalLorentzType`        | `Geometry.Projective` — 5-way causal regime enum (`classifyPlaneOn`)                       | **Yes**                | Finite 5-constructor inductive type classifying any 2-key planar operator via `tr^2` vs. `4 * det`; structural `Eq CausalLorentzType`.                                                                                                                        |
| `EvolutionState`           | `Dynamics.Evolution` — `Box (Box (Box BoxInt Configuration) Configuration) (Fin 3)`        | **Yes**                | **Recognition:** `isCanonicalEvolutionState` checks `isCanonicalNestedBox` and exact symmetry/antisymmetry on all 3 channels (`0 = polarityBox`, `1 = loadBox`, `2 = throttleBox`). **Equality:** derived from `Box` (`Eq EvolutionState`).                   |
| `ClosedBox s` / `Universe` | `Dynamics.Universe` — linear `App1` universe handle (`Universe = ClosedBox Configuration`) | **No (Linear Handle)** | Opaque QTT `1` runtime handle enforcing closed causal evolution; `closeClosed0D` extracts the Sterling inner state.                                                                                                                                           |
| `PureObservation uIn out`  | `Dynamics.Universe` — linear `1 uOut` witness with `0 same`                                | **No (Linear Handle)** | QTT `1` linear non-interference wrapper certifying read-only inspection (`uOut = uIn`); equality applies to its extracted value `val : out`.                                                                                                                  |

## Compile-Time `QTT 0` Sterling Verification

```idris
public export
0 prfSpaceSterlingSuite :
  (let pZero = MkProportion 0 0
       pHalf = MkProportion 1 2
       pTwo4 = MkProportion 2 4
       st    = seedBoundDipole [0, 0] [0, 1] 10
       stM   = mkEvolutionState (polarityBox st) BoxLeaf BoxLeaf
       s1    = MkSolidifiedStream (MkBoxInt 1) NaturalCompletion (mkStreamStats 1 0 1 0 1 4)
       s2    = MkSolidifiedStream (MkBoxInt 1) NaturalCompletion (mkStreamStats 1 0 1 0 1 5)
   in not (isValidProportion pZero) &&
      isValidProportion pHalf &&
      isAffineRatio pHalf &&
      (pHalf == pTwo4) &&
      not (pZero == pHalf) &&
      isCanonicalEvolutionState st &&
      (st == stM) &&
      (gohSubTicks == 4) &&
      isAxisAtom (axisAtom 0) &&
      not (isAxisAtom emptyRecBox) &&
      isJust (toSubsetBy isValidProportion pHalf) &&
      isNothing (toSubsetBy isValidProportion pZero) &&
      (HyperbolicLorentzBoost == HyperbolicLorentzBoost) &&
      isValidTime (StaticTime 0 1) &&
      not (isValidTime (StaticTime 5 0)) &&
      not (s1 == s2) &&
      isPolyNumber (spreadZ 3) &&
      isPolyNumber (gohPsiFactor 2) &&
      (unpackZoomSpec (packZoomSpec (blackShift 1) (redShift 1) (spreadZ 2)) ==
         Just (blackShift 1, redShift 1, spreadZ 2))) = True
prfSpaceSterlingSuite = Refl
```
