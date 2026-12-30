import PeriodicBoxes

open C1.PeriodicBoxes C1.FiberBridges.Tan

#print axioms midpoint
#print axioms rounded_radius
#print axioms sq_bound
#print axioms cover_sound
#print axioms real_orbit
#print axioms real_bounded
#print axioms imaginary_orbit
#print axioms imaginary_bounded
#print axioms elementary_sound
#print axioms stage_sound
#print axioms replay_sides
#print axioms same_label
#print axioms excludes_shared
#print axioms domain_sound
#print axioms periodic_exit
#print axioms hit_mono
#print axioms hit_iff
#print axioms no_hit_iff
#print axioms later_hit

example : Bounded ((-2 : Int),0) := real_bounded (by decide) (by decide)
example : Bounded ((0 : Int),0) := real_bounded (by decide) (by decide)
example : Bounded ((0 : Int),1) := imaginary_bounded (by decide)
example : Bounded ((0 : Int),-1) := imaginary_bounded (by decide)

example : ¬ Opposite .onLine .home ∧ ¬ Opposite .far .onLine := by
  unfold Opposite
  decide +kernel

-- Odd width across a negative midpoint. The upper half is the larger one.
example : ((-8388608 : Int) + (-8388607)) / 2 = -8388608 ∧
    (3 * (1 : Int) + 1) / 2 = 2 := by decide +kernel
