# Rational Geometry, Special Relativity, `GohSpread` & Regge Curvature in `FinSc-SpaceTime`

`FinSc-SpaceTime` builds affine and projective geometry over `FinSc-Box` with zero floating-point approximations, zero transcendental $\sin/\cos/\arccos$ functions, and zero square roots. Instead, `Box BoxInt (Space n)` serves directly as the exact free Laurent polynomial ring $\mathbb{Z}[x_0^{\pm 1}, \dots, x_{n-1}^{\pm 1}]$, so fundamental trigonometric and relativistic laws become finite **compile-time (`QTT 0`) `Refl` normal-form checks** over arbitrary coordinates.

```idris
module Wiki.SpaceGeometrySpec

import FinScBox
import FinScSpaceTime

%default total
```

---

## 1. Affine Metrics, Archimedes' Quadrea & Universal Polynomial Identities

Given three quadrances $(Q_1, Q_2, Q_3)$ between three vertices, **Archimedes' quadrea** is the pure integer polynomial:

$$A(Q_1, Q_2, Q_3) = (Q_1 + Q_2 + Q_3)^2 - 2(Q_1^2 + Q_2^2 + Q_3^2) = 4 Q_1 Q_2 - (Q_1 + Q_2 - Q_3)^2.$$

In Euclidean geometry, $A = 16 \cdot \text{Area}^2$. Its zero locus $A = 0$ is Wildberger's **Triple Quad Formula**, characterizing collinear triples without square roots. Rather than checking a finite list of numerical triples, `FinScSpaceTime.Geometry.Affine` evaluates polynomials on the free generators `polyVar i` of `Box BoxInt (Space n)`—certifying three universal identities at compile time:
- `prfArchimedesSymmetryUniversal`: equality of symmetric and polarized Archimedes forms in $\mathbb{Z}[q_1, q_2, q_3]$,
- `prfTripleQuadUniversal`: $A(d_1^2, d_2^2, (d_1 + d_2)^2) = 0$ universally in $\mathbb{Z}[d_1, d_2]$,
- `prfThreeFoldQuadreaUniversal`: Wildberger's Chromogeometry **Three-Fold Quadrea Theorem** ($A_{\text{Blue}} = -A_{\text{Red}} = -A_{\text{Green}}$) universally in $\mathbb{Z}[x_1, y_1, x_2, y_2]$.

```idris
public export
0 prfUniversalAffineAndBoostTheoremsHold : ()
prfUniversalAffineAndBoostTheoremsHold =
  let 0 _ = FinScSpaceTime.Geometry.Affine.prfArchimedesSymmetryUniversal
      0 _ = FinScSpaceTime.Geometry.Affine.prfTripleQuadUniversal
      0 _ = FinScSpaceTime.Geometry.Affine.prfThreeFoldQuadreaUniversal
      0 _ = FinScSpaceTime.Geometry.Projective.prfRedBoostFromPythTriple
      0 _ = FinScSpaceTime.Geometry.Projective.prfBlueRotorQuadranceAndReflection
  in ()
```

---

## 2. Projective Spread Law & Why It Drives Special Relativity

Under **any** symmetric bilinear nested `Box` metric $g$, the **spread** and **cross** between two displacements $u, v$ are purely rational `Proportion`s computed from their $2\times 2$ Gram determinant:

$$s_g(u, v) = \frac{Q_g(u) Q_g(v) - \langle u, v \rangle_g^2}{Q_g(u) Q_g(v)}, \qquad c_g(u, v) = \frac{\langle u, v \rangle_g^2}{Q_g(u) Q_g(v)}, \qquad s_g + c_g = 1.$$

