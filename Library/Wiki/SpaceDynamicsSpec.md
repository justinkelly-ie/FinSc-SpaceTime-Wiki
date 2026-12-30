# Frame-Blind Local Dynamics & Zero-Tag Hereditary Coding in `FinSc-SpaceTime`

`FinSc-SpaceTime.Dynamics` implements local, frame-blind evolution directly over `Configuration` (`RecBox BoxInt`) inside one `Universe = ClosedBox Configuration` handle. By strict architectural rule, `Dynamics` imports only `FinSc-Box`, `FinScSpaceTime.Time.{Horizon, Stream}`, and `FinScSpaceTime.Geometry.Affine`—never `Geometry.Projective`—so local physics evolves purely via translation-covariant site/edge nested `Box` differences without baking in global angles or external frames.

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

All evolution runs directly on `EvolutionState` inside one linear `QTT 1` `Universe = ClosedBox EvolutionState` `App1` handle whose only inspection path is `observeClosedPure` / `observeClosedLens` returning `PureObservation u out` (`0 same : uOut = uIn`), while `RootCodec` (`packStateToRoot`) embeds any `EvolutionState` tag-free into a single zero-sum `Configuration` root.

---

## 3. Compile-Time `QTT 0` & Runtime Dynamics Verification

```idris
public export
checkSpaceDynamicsSuite : Bool
checkSpaceDynamicsSuite =
  let dp    = seedBoundDipole [0, 0] [0, 1] 1
      (st1, (y1, s1)) = stepDynamics 2 dp
      step0 = fst . stepDynamics 0
      dpQ1  = vacuumSplitState0D 1
      stQ5  = iterateN 5 step0 dpQ1
      qOk   = (totalMassRecBox (packStateToRoot stQ5) == 0) &&
              (boxNonZeroCount (stateEmergentAxes stQ5) == 1) &&
              (stateMatterQuadrance stQ5 == 0)
      s0    = vacuumSplitState0D 100
      s1t   = step0 s0
      s2t   = step0 s1t
      s3t   = step0 s2t
      s4t   = step0 s3t
      s5t   = step0 s4t
      r5    = packStateToRoot s5t
      dimOf = boxNonZeroCount . stateEmergentAxes
      emOk  = (dimOf s0 == 1) && (dimOf s1t == 1) && (dimOf s2t == 2) &&
              (dimOf s3t == 3) && (dimOf s4t == 3) && (dimOf s5t == 3) &&
              (stateMatterQuadrance s3t == 0) &&
              (stateMatterQuadrance s4t > 0) &&
              (stateMatterQuadrance s5t > 0) &&
              (boxNonZeroCount (stateMatterByAxis s5t) == 3) &&
              (totalMassRecBox r5 == 0) &&
              verifyRootBalancedDipoles r5 &&
              isCanonicalEvolutionState s5t &&
              (stateNetSum s5t == 0) &&
              (stateTotalQuadrance s5t <= 40000)
      epVac  = freezeStateEpoch0D BoxLeaf
      ep100  = freezeStateEpoch0D s0
      ep1000 = freezeStateEpoch0D (vacuumSplitState0D 1000)
      rtEp   = packStateToRoot (residueState ep100)
      epOk   = (freezeReason epVac == NaturalCompletion) &&
               (ssStepsUsed epVac == 0) &&
               (freezeReason ep100 == YieldExhausted) &&
               (ssYieldsUsed ep100 == ssYieldsUsed ep1000) &&
               (ssSkipsUsed ep100 > 0) &&
               (dimOf (residueState ep100) == 3) &&
               (stateMatterQuadrance (residueState ep100) > 0) &&
               (boxNonZeroCount (stateMatterByAxis (residueState ep100)) == 3) &&
               (totalMassRecBox rtEp == 0) &&
               verifyRootBalancedDipoles rtEp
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
