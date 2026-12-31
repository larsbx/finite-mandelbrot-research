import ClosureNest

/-!
Coordinates in a #71 Cell are scaled by four. The critical orbit below
uses ordinary coordinates. Arithmetic is over a linearly ordered ring.
-/
namespace C1.PeriodicBoxes
open Lean.Grind Std Lean.Grind.OrderedRing
open C1.CommonClosure C1.FiberBridges C1.FiberBridges.Tan

theorem midpoint (l h : Int) (ok : l ≤ h) :
    let m := (l+h)/2
    l ≤ m ∧ m ≤ h ∧ m-l ≤ h-m := by
  dsimp
  omega

theorem rounded_radius (h : Int) : 3*h ≤ 2*((3*h+1)/2) := by omega

section Geometry
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

structure Cover (R : Type) where
  x : R
  y : R
  r : R
  s : R

def Encloses (d : Cover R) (b : Cell R) :=
  d.s = b.s ∧ ∃ h : R, 0 ≤ h ∧ 3*h ≤ 2*d.r ∧
    d.x-h ≤ b.xl ∧ b.xh ≤ d.x+h ∧ d.y-h ≤ b.yl ∧ b.yh ≤ d.y+h

def InCover (d : Cover R) (z : R × R) :=
  let x := z.1*d.s - d.x
  let y := z.2*d.s - d.y
  x*x+y*y ≤ d.r*d.r

theorem sq_bound {z h : R} (l : -h ≤ z) (u : z ≤ h) : z*z ≤ h*h := by
  by_cases pos : 0 ≤ z
  · exact square_mono u pos
  have := square_mono (show -z ≤ h by grind) (show 0 ≤ -z by grind)
  grind

theorem cover_sound {b g : Cell R} {d : Cover R} {z : R × R}
    (member : Holds b z) (rounded : Within b g) (box : Encloses d g) : InCover d z := by
  obtain ⟨_,l,r,t,u⟩ := within_sound rounded member
  obtain ⟨scale,h,hn,hr,xl,xh,yl,yh⟩ := box
  have := sq_bound (z := z.1*g.s - d.x) (h := h) (by grind) (by grind)
  have := sq_bound (z := z.2*g.s - d.y) (h := h) (by grind) (by grind)
  have := square_mono hr (by grind)
  have := sq_nonneg (a := h)
  unfold InCover
  rw [scale]
  grind

def orbit (c : R × R) : Nat → R × R
  | 0 => (0, 0)
  | n+1 =>
    let z := orbit c n
    (z.1*z.1-z.2*z.2+c.1, 2*z.1*z.2+c.2)

def Bounded (c : R × R) := ∃ B : R, ∀ n, let z := orbit c n; z.1*z.1 + z.2*z.2 ≤ B

theorem real_orbit {a : R} (lo : -2 ≤ a) (hi : a ≤ 0) (n : Nat) :
    let z := orbit (a,0) n
    a ≤ z.1 ∧ z.1 ≤ -a ∧ z.2 = 0 := by
  induction n with
  | zero => simp [orbit]; grind
  | succ n ih =>
    obtain ⟨l,r,i⟩ := ih
    have := sq_bound (h := -a) (by grind) r
    have := mul_nonpos_of_nonneg_of_nonpos (show 0 ≤ a+2 by grind) hi
    have := sq_nonneg (a := (orbit (a,0) n).1)
    simp only [orbit, i]
    grind

theorem real_bounded {a : R} (lo : -2 ≤ a) (hi : a ≤ 0) : Bounded (a,0) := by
  refine ⟨a*a, fun n => ?_⟩
  obtain ⟨l,r,i⟩ := real_orbit lo hi n
  have := sq_bound (h := -a) (by grind) r
  dsimp
  grind