Because `prfSpreadAndCrossLawUniversal` proves $4 \det(\text{Gram}_i) = A(Q_1, Q_2, Q_3)$ universally over the symbolic Gram matrix $\mathbb{Z}[g_{11}, g_{12}, g_{22}]$, the **Spread Law** ($s_1/Q_1 = s_2/Q_2 = s_3/Q_3$) and **Cross Law** hold identically across **every** dimension and signature—including `(1+2)D` Minkowski spacetime (`redMetric`, `diag(+1, -1, -1)`):

1. **Relativistic $\gamma^2$ & Red Spread:** For a worldline boosted by rational velocity $\beta = a/c$ from a `QuadraticTriple` $(a, b, c)$ with $a^2 + b^2 = c^2$:
   $$c_{\text{Red}} = \frac{1}{1 - \beta^2} = \gamma^2, \qquad s_{\text{Red}} = -\frac{\beta^2}{1 - \beta^2} = -\gamma^2\beta^2.$$
   For the canonical $(3, 4, 5)$ boost ($\beta = 3/5$), `crossBetween redMetric` yields `25 : 16` ($\gamma^2 = (5/4)^2$) and `spreadBetween redMetric` yields `-9 : 16`, with $25/16 + (-9/16) = 1$ and no square roots anywhere.
2. **Minkowski Twin Paradox (`A_Red < 0`):** Consider an outbound-and-return worldline triangle `(0, 0) -> (5, 3) -> (10, 0)` under `redMetric`. Both legs have quadrance $Q_1 = Q_2 = 5^2 - 3^2 = 16$ ($\tau_{\text{out}} + \tau_{\text{back}} = 8$), while the inertial stay-at-home leg has $Q_3 = 10^2 = 100$ ($\tau_{\text{stay}} = 10 > 8$). Because the triangle is non-collinear in Minkowski signature, `triangleQuadrea redMetric` flips sign to `-3600 < 0`—expressing the reversed twin proper-time inequality purely polynomially—while the Red Spread Law still holds on all three vertices.
3. **Einstein Velocity Addition = Red Triple Spread Law:** Collinear velocities satisfy `prfTripleSpreadBlueAndRedUniversal`: composing $\beta_1 = 3/5$ and $\beta_2 = 3/5$ gives $\beta_{12} = (3/5 + 3/5)/(1 + 9/25) = 15/17$, whose Red spread $-225/64$ closes `isTripleSpreadClosed` (`(-9/16, -9/16, -225/64)`) to `0` without $\tanh$ or rapidity logarithms. Meanwhile non-collinear `rotorMatrixOn` / `rotatePlanarVector` boosts exhibit non-commutativity, `classifyPlaneOn` classifies arbitrary 2-key `Ord k` planar operators (e.g., `(RecBox BoxInt)` / `BoxNat`-style keys), `prfGeneralZ2AndCaretLaw` proves general $\mathbb{Z}_2$ bipartite grading via `filterNestedBox` (and its 2-key collapse to `partitionDiagOffNested`), `scaleChildrenRecBox (-1)` swaps exponent signs, and `caretNestedRecBox` separates light-cone null vs. interior sectors. (The concrete `2 x 2` spinor/Dihedron and `D (x) D` quaternion realizations live in Layer 4 `FinScPhysics.GaugeSpin`, explained alongside the general case in `FinSc-Physics-Wiki` [`DihedronGeneralAlgebraSpec.md`](../../../FinSc-Physics-Wiki/Library/Wiki/DihedronGeneralAlgebraSpec.md).)

