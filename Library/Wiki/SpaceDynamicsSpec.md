# Frame-Blind Local Dynamics & Zero-Tag Hereditary Coding in `FinSc-Space`

`FinScSpace.Dynamics` implements local, frame-blind evolution across arbitrary discrete coordinate bases `AxisBasis k` (`Space n` in `ClosedBox (AxisBasis k) (EvolutionState k)` and emergent-dimension `(RecBox BoxInt)` in `HereditaryUniverse`). By strict architectural rule, `Dynamics` imports only `FinSc-Box` and `FinScSpace.Geometry.Affine`—never `FinScSpace.Geometry.Projective`—so local physics evolves purely via translation-covariant site/edge nested `Box` differences without baking in global angles or external frames.

```idris
module Wiki.SpaceDynamicsSpec

import FinScBox
import FinScSpace
import FinScSpace.Dynamics.Evolution
import FinScSpace.Dynamics.HereditaryUniverse

%default total
```

---

## 1. Blind Local Exchange, Causal `1`-Hop Load & Bresenham Pacing

Each closed state `EvolutionState k = Box (Box (Box BoxInt k) k) StateChannel` unifies three canonical nested `Box (Box BoxInt k) k` channels under one parent-child container:
1. **`polarityBox` (`PolChan`)**: signed site polarities `p(a)` on the diagonal and antisymmetric directed fluxes `u_{ab} = -u_{ba}` off the diagonal.
2. **`loadBox` (`LoadChan`)**: symmetric causal `1`-hop retarded interaction load sourced directly from `quadranceOf (polarityBox st)` (`2 * p(a)^2` on sites and `u_{ab}^2` on links), shifted across nearest neighbors (`c = 1`) via `shiftConvolveNested`.
3. **`throttleBox` (`ThrottleChan`)**: symmetric integer Bresenham pacing accumulators (`paceStreamStep`), emitting `StreamSkip` pauses at **`0 GohBound`** cost on heavily loaded links while conserving linear polarity `p_A + p_B` and monotonically bounding local quadrance.

Both linear evolution (`ModeLinear`) and factored throttled evolution (`ModeFactor outerPasses innerTicks`) share one `DynamicsParams` record parameterized strictly by `StepMode` and `BoxInt`.

---

## 2. Zero-Tag Five-Shape Hereditary Root Codec

In `HereditaryUniverse`, an entire `EvolutionState (RecBox BoxInt)` is folded directly into a single zero-sum `Configuration` root (`(RecBox BoxInt)`, `totalMassRecBox root == 0`) with **zero synthetic integer tags**. Five mutually disjoint structural shapes coexist in one balanced hereditary multiset:
1. **Active Vertex**: positive scalar axis atoms `{ [] : i }` (`isSiteKey`)
2. **Active Directed Edge**: `{ wrapRecBox posA : +1, wrapRecBox posB : -1 }` (`mkEdgeKey`)
3. **Causal Load Dipole**: `wrapRecBox (wrapRecBox loadM)` (`mkSignedWrapKey 1`) paired with `mkSignedWrapKey 1 (-loadM)`
4. **Throttle Balance Dipole**: `wrapRecBox { thrM : -1 }` (`mkSignedWrapKey (-1)`) paired with `mkSignedWrapKey (-1) (-thrM)`
5. **Localized Sub-Config**: `{ wrapRecBox pos : +1, { payload : -2 } : +2 }` (`mkLocalizedKey`)

Both Model A (`ClosedBox (AxisBasis k) (EvolutionState k)`) and Model B (`ClosedBox () Configuration`) share one linear `QTT 1` `ClosedBox` `App1` handle whose only inspection path is `observeClosedPure` / `observeClosedLens` returning `PureObservation u out` (`0 same : uOut = uIn`).

---

## 3. Compile-Time `QTT 0` & Runtime Dynamics Verification

```idris
public export
checkSpaceDynamicsSuite : Bool
checkSpaceDynamicsSuite =
  let pLin = canonDynamicsParams ModeLinear
      pSpr = canonDynamicsParams (ModeFactor 1 4)
      dp   = seedBoundDipole (spaceBasis {n = 2}) [0, 0] [0, 1] 10
      (st1, (y1, s1)) = stepDynamicsWith (spaceBasis {n = 2}) pLin dp
  in (pLin /= pSpr) &&
     isCanonicalEvolutionState dp &&
     isCanonicalEvolutionState st1 &&
     (y1 > 0) && (s1 == 0) &&
     (stateQuadrance st1 <= stateQuadrance dp) &&
     (statePolarityNet st1 + stateFluxNet st1 == 0) &&
     stateFluxAntisym st1 &&
     stateLoadSym st1 &&
     checkTagFreePackUnpackRoundTrip

public export
0 prfSpaceDynamicsIdentities :
  ( FinScSpace.Dynamics.Evolution.prfBoundDipoleZeroNet = Refl
  , FinScSpace.Dynamics.Evolution.prfQuadranceBoxTotalMass = Refl
  , FinScSpace.Dynamics.Evolution.prfBondFluxCausesDipoleSplit = Refl
  , FinScSpace.Dynamics.HereditaryUniverse.prfFiveShapesDisjoint = Refl
  , FinScSpace.Dynamics.HereditaryUniverse.prfTagFreeActiveVertexZeroSum = Refl
  )
prfSpaceDynamicsIdentities = (Refl, Refl, Refl, Refl, Refl)
```
