# Frame-Blind Local Dynamics & Zero-Tag Hereditary Coding in `FinSc-SpaceTime`

`FinSc-SpaceTime.Dynamics` implements local, frame-blind evolution across arbitrary discrete coordinate bases `AxisBasis k` (`Space n` in `ClosedBox (AxisBasis k) (EvolutionState k)` and emergent-dimension `(RecBox BoxInt)` in `HereditaryUniverse`). By strict architectural rule, `Dynamics` imports only `FinSc-Box`, `FinScSpaceTime.Time.{Horizon, Stream}`, and `FinScSpaceTime.Geometry.Affine`—never `Geometry.Projective` or `Geometry.GohSpread`—so local physics evolves purely via translation-covariant site/edge nested `Box` differences without baking in global angles or external frames.

```idris
module Wiki.SpaceDynamicsSpec

import FinScBox
import FinScSpaceTime
import FinScSpaceTime.Dynamics.Evolution
import FinScSpaceTime.Dynamics.HereditaryUniverse

%default total
```

---

## 1. Blind Local Exchange, Causal `1`-Hop Load & Bresenham Pacing

Each closed state `EvolutionState k = Box (Box (Box BoxInt k) k) StateChannel` unifies three canonical nested `Box (Box BoxInt k) k` channels under one parent-child container:
1. **`polarityBox` (`PolChan`)**: signed site polarities `p(a)` on the diagonal and antisymmetric directed fluxes `u_{ab} = -u_{ba}` off the diagonal.
2. **`loadBox` (`LoadChan`)**: symmetric causal `1`-hop retarded interaction load sourced directly from `quadranceOf (polarityBox st)` (`2 * p(a)^2` on sites and `u_{ab}^2` on links), shifted across nearest neighbors (`c = 1`) via `shiftConvolveNested`.
3. **`throttleBox` (`ThrottleChan`)**: symmetric integer Bresenham pacing accumulators (`paceStreamStep`), emitting `StreamSkip` pauses at **`0 GohBound`** cost on heavily loaded links while conserving linear polarity `p_A + p_B` and monotonically bounding local quadrance.

Both linear evolution (`ModeLinear`), factored throttled evolution (`ModeFactor outerPasses innerTicks`), and uncapped orthogonal axis nucleation (`ModeNucleate outerPasses innerTicks`, redirecting full-bottleneck `yCnt == 0 && sCnt > 0` links via `[] = +M - M` onto `firstMissingAxis`) share one `DynamicsParams` record parameterized strictly by `StepMode` and `BoxInt`.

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
      pNuc = canonDynamicsParams (ModeNucleate 1 4)
      ax1  = recBoxBasis 1
      dpSub = seedBoundDipole ax1 [0] [1] 4096
      stSub = stepDynamicsStepsWith ax1 2 pNuc dpSub
      dpSat = seedBoundDipole ax1 [0] [1] 11000
      stSat1 = fst (stepDynamicsWith ax1 pNuc dpSat)
      stSat2 = fst (stepDynamicsWith ax1 pNuc stSat1)
      subOk = (boxNonZeroCount (activeAxisAtomsOf ax1 (polarityBox stSub)) == 1) &&
              (stateNetSum stSub == 0) &&
              (stateQuadrance stSub <= stateQuadrance dpSub)
      satOk = isCanonicalEvolutionState stSat1 &&
              isCanonicalEvolutionState stSat2 &&
              (boxNonZeroCount (activeAxisAtomsOf (recBoxBasis 0) (polarityBox stSat1)) == 2) &&
              (boxNonZeroCount (activeAxisAtomsOf (recBoxBasis 0) (polarityBox stSat2)) >= 2) &&
              (stateNetSum stSat2 == 0) &&
              (stateQuadrance stSat2 <= stateQuadrance stSat1) &&
              verifyRootBalancedDipoles (packEvolutionStateToRoot emptyRecBox stSat2)
      rel0  = packEvolutionStateToRoot emptyRecBox dpSat
      rel1  = stepHereditaryRelicRoot 1 4 pNuc rel0
      rel2  = stepHereditaryRelicRoot 1 4 pNuc rel1
      relOk = (totalMassRecBox rel2 == 0) &&
              verifyRootBalancedDipoles rel2 &&
              isCanonicalEvolutionState (rootEvolutionState rel2) &&
              (relicSelfQuadrance rel2 > 0) &&
              (totalMassBox (relicL1ByAxis rel2) > 0) &&
              (stateQuadrance (rootEvolutionState rel2) + relicSelfQuadrance rel2 <= stateQuadrance dpSat)
  in (pLin /= pSpr) &&
     isCanonicalEvolutionState dp &&
     isCanonicalEvolutionState st1 &&
     (y1 > 0) && (s1 == 0) &&
     (stateQuadrance st1 <= stateQuadrance dp) &&
     (statePolarityNet st1 + stateFluxNet st1 == 0) &&
     stateFluxAntisym st1 &&
     stateLoadSym st1 &&
     subOk &&
     satOk &&
     relOk &&
     checkTagFreePackUnpackRoundTrip

public export
0 prfSpaceDynamicsIdentities :
  ( FinScSpaceTime.Dynamics.Evolution.prfBoundDipoleZeroNet = Refl
  , FinScSpaceTime.Dynamics.Evolution.prfQuadranceBoxTotalMass = Refl
  , FinScSpaceTime.Dynamics.Evolution.prfBondFluxCausesDipoleSplit = Refl
  , FinScSpaceTime.Dynamics.HereditaryUniverse.prfFiveShapesDisjoint = Refl
  , FinScSpaceTime.Dynamics.HereditaryUniverse.prfTagFreeActiveVertexZeroSum = Refl
  )
prfSpaceDynamicsIdentities = (Refl, Refl, Refl, Refl, Refl)

public export
runPaceCycle : Nat -> BoxInt -> BoxInt -> BoxInt -> (Nat, Nat, BoxInt)
runPaceCycle = paceStreamSteps

public export
0 prfPaceStreamLaws :
  (paceStreamStep 7 0 (MkBoxInt 0) == (StreamYield (), MkBoxInt 0) &&
   paceStreamStep 0 99 (MkBoxInt 5) == (StreamYield (), MkBoxInt 0) &&
   fst (paceStreamStep 2 3 (MkBoxInt 0)) == StreamSkip &&
   runPaceCycle 5 2 3 (MkBoxInt 0) == (2, 3, MkBoxInt 0) &&
   runPaceCycle 5 3 2 (MkBoxInt 0) == (3, 2, MkBoxInt 0) &&
   runPaceCycle 8 7 1 (MkBoxInt 0) == (7, 1, MkBoxInt 0) &&
   paceStreamStep 4 0 (MkBoxInt (-9)) == (StreamYield (), MkBoxInt 0)) = True
prfPaceStreamLaws = Refl
```