```idris
public export
0 prfSpecialRelativityViaRationalTrig :
  (let e0   = fromSeqBox {n = 3} [1, 0, 0]
       wB   = fromSeqBox {n = 3} [90, 54, 0]
       sBst = spreadBetween redMetric e0 wB
       cBst = crossBetween  redMetric e0 wB
       wOut = fromSeqBox {n = 2} [5, 3]
       wEnd = fromSeqBox {n = 2} [10, 0]
       q1   = metricQuadrance redMetric wOut
       q2   = metricQuadrance redMetric wEnd
       q3   = metricQuadrance redMetric (subM wEnd wOut)
       aTw  = triangleQuadrea redMetric wOut wEnd
       (s1, s2, s3) = triangleSpreads redMetric wOut wEnd
       qLaw = MkProportion aTw (4 * q1 * q2 * q3)
       sV12 = MkProportion (-225) 64
       hRed = actNestedR (householderMatrixOn wOut redMetric wOut) wEnd
   in (sBst == MkProportion (-9) 16) &&
      (cBst == MkProportion 25 16) &&
      (aTw == (-3600)) &&
      (MkProportion s1.propNum (s1.propDen * q1) == qLaw) &&
      (MkProportion s2.propNum (s2.propDen * q2) == qLaw) &&
      (MkProportion s3.propNum (s3.propDen * q3) == qLaw) &&
      (reflectVector redMetric wOut wEnd == hRed) &&
      isTripleSpreadClosed sBst sBst sV12) = True
prfSpecialRelativityViaRationalTrig = Refl
```

---

## 3. Intrinsic Rational Regge Curvature (General Relativity) & Blind Dynamics

In simplicial General Relativity (Regge calculus), curvature is intrinsic to edge quadrances rather than a global flat coordinate chart:
- `spreadFromQuadrances` extracts triangle spreads directly from local tick/optical quadrances `(Q1, Q2, Q3)` induced by causal `loadBox` interaction load and `StreamSkip` time dilation in `FinScSpaceTime.Dynamics`.
- **Why Triple-Spread closure alone is insufficient for vertex curvature:** Both a curved regular tetrahedron corner (three equilateral triangles of $Q = 1$, $3 \times 60^\circ = 180^\circ$) and a flat Euclidean plane (three isosceles $1\text{-}1\text{-}3$ triangles, $3 \times 120^\circ = 360^\circ$) have apex spread `3 : 4` and satisfy `isTripleSpreadClosed (3:4) (3:4) (3:4) == True`!
- Forming the $3\times 3$ intrinsic scaled vertex Gram matrix `gramFromEdgeQuadrances` and evaluating its exact determinant `det` separates the curvature regimes polynomially (`+4 > 0` for a positively curved tetrahedron tip, `0` for flat Euclidean space, `-32 < 0` for a negatively curved hyperbolic saddle) with zero $\arccos$ or square roots.

At the architectural boundary, `FinScSpaceTime.Dynamics` imports only `Geometry.Affine` (never `Geometry.Projective` or `Geometry.GohSpread`), ensuring blind local evolution depends strictly on translation-covariant site/edge nested `Box` differences while `FinSc-Lens` applies `Geometry.Projective` frames and spread readouts externally.

```idris
public export
0 prfReggeVertexCurvatureRegimes :
  (let sTet  = spreadFromQuadrances 1 1 1
       sFlat = spreadFromQuadrances 1 1 3
       edgeQ = \qSpoke, qBase =>
                 the (Box (Box BoxInt (Fin 4)) (Fin 4)) $
                   fromListMirroredNested id
                     [ (FZ, FS FZ, qSpoke), (FZ, FS (FS FZ), qSpoke), (FZ, FS (FS (FS FZ)), qSpoke)
                     , (FS FZ, FS (FS FZ), qBase), (FS FZ, FS (FS (FS FZ)), qBase), (FS (FS FZ), FS (FS (FS FZ)), qBase)
                     ]
       dTet  = det (gramFromEdgeQuadrances (edgeQ 1 1))
       dFlat = det (gramFromEdgeQuadrances (edgeQ 1 3))
       dSad  = det (gramFromEdgeQuadrances (edgeQ 1 4))
   in (sTet == MkProportion 3 4) &&
      (sFlat == MkProportion 3 4) &&
      isTripleSpreadClosed sTet sTet sTet &&
      (dTet == MkBoxInt 4) &&
      (dFlat == MkBoxInt 0) &&
      (dSad == MkBoxInt (-32))) = True
prfReggeVertexCurvatureRegimes = Refl
```