theorem imaginary_orbit {b : R} (hb : b*b = 1) (n : Nat) :
    let z := orbit (0,b) n
    z = (0,0) ∨ z = (0,b) ∨ z = (-1,b) ∨ z = (0,-b) := by
  induction n with
  | zero => simp [orbit]
  | succ n ih =>
    simp only [orbit]
    rcases ih with h|h|h|h <;> rw [h] <;> simp only [Prod.mk.injEq] <;> grind

theorem imaginary_bounded {b : R} (hb : b*b = 1) : Bounded (0,b) := by
  refine ⟨2, fun n => ?_⟩
  dsimp
  have := zero_lt_one (R := R)
  rcases imaginary_orbit hb n with h|h|h|h <;> rw [h] <;> dsimp <;> grind

def Elementary (b : Cell R) :=
  (b.yl = 0 ∧ b.yh = 0 ∧ -8*b.s ≤ b.xl ∧ b.xh ≤ 0) ∨
  (b.xl = 0 ∧ b.xh = 0 ∧ b.yl = b.yh ∧ (b.yl = 4*b.s ∨ b.yl = -4*b.s))

theorem elementary_sound {b : Cell R} {x y : R}
    (h : Holds b (4*x,4*y)) (ok : Elementary b) : Bounded (x,y) := by
  obtain ⟨hs,l,r,d,u⟩ := h
  dsimp at l r d u
  have cancel : ∀ a t : R, a*b.s ≤ t*b.s → a ≤ t := by
    intro a t le
    by_cases hit : a ≤ t
    · exact hit
    have := mul_lt_mul_of_pos_right (show t < a by grind) hs
    grind
  rcases ok with ⟨ey,fy,lo,hi⟩ | ⟨ex,fx,e,hb⟩
  · have := cancel (-8) (4*x) (by grind)
    have := cancel (4*x) 0 (by grind)
    have := cancel 0 (4*y) (by grind)
    have := cancel (4*y) 0 (by grind)
    rw [show y = 0 by grind]
    exact real_bounded (by grind) (by grind)
  · have := cancel 0 (4*x) (by grind)
    have := cancel (4*x) 0 (by grind)
    rw [show x = 0 by grind]
    apply imaginary_bounded
    rcases hb with h|h
    · have := cancel 4 (4*y) (by grind)
      have := cancel (4*y) 4 (by grind)
      rw [show y = 1 by grind]; grind
    · have := cancel (-4) (4*y) (by grind)
      have := cancel (4*y) (-4) (by grind)
      rw [show y = -1 by grind]; grind

def scaled (z : R × R) := (4*z.1,4*z.2)

-- Record the actual stage, enclosing grid cell, covering bound, label
-- and level. The trap soundness assumption only concerns that bound.
def Logged (trap : Pair → Cover R → Nat → Side → Prop)
    (a : List (Cell R)) (i : Nat) (p : Pair) (s : Side) (level : Nat) :=
  ∃ b g d, a[i]? = some b ∧ Within b g ∧ Encloses d g ∧ trap p d level s

variable {trap : Pair → Cover R → Nat → Side → Prop}
  {side : Pair → R × R → Side} {periodic : Pair → Prop}
  {a b : List (Cell R)} {x y : R × R} {p : Pair}
  {i j l m : Nat} {s t : Side}

def TrapLaw (trap : Pair → Cover R → Nat → Side → Prop)
    (side : Pair → R × R → Side) (periodic : Pair → Prop) :=
  ∀ p d l s z, periodic p → trap p d l s → InCover d (scaled z) → side p z = s

theorem stage_sound (law : TrapLaw trap side periodic)
    (hx : Represents a (scaled x)) (valid : periodic p) (hit : Logged trap a i p s l) :
    side p x = s := by
  obtain ⟨cell,_,d,idx,rounded,cover,ok⟩ := hit
  exact law p d l s x valid ok (cover_sound (hx cell (List.mem_of_getElem? idx)) rounded cover)

