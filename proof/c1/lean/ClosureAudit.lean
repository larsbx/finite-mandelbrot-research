import ClosureNest

open C1.CommonClosure

#print axioms square_mono
#print axioms square_upper
#print axioms square_lower
#print axioms quadratic_sound
#print axioms product_bound
#print axioms quartic_sound
#print axioms cross_strict
#print axioms cross_keep
#print axioms tail_unique
#print axioms apart_ne
#print axioms factor
#print axioms fixed_multiplier
#print axioms two_multiplier
#print axioms member_sound
#print axioms replay
#print axioms different_fibers
#print axioms within_sound
#print axioms prefix_sound
#print axioms tail_axis
#print axioms target_retained
#print axioms tail_sound
#print axioms anchor_excludes
#print axioms sides_exclude
#print axioms misses_all
#print axioms finite_gap
#print axioms outside_relation

-- The attachment belongs to both closures. One grid unit on either
-- side gives different membership, even with the largest allowed scale.
example : quartBound (1 : Int) (-3) (-3) 0 0 ∧ quad (1 : Int) (-3) 0 := by
  unfold quartBound quad
  decide +kernel

example : ¬ quart (4194304 : Int) (-12582913) 0 ∧ quad (4194304 : Int) (-12582913) 0 := by
  unfold quart quad
  decide +kernel

example : quart (4194304 : Int) (-12582911) 0 ∧ ¬ quad (4194304 : Int) (-12582911) 0 := by
  unfold quart quad
  decide +kernel

example : quad (5 : Int) (-17) 4 ∧ ¬ quad (5 : Int) (-17) 5 := by
  unfold quad
  decide +kernel

-- A width around the attachment has no uniform membership in either.
example : ¬ quartBound (4 : Int) (-13) (-11) (-1) 1 ∧ ¬ quad (4 : Int) (-11) 0 := by
  unfold quartBound quad
  decide +kernel

-- The same parameter, including an endpoint, cannot be certified apart.
example {a b : Cell Rat} {z : Rat × Rat} (h : Holds a z) (k : Holds b z) : ¬ Apart a b :=
  fun gap => apart_ne h k gap rfl

-- A prefix with two choices does not specify a limit.
example : Represents [⟨-4, 0, -1, 1, (1 : Int)⟩] (-3, 0) ∧
    Represents [⟨-4, 0, -1, 1, (1 : Int)⟩] (-4, 0) := by
  simp [Represents, Holds]