---

## 4. Chromogeometry, Metric Frames, Wigner–Thomas Precession & $\mathbb{D}\otimes\mathbb{D}$ Quaternions

The compiled suite below verifies all static Layer 2 Chromogeometry, Blue/Red `rotorMatrixOn` & `rotatePlanarVector` composition laws (including `(1+3)D` `Fin 4` Minkowski boosts), 5-way `CausalLorentzType` classification on coordinate-free `(RecBox BoxInt)` keys (`classifyPlaneOn`), general $\mathbb{Z}_2$ bipartite `filterNestedBox` grading + `partitionDiagOffNested` 2-key collapse, and `RecBox` Caret algebra (while `2 x 2` Dihedron spinors & Dirac Clifford realizations are verified in Layer 4 `FinSc-Physics-Wiki`):

```idris
public export
spreadLawHolds : Ord k => Box (Box BoxInt k) k -> (v1, v2 : Box BoxInt k) -> Bool
spreadLawHolds g v1 v2 =
  let gm   = gramMatrix g (fromSeqBox {n = 2} [v1, v2])
      q1   = lookupNestedBox FZ FZ gm
      q2   = lookupNestedBox (FS FZ) (FS FZ) gm
      q3   = metricQuadrance g (subM v2 v1)
      (s1, s2, s3) = triangleSpreads g v1 v2
      quad = MkProportion (triangleQuadrea g v1 v2) (4 * q1 * q2 * q3)
      per  = \s, q => MkProportion s.propNum (s.propDen * q)
  in (per s1 q1 == quad) && (per s2 q2 == quad) && (per s3 q3 == quad)

public export
checkSpaceGeometrySuite : Bool
checkSpaceGeometrySuite =
  let p1 = fromSeqBox {n = 2} [3, 1]; p2 = fromSeqBox {n = 2} [1, 4]
      aB = triangleQuadrea blueMetric   p1 p2
      aR = triangleQuadrea redMetric    p1 p2
      aG = triangleQuadrea greenMetric  p1 p2
      chromoOk = (aB == 484) && (aB == negate aR) && (aB == negate aG) &&
                 spreadLawHolds blueMetric p1 p2 && spreadLawHolds greenMetric p1 p2
      dom3  = tabulateFinBox {n = 3} (\_ => MkBoxInt 1)
      uB1   = fromSeqBox {n = 3} [1, 0, 0]
      uB2   = fromSeqBox {n = 3} [1, (-1), 2]
      uB3   = fromSeqBox {n = 3} [0, 1, 1]
      vBlue = fromSeqBox {n = 3} [3, (-2), 5]
      mB1   = rotorMatrixOn dom3 blueMetric uB1 uB2
      mB2   = rotorMatrixOn dom3 blueMetric uB1 uB3
      mB21  = composeNested mB2 mB1
      nBlue = metricQuadrance blueMetric uB1 * metricQuadrance blueMetric uB2
      blueOk = (actNestedR mB1 vBlue == rotatePlanarVector blueMetric uB1 uB2 vBlue) &&
               (actNestedR mB2 (actNestedR mB1 vBlue) == actNestedR mB21 vBlue) &&
               (composeNested mB2 mB1 /= composeNested mB1 mB2) &&
               (metricQuadrance blueMetric (actNestedR mB1 vBlue) == nBlue * nBlue * metricQuadrance blueMetric vBlue)
      dom4  = tabulateFinBox {n = 4} (\_ => MkBoxInt 1)
      e0_4  = fromSeqBox {n = 4} [1, 0, 0, 0]
      uR_x  = fromSeqBox {n = 4} [3, 1, 0, 0]
      uR_y  = fromSeqBox {n = 4} [3, 0, 1, 0]
      wB    = rotatePlanarVector (redMetric {n = 4}) e0_4 uR_x e0_4
      nB    = metricQuadrance (redMetric {n = 4}) e0_4 * metricQuadrance (redMetric {n = 4}) uR_x
      mRx   = rotorMatrixOn dom4 (redMetric {n = 4}) e0_4 uR_x
      mRy   = rotorMatrixOn dom4 (redMetric {n = 4}) e0_4 uR_y
      redOk = isQuadraticTriple (pythGeneratorTriple 2) &&
              (wB == fromSeqBox {n = 4} [10, 6, 0, 0]) &&
              (actNestedR mRx e0_4 == wB) &&
              (MkProportion (lookupBox (FS FZ) wB) (lookupBox FZ wB) == MkProportion 3 5) &&
              (spreadBetween (redMetric {n = 4}) e0_4 wB == MkProportion (-9) 16) &&
              (metricQuadrance (redMetric {n = 4}) wB == nB * nB) &&
              (composeNested mRy mRx /= composeNested mRx mRy)
      k0    = the (RecBox BoxInt) emptyRecBox
      k1    = wrapRecBox k0
      sK    = setMirroredEdge id k0 k1 (MkBoxInt 1) BoxLeaf
      jK    = setMirroredEdge negWeight k0 k1 (MkBoxInt (-1)) BoxLeaf
      nilK  = subM sK jK
      idK   = diagEmbedNested (setBox k0 (MkBoxInt 1) (singletonBox k1 (MkBoxInt 1)))
      classes = map (classifyPlaneOn (k0, k1))
                  [ scaleM (MkBoxInt 2) idK <+> jK
                  , scaleM (MkBoxInt 2) idK <+> diagEmbedNested (setBox k0 (MkBoxInt (-1)) (singletonBox k1 (MkBoxInt 1)))
                  , scaleM (MkBoxInt 3) idK <+> scaleM (MkBoxInt 2) sK <+> scaleM (MkBoxInt 2) jK
                  , jK
                  , idK <+> sK ]
      classOk = classes == [ EllipticSpatialRotation, HyperbolicLorentzBoost, ParabolicNullRotation
                           , InvolutionHalfTurn, SingularNullRotor ]
      lcNull = selfCaretRecBox (lightConeRecBox 3 3)
      lcInt  = selfCaretRecBox (lightConeRecBox 5 3)
      (nullPart, intPart) = partitionNullInteriorRecBox lcNull
      algOk  = (composeNested nilK nilK == BoxLeaf) &&
               (nullPart /= emptyRecBox) && (intPart /= emptyRecBox) &&
               (fst (partitionNullInteriorRecBox lcInt) == emptyRecBox) &&
               (scaleExponentsRecBox 2 (spreadZ 2) == caretRecBox (spreadZ 2) (wrapRecBox (scalarKeyRecBox 2))) &&
               checkGeneralZ2AndCaretLaw
  in checkBlueRotorAndReflection && checkRedBoost4D && chromoOk && blueOk && redOk && classOk && algOk

public export
0 prfGohSpreadPolyAlgebra :
  (let z2   = FinScSpaceTime.Geometry.GohSpread.spreadZ 2
       z4   = FinScSpaceTime.Geometry.GohSpread.spreadZ 4
       psi4 = FinScBox.PolyNumber.divExactPoly z4 z2
       px   = FinScBox.PolyNumber.polyX
       px2  = FinScBox.RecBox.wrapRecBox (FinScBox.RecBox.scalarKeyRecBox 2)
   in (psi4 == (px - 2) * (px - 2)) &&
      (FinScSpaceTime.Geometry.GohSpread.gohPsiFactor 2 == 4 - px) &&
      (z2 * psi4 == z4) &&
      (FinScBox.PolyNumber.evalPolyAt z2 z2 == z4) &&
      (FinScBox.RecBox.caretRecBox z2 px2 == 4 * px2 - px2 * px2)) = True
prfGohSpreadPolyAlgebra = Refl
```
