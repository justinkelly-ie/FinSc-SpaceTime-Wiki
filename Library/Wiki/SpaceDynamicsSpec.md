# Frame-Blind Local Dynamics & Zero-Tag Hereditary Coding in `FinSc-SpaceTime`

`FinSc-SpaceTime.Dynamics` implements local, frame-blind evolution directly over `Configuration` (`RecBox BoxInt`) inside one `Universe = ClosedBox Configuration` handle. By strict architectural rule, `Dynamics` imports only `FinSc-Box`, `FinScSpaceTime.Time.{Horizon, Stream}`, `FinScSpaceTime.Geometry.Affine`, and `FinScSpaceTime.Geometry.GohSpread`—never `Geometry.Projective`—so local physics evolves purely via translation-covariant site/edge nested `Box` differences without baking in global angles or external frames.

```idris
module Wiki.SpaceDynamicsSpec

import FinScBox
import FinScSpaceTime
import FinScSpaceTime.Dynamics.Evolution
import FinScSpaceTime.Dynamics.Universe

%default total
```

---

## 1. Blind Local Exchange, Causal `1`-Hop Load & Bresenham Pacing

Each closed state `EvolutionState = Box (Box (Box BoxInt Configuration) Configuration) (Fin 3)` unifies three canonical nested `Box (Box BoxInt Configuration) Configuration` channels under one parent-child container:
1. **`polarityBox` (`0`)**: signed site polarities `p(a)` on the diagonal and antisymmetric directed fluxes `u_{ab} = -u_{ba}` off the diagonal.
2. **`loadBox` (`1`)**: symmetric causal `1`-hop retarded interaction load sourced directly from `quadranceOf (polarityBox st)` (`2 * p(a)^2` on sites and `u_{ab}^2` on links), shifted across nearest neighbors (`c = 1`) via `shiftConvolveNested`.
3. **`throttleBox` (`2`)**: symmetric integer pacing accumulators (`paceStreamStep`; historically Bresenham pacing), emitting `StreamSkip` pauses at **`0 GohBound`** cost on heavily loaded links while conserving linear polarity `p_A + p_B` and monotonically bounding local quadrance.

One universal parameter-free dynamics law governs all regimes: `gohSubTicks = 4` (`2^2`) sub-ticks at `gohBaseGenerator = 8`, simplex `1 / (2D + 1)` retarded load propagation (`stepRetardedLoadBox`), mutual interior bond pacing (`mutualBondLoad`), uniform `P(b_1)` operator-axis emergence (`nextEmergentAxis`, closing naturally via `isAxisAlgebraClosed`), and automatic exothermic `tdiv2Box` bound-matter condensation (`condenseBoundMatter`) once the axis algebra closes.

---

## 2. Five Physical Components Inside One Zero-Tag `Configuration`

In `Universe`, an entire `EvolutionState` is folded directly into a single zero-sum `Configuration` root (`RecBox BoxInt`, `totalMassRecBox root == 0`) with **zero synthetic integer tags**. Five mutually disjoint physical components coexist in one balanced multiset:
1. **Site Polarity**: self-describing antisymmetric operator-axes (`isSiteKey`)
2. **Directed Radiation / Gauge Flux**: `{ wrapRecBox posA : +1, wrapRecBox posB : -1 }` (`mkEdgeKey`)
3. **Retarded Causal Load**: `wrapRecBox (wrapRecBox loadM)` (`mkSignedWrapKey 1`) paired with `mkSignedWrapKey 1 (-loadM)`
4. **Proper-Time Pacing Balance**: `wrapRecBox { thrM : -1 }` (`mkSignedWrapKey (-1)`) paired with `mkSignedWrapKey (-1) (-thrM)`
5. **Bound-Matter Residue**: `{ wrapRecBox pos : +1, { internal : -2 } : +2 }` (`mkMatterKey`)

All evolution runs inside one linear `QTT 1` `Universe = ClosedBox Configuration` `App1` handle whose only inspection path is `observeClosedPure` / `observeClosedLens` returning `PureObservation u out` (`0 same : uOut = uIn`).

---

## 3. Compile-Time `QTT 0` & Runtime Dynamics Verification

```idris
public export
checkSpaceDynamicsSuite : Bool
checkSpaceDynamicsSuite =
  let dp   = seedBoundDipole [0, 0] [0, 1] 1
      (st1, (y1, s1)) = stepDynamics 2 dp
      dpQ1 = vacuumSplitRoot0D 1
      rQ5  = stepUniverseStepsRoot 0 5 dpQ1
      qOk  = (totalMassRecBox rQ5 == 0) &&
             (boxNonZeroCount (rootEmergentAxes rQ5) == 1) &&
             (matterResidueQuadrance rQ5 == 0)
      r0    = vacuumSplitRoot0D 100
      r1    = stepUniverseStepsRoot 0 1 r0
      r2    = stepUniverseStepsRoot 0 1 r1
      r3    = stepUniverseStepsRoot 0 1 r2
      r4    = stepUniverseStepsRoot 0 1 r3
      r5    = stepUniverseStepsRoot 0 1 r4
      dimOf = boxNonZeroCount . rootEmergentAxes
      emOk  = (dimOf r0 == 1) && (dimOf r1 == 1) && (dimOf r2 == 2) &&
              (dimOf r3 == 3) && (dimOf r4 == 3) && (dimOf r5 == 3) &&
              (matterResidueQuadrance r3 == 0) &&
              (matterResidueQuadrance r4 > 0) &&
              (matterResidueQuadrance r5 > 0) &&
              (boxNonZeroCount (matterResidueByAxis r5) == 3) &&
              (totalMassRecBox r5 == 0) &&
              verifyRootBalancedDipoles r5 &&
              isCanonicalEvolutionState (rootEvolutionState r5) &&
              (stateNetSum (rootEvolutionState r5) == 0) &&
              (universeTotalQuadrance r5 <= 40000)
      epVac  = freezeUniverseEpoch0D emptyRecBox
      ep100  = freezeUniverseEpoch0D r0
      ep1000 = freezeUniverseEpoch0D (vacuumSplitRoot0D 1000)
      epOk   = (epVac.freezeReason == NaturalCompletion) &&
               (ssStepsUsed epVac == 0) &&
               (ep100.freezeReason == YieldExhausted) &&
               (ssYieldsUsed ep100 == ssYieldsUsed ep1000) &&
               (ssSkipsUsed ep100 > 0) &&
               (dimOf ep100.residueState == 3) &&
               (matterResidueQuadrance ep100.residueState > 0) &&
               (boxNonZeroCount (matterResidueByAxis ep100.residueState) == 3) &&
               (totalMassRecBox ep100.residueState == 0) &&
               verifyRootBalancedDipoles ep100.residueState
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
