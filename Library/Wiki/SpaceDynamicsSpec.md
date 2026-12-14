# Frame-Blind Local Dynamics & Zero-Tag Hereditary Coding in `FinSc-SpaceTime`

`FinSc-SpaceTime.Dynamics` implements local, frame-blind evolution across arbitrary discrete coordinate bases `AxisBasis k` (`Space n` in `ClosedBox (AxisBasis k) (EvolutionState k)` and emergent-dimension `(RecBox BoxInt)` in `HereditaryUniverse`). By strict architectural rule, `Dynamics` imports only `FinSc-Box`, `FinScSpaceTime.Time.{Horizon, Stream}`, `FinScSpaceTime.Geometry.Affine`, and `FinScSpaceTime.Geometry.GohSpread`—never `Geometry.Projective`—so local physics evolves purely via translation-covariant site/edge nested `Box` differences without baking in global angles or external frames.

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

One universal parameter-free dynamics law governs all regimes: `gohSubTicks = 4` (`2^2`) sub-ticks at `gohBaseGenerator = 8`, simplex `1 / (2D + 1)` retarded load propagation (`stepRetardedLoadBox`), mutual interior bond pacing (`mutualBondLoad`), two-key `([], [[]])` commutator axis emergence (`nextCommutatorAxis`, closing naturally at `3+1D`), and automatic exothermic `tdiv2Box` Shape 5 condensation (`condenseClosedBondShape5`) once `3+1D` closes.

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
  let dp   = seedBoundDipole (spaceBasis {n = 2}) [0, 0] [0, 1] 1
      (st1, (y1, s1)) = stepDynamics (spaceBasis {n = 2}) dp
      ax0  = recBoxBasis 0
      dpQ1 = packEvolutionStateToRoot emptyRecBox (seedBoundDipole ax0 [0] [1] 1)
      rQ5  = stepHereditaryStepsRoot 0 5 dpQ1
      qOk  = (totalMassRecBox rQ5 == 0) &&
             (boxNonZeroCount (rootEmergentAxes rQ5) == 1) &&
             (relicSelfQuadrance rQ5 == 0)
      dp100 = seedBoundDipole ax0 [0] [1] 100
      r0    = packEvolutionStateToRoot emptyRecBox dp100
      r1    = stepHereditaryStepsRoot 0 1 r0
      r2    = stepHereditaryStepsRoot 0 1 r1
      r3    = stepHereditaryStepsRoot 0 1 r2
      r4    = stepHereditaryStepsRoot 0 1 r3
      r5    = stepHereditaryStepsRoot 0 1 r4
      dimOf = boxNonZeroCount . rootEmergentAxes
      emOk  = (dimOf r0 == 1) && (dimOf r1 == 1) && (dimOf r2 == 2) &&
              (dimOf r3 == 3) && (dimOf r4 == 3) && (dimOf r5 == 3) &&
              (relicSelfQuadrance r3 == 0) &&
              (relicSelfQuadrance r4 > 0) &&
              (relicSelfQuadrance r5 > 0) &&
              (boxNonZeroCount (relicL1ByAxis r5) == 3) &&
              (totalMassRecBox r5 == 0) &&
              verifyRootBalancedDipoles r5 &&
              isCanonicalEvolutionState (rootEvolutionState r5) &&
              (stateNetSum (rootEvolutionState r5) == 0) &&
              (stateQuadrance (rootEvolutionState r5) + relicSelfQuadrance r5 <= stateQuadrance dp100)
  in isCanonicalEvolutionState dp &&
     isCanonicalEvolutionState st1 &&
     (y1 > 0) && (s1 == 0) &&
     (stateQuadrance st1 <= stateQuadrance dp) &&
     (statePolarityNet st1 + stateFluxNet st1 == 0) &&
     stateFluxAntisym st1 &&
     stateLoadSym st1 &&
     qOk &&
     emOk &&
     checkGohSubTickSpreadZ4 &&
     checkTagFreePackUnpackRoundTrip

public export
0 prfSpaceDynamicsIdentities :
  ( FinScSpaceTime.Dynamics.Evolution.prfBoundDipoleZeroNet = Refl
  , FinScSpaceTime.Dynamics.Evolution.prfQuadranceBoxTotalMass = Refl
  , FinScSpaceTime.Dynamics.Evolution.prfBondFluxCausesDipoleSplit = Refl
  , FinScSpaceTime.Dynamics.Evolution.prfGohSubTickTriple = Refl
  , FinScSpaceTime.Geometry.Affine.prfCommutatorClosesAtThree = Refl
  , FinScSpaceTime.Dynamics.HereditaryUniverse.prfFiveShapesDisjoint = Refl
  , FinScSpaceTime.Dynamics.HereditaryUniverse.prfTagFreeActiveVertexZeroSum = Refl
  )
prfSpaceDynamicsIdentities = (Refl, Refl, Refl, Refl, Refl, Refl, Refl)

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
