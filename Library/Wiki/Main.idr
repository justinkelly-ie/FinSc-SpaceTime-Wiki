module Wiki.Main

import System
import Wiki.SpaceSterlingSpec
import Wiki.SpaceGeometrySpec
import Wiki.SpaceDynamicsSpec

%default total

main : IO ()
main = do
  putStrLn "========================================================"
  putStrLn "  FINSC-SPACETIME GEOMETRY & STERLING WIKI SUITE        "
  putStrLn "========================================================"
  putStrLn "  [SpaceSterlingSpec]  All FinSc-SpaceTime Sterling definitions verified at QTT 0."
  putStrLn "  [SpaceGeometrySpec]  Triple Quad, Spread Law, SpreadPoly, SR & Regge QTT 0 proofs verified."
  let gOk = checkSpaceGeometrySuite
  let dOk = checkSpaceDynamicsSuite
  if gOk && dOk
    then do
      putStrLn "  [SpaceGeometrySpec]  Chromogeometry, Blue/Red Frames, Z2 Grading & Caret Laws verified."
      putStrLn "  [SpaceDynamicsSpec]  Blind local exchange & zero-tag 5-shape codec verified."
      putStrLn "✨ ALL FINSC-SPACETIME SPECIFICATIONS & STERLING AUDITS PASSED ✨"
    else do
      putStrLn ("❌ FINSC-SPACETIME SUITE FAILED (geom=" ++ show gOk ++ ", dyn=" ++ show dOk ++ ")")
      exitFailure