theorem replay_sides (law : TrapLaw trap side periodic)
    (hx : Represents a (scaled x)) (hy : Represents b (scaled y)) (valid : periodic p)
    (left : Logged trap a i p s l) (right : Logged trap b j p t m)
    (opp : Opposite s t) : Opposite (side p x) (side p y) := by
  rw [stage_sound law hx valid left, stage_sound law hy valid right]
  exact opp

theorem same_label (law : TrapLaw trap side periodic) (hx : Represents a (scaled x))
    (valid : periodic p) (first : Logged trap a i p s l) (second : Logged trap a j p t m) :
    s = t := (stage_sound law hx valid first).symm.trans (stage_sound law hx valid second)

variable {K : Type}

theorem excludes_shared (law : TrapLaw trap side periodic)
    (hx : Represents a (scaled x)) (hy : Represents b (scaled y)) (valid : periodic p)
    (left : Logged trap a i p s l) (right : Logged trap b j p t m)
    (opp : Opposite s t) (closed : K → R × R → Prop)
    (kept : ∀ k u v, closed k u → closed k v → ¬ Opposite (side p u) (side p v)) :
    ¬ ∃ k, closed k x ∧ closed k y :=
  sides_exclude (side p) kept (replay_sides law hx hy valid left right opp)

variable [DecidableLE R]

def Domain (G : Reading R K) (a : List (Cell R)) :=
  (∃ c ∈ a, Elementary c) ∨ ∃ c ∈ a, ∃ k, Accept G c k

theorem domain_sound {G : Reading R K}
    (inside : ∀ k z, G.closed k (scaled z) → Bounded z)
    (hx : Represents a (scaled x)) (h : Domain G a) : Bounded x := by
  rcases h with ⟨c,idx,ok⟩ | ⟨c,idx,k,ok⟩
  · exact elementary_sound (hx c idx) ok
  · exact inside k x (member_sound ok (hx c idx))

/-- The forward use of F 3.1 and 3.2 needs membership on both sides.
It has no negative-search or approximation premise. -/
theorem periodic_exit {G : Reading R K} (fiber : R × R → R × R → Prop)
    (law : TrapLaw trap side periodic) (inside : ∀ k z, G.closed k (scaled z) → Bounded z)
    (line : ∀ z w, Bounded z → Bounded w → Separated side periodic z w → ¬ fiber z w)
    (hx : Represents a (scaled x)) (hy : Represents b (scaled y))
    (mx : Domain G a) (my : Domain G b) (valid : periodic p)
    (left : Logged trap a i p s l) (right : Logged trap b j p t m)
    (opp : Opposite s t) : ¬ fiber x y :=
  line x y (domain_sound inside hx mx) (domain_sound inside hy my)
    ⟨p,valid,replay_sides law hx hy valid left right opp⟩

end Geometry

section Streams
variable {X : Type} {side : Pair → X → Side} {periodic : Pair → Prop}
  {x y : X}

/-- An increasing budget includes each pair eventually. Stage indices
and precision budgets for the two sides may differ. -/
structure Schedule (periodic : Pair → Prop) where
  listed : Nat → Pair → Prop
  valid : ∀ n p, listed n p → periodic p
  fair : ∀ p, periodic p → ∃ n, listed n p

structure Reports (side : Pair → X → Side) (periodic : Pair → Prop) (x : X) where
  checked : Nat → Pair → Side → Prop
  sound : ∀ n p s, periodic p → checked n p s → side p x = s
  extract : ∀ p, periodic p → side p x ≠ .onLine → ∃ n, checked n p (side p x)

def Hit (C : Schedule periodic) (A : Reports side periodic x) (B : Reports side periodic y)
    (N : Nat) :=
  ∃ p k i j s t, k ≤ N ∧ i ≤ N ∧ j ≤ N ∧ C.listed k p ∧
    A.checked i p s ∧ B.checked j p t ∧ Opposite s t

