import FiberBridges

open C1.FiberBridges

#print axioms stepA
#print axioms rate
#print axioms stepB
#print axioms wrapGap
#print axioms stepC
#print axioms nearest
#print axioms stepD
#print axioms outside
#print axioms direct
#print axioms promote

#print axioms fresh
#print axioms nestedD
#print axioms C1.FiberBridges.singleton

-- The line itself stays in a closed piece. A different cut may exclude it.
example : ClosedPiece (fun (_ _ : Unit) => Side.onLine) [()] () := by
  simp [ClosedPiece]

example : ¬ ClosedPiece (fun (i : Bool) (_ : Unit) => if i then Side.far else Side.onLine)
    [false, true] () := by
  simp [ClosedPiece]

-- A strict periodic collar with an extra rational access (order only).
example : (1/7 : Rat) < 82/511 ∧ (82/511 : Rat) < 9/56 ∧ (9/56 : Rat) < 11/56 ∧
    (11/56 : Rat) < 1/5 ∧ (1/5 : Rat) < 4/15 ∧ (4/15 : Rat) < 15/56 ∧
    (15/56 : Rat) < 137/511 ∧ (137/511 : Rat) < 2/7 := by decide +kernel
