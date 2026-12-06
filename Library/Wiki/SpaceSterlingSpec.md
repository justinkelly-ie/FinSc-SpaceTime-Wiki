# Sterling Definitions in `FinSc-Space`

`FinSc-Space` is the **Layer 2** observer-free geometry and blind evolution library built directly over `FinSc-Box`. Its modules divide cleanly into three roles:
- `FinScSpace.Geometry.Affine` — emergent spatial atoms (`axisAtom`), coordinate bases (`AxisBasis`), dimension-polymorphic nested `Box` metric pairings (`blueMetric`, `redMetric`, `greenMetric`), Archimedes' quadrea (`archimedesQuadrea`), intrinsic $3\times 3$ vertex Gram determinants (`FinScBox.Box.det`), and universal polynomial-ring `QTT 0` theorems over `Box BoxInt (Space n)`.
- `FinScSpace.Geometry.Projective` — division-free projective `Proportion`s, metric-polymorphic spreads and crosses (`spreadBetween`, `crossBetween`, `spreadFromQuadrances`), universal `QTT 0` proofs of the Spread Law, Cross Law, and Blue+Red Triple Spread Laws, unified metric-parameterized `frameActionBox` frames unifying $SO(3;\mathbb{Q})$ and $SO(1,2;\mathbb{Q})$, `CausalLorentzType` / `classifyPlaneOn`, general $\mathbb{Z}_2$ bipartite `filterNestedBox` + `partitionDiagOffNested` collapse, and `RecBox` Caret laws.
- `FinScSpace.Dynamics.{Evolution, ClosedUniverse, HereditaryUniverse}` — frame-blind local quadratic exchange (`EvolutionState k`, `ClosedBox ctx s`). Crucially, `Dynamics` may import `Geometry.Affine` (so space remains translation-covariant without baking in global angles or preferred frames) and **never** imports `Geometry.Projective`.

```idris
module Wiki.SpaceSterlingSpec

import FinScBox
import FinScSpace

%default total
```

## Sterling Definition Audit Table (`FinSc-Space`)

Following *Rebuilding Pure Mathematics*, each named `data` or `record` type in `FinSc-Space` is classified below against its explicit **Recognition** and **Equality** procedures:

| Type | Module & Definition | Sterling? | Recognition, Equality & Rationale |
| :--- | :--- | :--- | :--- |
| `Proportion` | `Geometry.Projective` — `record Proportion (propNum, propDen : BoxInt)` | **Yes** | **Recognition:** `isValidProportion` excludes `[0 : 0]` (`isAffineRatio` additionally excludes `den == 0`). **Equality:** cross-multiplication `p1.propNum * p2.propDen == p2.propNum * p1.propDen` restricted to valid proportions, preserving transitivity. |
| `CausalLorentzType` | `Geometry.Projective` — 5-way causal regime enum (`classifyPlaneOn`) | **Yes** | Finite 5-constructor inductive type classifying any 2-key planar operator via `tr^2` vs. `4 * det`; structural `Eq CausalLorentzType`. |
| `StepMode` | `Dynamics.Evolution` — `ModeLinear \| ModeFactor Nat Nat` | **Yes** | Finite tagged sum over `Nat`; structural `Eq StepMode`. |
| `DynamicsParams` | `Dynamics.Evolution` — 7-field step-parameter bundle | **Yes** | **Recognition:** `isValidDynamicsParams` (`dpGenM0 >= 2`, positive divisors, `0 <= dpDecayNum <= dpDecayDen`, positive `ModeFactor` counts). **Equality:** `Eq DynamicsParams`. |
| `StateChannel` | `Dynamics.Evolution` — `PolChan \| LoadChan \| ThrottleChan` | **Yes** | Finite 3-constructor enum indexing the nested `EvolutionState` outer `Box`; structural `Eq` and `Ord`. |
| `EvolutionState k` | `Dynamics.Evolution` — `Box (Box (Box BoxInt k) k) StateChannel` | **Yes** | **Recognition:** `isCanonicalEvolutionState` checks `isCanonicalNestedBox` and exact symmetry/antisymmetry on all 3 channels. **Equality:** derived from `Box` (`Ord k => Eq (EvolutionState k)`). |
| `AxisBasis k` | `Geometry.Affine` — basis adapter record | **No (Adapter Record)** | Bundles coordinate conversion procedures (`axisStep`, `isOddAxis`, `toSiteRecBox`, `fromSiteRecBox`); equality is over its finite basis key trees (`baseAxes`, `unitAxes`), not the functions. |
| `ClosedBox ctx s` | `Dynamics.ClosedUniverse` — linear `App1` universe handle | **No (Linear Handle)** | Opaque QTT `1` runtime handle enforcing closed causal evolution (`ClosedBox (AxisBasis k) (EvolutionState k)` and `ClosedBox () Configuration`); `closeClosed0D` extracts the Sterling inner state. |

## Compile-Time `QTT 0` Sterling Verification

```idris
public export
0 prfSpaceSterlingSuite :
  (let pZero = MkProportion 0 0
       pHalf = MkProportion 1 2
       pTwo4 = MkProportion 2 4
       st    = seedBoundDipole (spaceBasis {n = 2}) [0, 0] [0, 1] 10
       stM   = mkEvolutionState (polarityBox st) BoxLeaf BoxLeaf
   in not (isValidProportion pZero) &&
      isValidProportion pHalf &&
      isAffineRatio pHalf &&
      (pHalf == pTwo4) &&
      not (pZero == pHalf) &&
      isCanonicalEvolutionState st &&
      (st == stM) &&
      (PolChan == PolChan) &&
      (ModeLinear == ModeLinear) &&
      isValidDynamicsParams (canonDynamicsParams ModeLinear) &&
      not (isValidDynamicsParams (MkDynamicsParams (ModeFactor 0 1) 7 0 16 7 32 1)) &&
      isJust (toSubsetBy isValidProportion pHalf) &&
      isNothing (toSubsetBy isValidProportion pZero) &&
      (canonDynamicsParams ModeLinear == canonDynamicsParams ModeLinear) &&
      (HyperbolicLorentzBoost == HyperbolicLorentzBoost)) = True
prfSpaceSterlingSuite = Refl
```