theorem hit_mono {C : Schedule periodic} {A : Reports side periodic x}
    {B : Reports side periodic y} {m n : Nat} (le : m ≤ n) (hit : Hit C A B m) :
    Hit C A B n := by
  obtain ⟨p,k,i,j,s,t,_,_,_,h⟩ := hit
  exact ⟨p,k,i,j,s,t,by omega,by omega,by omega,h⟩

theorem hit_iff (C : Schedule periodic) (A : Reports side periodic x)
    (B : Reports side periodic y) :
    (∃ N, Hit C A B N) ↔ Separated side periodic x y := by
  constructor
  · rintro ⟨_,p,k,i,j,s,t,_,_,_,hp,ha,hb,sep⟩
    have v := C.valid k p hp
    refine ⟨p,v,?_⟩
    rw [A.sound i p s v ha, B.sound j p t v hb]
    exact sep
  · rintro ⟨p,v,sep⟩
    obtain ⟨k,hk⟩ := C.fair p v
    obtain ⟨i,hi⟩ := A.extract p v (avoids sep).1
    obtain ⟨j,hj⟩ := B.extract p v (avoids sep).2
    exact ⟨k+i+j,p,k,i,j,_,_,by omega,by omega,by omega,hk,hi,hj,sep⟩

-- With the #68 reduction and a proof of no common closure, the
-- unbounded statement is exact. No fixed cutoff is supplied.
theorem no_hit_iff {rational : Pair → Prop}
    (R : Replacement side rational periodic) (sep common : X → X → Prop)
    (irreflexive : ∀ z, ¬ sep z z)
    (closure : ∀ u v, u ≠ v → common u v → sep u v)
    (reduceLine : ∀ u v, u ≠ v → ¬ common u v → (sep u v ↔ Separated side rational u v))
    (outside : ¬ common x y)
    (C : Schedule periodic) (A : Reports side periodic x) (B : Reports side periodic y) :
    (∀ N, ¬ Hit C A B N) ↔ ¬ sep x y := by
  rw [← _root_.not_exists, hit_iff, fiberDefinition R sep common irreflexive closure reduceLine]
  by_cases e : x = y
  · subst y
    have no : ¬ Separated side periodic x x := by
      rintro ⟨_,_,h⟩
      unfold Opposite at h
      grind
    simp [no]
  simp [e, outside]

-- Even for a single eligible pair, a strict report on one side
-- may first appear after an arbitrary budget. This is a model of
-- the interfaces, with no assertion about a particular parameter.
theorem later_hit (N : Nat) (p : Pair) :
    ∃ (C : Schedule (fun q => q = p))
      (A : Reports (fun _ s => s) (fun q => q = p) Side.home)
      (B : Reports (fun _ s => s) (fun q => q = p) Side.far),
      (∀ k, k ≤ N → ¬ Hit C A B k) ∧ Hit C A B (N+1) := by
  let C : Schedule (fun q => q = p) :=
    ⟨fun _ q => q = p, fun _ _ h => h, fun _ h => ⟨0,h⟩⟩
  let report (d : Nat) (a : Side) : Reports (fun _ s => s) (fun q => q = p) a :=
    ⟨fun k _ s => d ≤ k ∧ a = s, fun _ _ _ _ h => h.2, fun _ _ _ => ⟨d, Nat.le_refl d, rfl⟩⟩
  refine ⟨C,report 0 .home,report (N+1) .far,?_,?_⟩
  · rintro k le ⟨q,u,i,j,s,t,_,_,hj,_,_,late,_⟩
    have : N+1 ≤ j := late.1
    omega
  · exact ⟨p,0,0,N+1,.home,.far,by omega,by omega,by omega,rfl,
      ⟨Nat.le_refl _,rfl⟩,⟨Nat.le_refl _,rfl⟩,Or.inl ⟨rfl,rfl⟩⟩

end Streams
end C1.PeriodicBoxes
