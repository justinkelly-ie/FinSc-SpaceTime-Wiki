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

One universal parameter-free dynamics law governs all regimes: `gohSubTicks = 4` (`2^2`) sub-ticks at `gohBaseGenerator = 8`, simplex `1 / (2D + 1)` retarded load propagation (`stepRetardedLoadBox`), mutual interior bond pacing (`mutualBondLoad`), uniform `P(b_1)` operator-axis emergence (`nextEmergentAxis`, closing naturally via `isAxisAlgebraClosed`), and automatic exothermic `tdiv2Box` Shape 5 condensation (`condenseClosedBondShape5`) once the axis algebra closes.

---

## 2. Zero-Tag Five-Shape Hereditary Root Codec

In `HereditaryUniverse`, an entire `EvolutionState (RecBox BoxInt)` is folded directly into a single zero-sum `Configuration` root (`(RecBox BoxInt)`, `totalMassRecBox root == 0`) with **zero synthetic integer tags**. Five mutually disjoint structural shapes coexist in one balanced hereditary multiset:
1. **Active Vertex**: self-describing antisymmetric operator-axes (`isSiteKey`)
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
      dpQ1 = vacuumSplitRoot0D 1
      rQ5  = stepHereditaryStepsRoot 0 5 dpQ1
      qOk  = (totalMassRecBox rQ5 == 0) &&
             (boxNonZeroCount (rootEmergentAxes rQ5) == 1) &&
             (relicSelfQuadrance rQ5 == 0)
      r0    = vacuumSplitRoot0D 100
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
              (stateQuadrance (rootEvolutionState r5) + relicSelfQuadrance r5 <= 40000)
      epVac  = freezeHereditaryEpoch0D emptyRecBox
      ep100  = freezeHereditaryEpoch0D r0
      ep1000 = freezeHereditaryEpoch0D (vacuumSplitRoot0D 1000)
      epOk   = (epVac.freezeReason == NaturalCompletion) &&
               (ssStepsUsed epVac == 0) &&
               (ep100.freezeReason == YieldExhausted) &&
               (ssYieldsUsed ep100 == ssYieldsUsed ep1000) &&
               (ssSkipsUsed ep100 > 0) &&
               (dimOf ep100.relicState == 3) &&
               (relicSelfQuadrance ep100.relicState > 0) &&
               (boxNonZeroCount (relicL1ByAxis ep100.relicState) == 3) &&
               (totalMassRecBox ep100.relicState == 0) &&
               verifyRootBalancedDipoles ep100.relicState
  in isCanonicalEvolutionState dp &&
     isCanonicalEvolutionState st1 &&
     (y1 > 0) && (s1 == 0) &&
     (stateQuadrance st1 <= stateQuadrance dp) &&
     (statePolarityNet st1 + stateFluxNet st1 == 0) &&
     stateFluxAntisym st1 &&
     stateLoadSym st1 &&
     qOk &&
     emOk &&
     epOk &&
     checkEmergentOperatorAxes &&
     checkGohSubTickSpreadZ4 &&
     checkTagFreePackUnpackRoundTrip

public export
0 prfSpaceDynamicsIdentities : ()
prfSpaceDynamicsIdentities =
  let 0 _ = FinScSpaceTime.Dynamics.Evolution.prfBoundDipoleZeroNet
      0 _ = FinScSpaceTime.Dynamics.Evolution.prfQuadranceBoxTotalMass
      0 _ = FinScSpaceTime.Dynamics.Evolution.prfBondFluxCausesDipoleSplit
      0 _ = FinScSpaceTime.Dynamics.Evolution.prfGohSubTickTriple
      0 _ = FinScSpaceTime.Geometry.Affine.prfOperatorAxisRoundTrip
      0 _ = FinScSpaceTime.Dynamics.HereditaryUniverse.prfFiveShapesDisjoint
      0 _ = FinScSpaceTime.Dynamics.HereditaryUniverse.prfTagFreeActiveVertexZeroSum
  in ()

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
