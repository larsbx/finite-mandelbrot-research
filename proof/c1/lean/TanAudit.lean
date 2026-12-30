import TanDirect
open C1.FiberBridges C1.FiberBridges.Tan C1.FiberBridges.Side
#print axioms orient_far
#print axioms avoids
#print axioms activeOfLandings
#print axioms closedAdapter
#print axioms scan_none
#print axioms scan_sound
#print axioms locate
#print axioms singleton_iff
#print axioms outsideNested
#print axioms replaceOne
#print axioms inward
#print axioms reverseSep
#print axioms periodicBetween
#print axioms periodicAt
#print axioms transfer
#print axioms replacePair
#print axioms fiberDefinition

private def sides (p : Pair) (center : Bool) : Side :=
  if center then far else if p.1 = 0 then onLine else home

example : scan sides true false [(0,1)] = none := by decide +kernel
example : scan sides true false [(0,1),(1,2)] = some (1,2) := by decide +kernel
example : scan sides false true [(0,1)] = none := by decide +kernel
example : ¬ Opposite home onLine := by simp [Opposite]
example : ¬ Opposite onLine far := by simp [Opposite]

-- Two disjoint endpoint pairs can still name the same landing.
-- Strict order alone cannot put that point in an open side.
example : ¬ Nested (fun _ (_ : Unit) => onLine) (fun _ => True) (fun _ => True) := by
  intro h
  have bad := h (1/4,1/2) (1/8,3/4) trivial trivial (.inl trivial)
    (by decide +kernel) (by decide +kernel) () (by decide)
  exact absurd bad (by decide)

-- The old landing and the two test points. Allowing an on-line new
-- target as a separation would fail this exact three-point control.
private def labels (p : Pair) (x : Fin 3) : Side :=
  if p.1 = 0 then (if x = 0 then onLine else if x = 1 then home else far)
  else (if x = 0 then home else if x = 1 then far else onLine)

example : ¬ Unlinked labels (0,1) (1,2) := by
  intro h
  have bad := transfer (m := 0) (x := 1) (y := 2) h (by decide +kernel)
    (by simp [labels, Opposite]) (by simp [labels, Opposite])
  have off := (avoids bad).2
  exact off (by decide +kernel)
