import FiberBridges

/-!
Conditional route for the quadratic parameter plane. X ranges over M.
The external inputs are incidence, shrinkage and order properties of the
actual cuts. No enumeration bound or uniform separation oracle is assumed.
-/
namespace C1.FiberBridges.Tan
open Side

abbrev Pair := Rat × Rat

/-- The raw home label denotes the inside in the chart cut at zero.
After orientation it denotes the strict side of the center m. -/
def orient (center test : Side) : Side :=
  match center, test with
  | .home, s => s
  | .far, .home => .far
  | .far, .far => .home
  | _, _ => .onLine

def Opposite (s t : Side) : Prop :=
  (s = home ∧ t = far) ∨ (s = far ∧ t = home)

theorem orient_far (s t : Side) : orient s t = far ↔ Opposite s t := by
  cases s <;> cases t <;> simp [orient, Opposite]

theorem avoids {s t : Side} (h : Opposite s t) : s ≠ onLine ∧ t ≠ onLine := by
  rcases h with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ <;> decide

variable {X : Type} {m : X} {side : Pair → X → Side}
  {rational periodic : Pair → Prop}

def rel (side : Pair → X → Side) (m : X) (i : Pair) (x : X) :=
  orient (side i m) (side i x)

/-- The piece before the closed-side reduction. At a given level T 2.15
identifies the walls. The cap is the equipotential sublevel on M. -/
def Piece (side : Pair → X → Side) (m : X) (cuts : List Pair) (cap : X → Prop) (x : X) :=
  cap x ∧ ((∀ i ∈ cuts, rel side m i x = home) ∨
    ∃ i ∈ cuts, side i x = onLine)

/-- Each active boundary line lies in every retained closed side.
This is the incidence input for disjoint walls of one common region. -/
def Active (side : Pair → X → Side) (m : X) (cuts : List Pair) :=
  ∀ i ∈ cuts, ∀ j ∈ cuts, ∀ x, side i x = onLine → rel side m j x ≠ far

/-- On M the only point of a wall is its landing. The Mojo pairwise
check on landings therefore suffices for the full incidence condition. -/
theorem activeOfLandings {cuts : List Pair} (landing : Pair → X)
    (unique : ∀ i ∈ cuts, ∀ x, side i x = onLine → x = landing i)
    (walls : ∀ i ∈ cuts, ∀ j ∈ cuts, i ≠ j → side j (landing i) = side j m) :
    Active side m cuts := by
  intro i hi j hj x hx
  unfold rel
  by_cases e : i = j
  · subst j
    rw [hx]
    cases side i m <;> decide
  · rw [unique i hi x hx, walls i hi j hj e]
    cases side j m <;> decide

theorem closedAdapter {cuts : List Pair} {cap : X → Prop}
    (strict : ∀ i ∈ cuts, side i m ≠ onLine)
    (active : Active side m cuts) (zero : ∀ x, cap x) (x : X) :
    Piece side m cuts cap x ↔ ClosedPiece (rel side m) cuts x := by
  constructor
  · rintro ⟨_,inside | ⟨i,hi,line⟩⟩ j hj
    · rw [inside j hj]; decide
    · exact active i hi j hj x line
  · intro kept
    refine ⟨zero x, ?_⟩
    by_cases h : ∃ i ∈ cuts, side i x = onLine
    · exact .inr h
    left
    intro i hi
    have off : side i x ≠ onLine := fun he => h ⟨i,hi,he⟩
    have h1 := strict i hi
    have h2 := kept i hi
    unfold rel at *
    cases hc : side i m <;> cases hx : side i x <;> simp_all [orient]

/-- A finite scan can only produce a strict witness. In particular a line
through x can never be returned, even when a later cut succeeds. -/
def scan (side : Pair → X → Side) (m x : X) (cuts : List Pair) :=
  cuts.find? (fun i => rel side m i x == far)

theorem scan_none (cuts : List Pair) (x : X) :
    scan side m x cuts = none ↔ ClosedPiece (rel side m) cuts x := by
  simp [scan, List.find?_eq_none, ClosedPiece]

theorem scan_sound {cuts : List Pair} {x : X} {i : Pair}
    (found : scan side m x cuts = some i) :
    i ∈ cuts ∧ Opposite (side i m) (side i x) := by
  refine ⟨List.mem_of_find?_eq_some found, (orient_far _ _).mp ?_⟩
  have test := List.find?_some found
  exact eq_of_beq test

/-- Geometry and the shrinking basis are separate imports. In particular
the latter is about the very same pieces as the former. -/
structure Family (m : X) (side : Pair → X → Side) (rational : Pair → Prop) where
  cuts : Nat → List Pair
  cap : Nat → X → Prop
  boundary : ∀ n, ∀ i ∈ cuts n, rational i ∧ side i m ≠ onLine
  landing : Pair → X
  unique : ∀ n, ∀ i ∈ cuts n, ∀ x, side i x = onLine → x = landing i
  walls : ∀ n, ∀ i ∈ cuts n, ∀ j ∈ cuts n, i ≠ j → side j (landing i) = side j m
  zero : ∀ n x, cap n x
  neighborhood : (X → Prop) → Prop
  distinguish : ∀ x, x ≠ m → ∃ U, neighborhood U ∧ ¬ U x
  basis : ∀ U, neighborhood U → ∃ n, ∀ x, Piece side m (cuts n) (cap n) x → U x

theorem locate (T : Family m side rational) {x : X} (ne : x ≠ m) :
    ∃ n i, scan side m x (T.cuts n) = some i ∧ rational i ∧
      Opposite (side i m) (side i x) := by
  obtain ⟨U,hU,miss⟩ := T.distinguish x ne
  obtain ⟨n,small⟩ := T.basis U hU
  cases h : scan side m x (T.cuts n) with
  | none =>
    have keep := (scan_none _ _).mp h
    have piece := (closedAdapter (fun i hi => (T.boundary n i hi).2)
      (activeOfLandings T.landing (T.unique n) (T.walls n)) (T.zero n) x).mpr keep
    exact False.elim (miss (small x piece))
  | some i =>
    obtain ⟨hi,opp⟩ := scan_sound h
    exact ⟨n,i,h,(T.boundary n i hi).1,opp⟩

def Separated (side : Pair → X → Side) (allowed : Pair → Prop) (x y : X) :=
  ∃ i, allowed i ∧ Opposite (side i x) (side i y)

theorem singleton_iff (T : Family m side rational) (x : X) :
    ¬ Separated side rational m x ↔ x = m := by
  constructor
  · intro no
    apply Classical.byContradiction
    intro ne
    obtain ⟨_,i,_,q,h⟩ := locate T ne
    exact no ⟨i,q,h⟩
  · rintro rfl ⟨i,_,h⟩
    simp [Opposite] at h
    grind

/-- When one pair is periodic, strict nesting puts the closed inner
side in the open outer side. Two preperiodic cuts may share a landing,
so no such condition is imposed on them. -/
def Nested (side : Pair → X → Side) (rational periodic : Pair → Prop) :=
  ∀ i j, rational i → rational j → periodic i ∨ periodic j →
    j.1 < i.1 → i.2 < j.2 →
    ∀ x, side i x ≠ far → side j x = home

theorem outsideNested (nest : Nested side rational periodic) {i j : Pair}
    (ri : rational i) (rj : rational j) (p : periodic i ∨ periodic j) (l : j.1 < i.1) (r : i.2 < j.2)
    {x : X} (out : side j x = far) : side i x = far := by
  apply Classical.byContradiction
  intro no
  exact absurd ((nest i j ri rj p l r x no).symm.trans out) (by decide)

/-- For a nonperiodic cut, Step B supplies an outer approximation at
the center or at the cut landing. The gap and access data are geometric. -/
def Positioned (side : Pair → X → Side) (periodic : Pair → Prop) (m : X) (i : Pair) :=
  Location (fun a b => periodic (a,b)) (fun a b => side (a,b) m = home)
    (fun a b => side (a,b) m = far) i.1 i.2

theorem replaceOne (nest : Nested side rational periodic) (incl : ∀ i, periodic i → rational i)
    {i : Pair} (ri : rational i) (kind : periodic i ∨ Positioned side periodic m i)
    {x : X} (opp : Opposite (side i m) (side i x)) : Separated side periodic m x := by
  rcases kind with ready | loc
  · exact ⟨i,ready,opp⟩
  · have lift := promote (m := m) (x := x)
      (inside := fun z a b => side (a,b) z = home)
      (out := fun z a b => side (a,b) z = far) loc
    have transport : (side i m = home → side i x = far) ∧
        (side i m = far → side i x = home) := by unfold Opposite at opp; grind
    obtain ⟨a,b,p,h⟩ := lift transport
      (fun a b p l r inside =>
        ⟨nest (a,b) i (incl _ p) ri (.inl p) l r m (by simp [inside]),
          outsideNested nest (incl _ p) ri (.inl p) l r⟩)
      (fun a b p l r out =>
        ⟨outsideNested nest ri (incl (a,b) p) (.inr p) l r out,
          fun hx => nest i (a,b) ri (incl _ p) (.inr p) l r x (by simp [hx])⟩)
    exact ⟨(a,b),p,h⟩

/-- Two disjoint proper lines have a pair of disjoint closed sides.
Equivalently the two opposite open sides cover M. No point on either
line can serve as an open-side witness for that line. -/
def Unlinked (side : Pair → X → Side) (old new : Pair) :=
  ∃ a b, a ≠ onLine ∧ b ≠ onLine ∧ ∀ z, side old z = a ∨ side new z = b

theorem transfer {old new : Pair} {m x y : X}
    (unlinked : Unlinked side old new) (line : side old m = onLine)
    (xy : Opposite (side old x) (side old y)) (mx : Opposite (side new m) (side new x)) :
    Opposite (side new x) (side new y) := by
  obtain ⟨a,b,ha,_,cover⟩ := unlinked
  have mb : side new m = b := (cover m).resolve_left (by grind)
  have xa : side old x = a := (cover x).resolve_right (by unfold Opposite at mx; grind)
  have hy : side new y = side new m := by
    rcases cover y with ya | yb
    · unfold Opposite at xy
      grind
    · exact yb.trans mb.symm
  rw [hy]
  exact mx.elim (fun h => .inr h.symm) (fun h => .inl h.symm)

/-- At a Misiurewicz point only the two extreme rational accesses are
needed, possibly equal. Step B supplies the outer pairs. The side laws
are stated independently of any parameter to be separated. -/
structure Access (side : Pair → X → Side) (rational periodic : Pair → Prop) (m : X) where
  lo : Rat
  hi : Rat
  ordered : lo ≤ hi
  Y : Type
  near : (Y → Prop) → Prop
  lands : Y → Rat → Prop
  good : Y → Prop
  supply : ∀ U, near U → ∃ x a b, U x ∧ good x ∧ lands x a ∧ lands x b ∧ a < b
  carry : ∀ x a b, good x → lands x a → lands x b → a < b → periodic (a,b)
  surround : ∀ x a b, good x → lands x a → lands x b → a < b → a < lo ∧ hi < b
  avoid : Avoids near lands lo hi
  between : ∀ i, rational i → side i m = home → i.1 < lo ∧ hi < i.2
  bracket : ∀ a b, periodic (a,b) → a < lo → hi < b → side (a,b) m = home

/-- No location or periodic replacement premise is imposed on the cuts. -/
structure Replacement (side : Pair → X → Side) (rational periodic : Pair → Prop) where
  incl : ∀ i, periodic i → rational i
  nest : Nested side rational periodic
  landing : ∀ i, rational i → ¬ periodic i →
    ∃ m, side i m = onLine ∧ (∀ j, periodic j → Unlinked side i j) ∧
      Nonempty (Family m side rational) ∧ Nonempty (Access side rational periodic m)

theorem inward (R : Replacement side rational periodic)
    (A : Access side rational periodic m) {i : Pair} (ri : rational i)
    {x : X} (hm : side i m = home) (hx : side i x = far) :
    Separated side periodic m x := by
  obtain ⟨l,r⟩ := A.between i ri hm
  have outer : Outer (fun a b => periodic (a,b)) A.lo A.hi :=
    stepB A.supply A.carry A.surround A.avoid
  have loc : Positioned side periodic m i :=
    .surrounding A.lo A.hi l r outer A.bracket
  exact replaceOne R.nest R.incl ri (.inr loc) (.inl ⟨hm,hx⟩)

theorem reverseSep {x y : X} (h : Separated side periodic x y) :
    Separated side periodic y x := by
  obtain ⟨j,p,hj⟩ := h
  exact ⟨j,p,hj.elim (fun h => .inr h.symm) (fun h => .inl h.symm)⟩

/-- Separate two Misiurewicz points by applying Step B to the one
on the inside of the selected rational cut. -/
theorem periodicBetween (R : Replacement side rational periodic)
    (T : Family m side rational) (A : Access side rational periodic m)
    {q : X} (B : Access side rational periodic q) (ne : q ≠ m) :
    Separated side periodic m q := by
  obtain ⟨_,i,_,ri,opp⟩ := locate T ne
  rcases opp with ⟨hm,hq⟩ | ⟨hm,hq⟩
  · exact inward R A ri hm hq
  · exact reverseSep (inward R B ri hq hm)

/-- If the first cut is preperiodic, use a second cut between its
landing q and m. No access at x, uniform rate or internal gap hypothesis
is needed. The same periodic pair transfers back by unlinking. -/
theorem periodicAt (R : Replacement side rational periodic)
    (T : Family m side rational) (A : Access side rational periodic m)
    {x : X} (ne : x ≠ m) : Separated side periodic m x := by
  obtain ⟨_,i,_,ri,opp⟩ := locate T ne
  by_cases p : periodic i
  · exact ⟨i,p,opp⟩
  obtain ⟨q,line,compat,_,⟨B⟩⟩ := R.landing i ri p
  have qm : q ≠ m := fun e => (avoids opp).1 (e ▸ line)
  obtain ⟨j,pj,h⟩ := reverseSep (periodicBetween R T A B qm)
  exact ⟨j,pj,transfer (compat j pj) line opp h⟩

theorem replacePair (R : Replacement side rational periodic) (x y : X) :
    Separated side rational x y ↔ Separated side periodic x y := by
  constructor
  · rintro ⟨i,ri,h⟩
    by_cases p : periodic i
    · exact ⟨i,p,h⟩
    obtain ⟨m,line,compat,⟨T⟩,⟨A⟩⟩ := R.landing i ri p
    have ne : x ≠ m := fun e => (avoids h).1 (e ▸ line)
    obtain ⟨j,pj,mx⟩ := periodicAt R T A ne
    exact ⟨j,pj,transfer (compat j pj) line h mx⟩
  · rintro ⟨j,p,h⟩
    exact ⟨j,R.incl j p,h⟩

/-- F 3.1 includes component lines. The two geometric hypotheses about
common hyperbolic closures stay separate from rational replacement. -/
theorem fiberDefinition (R : Replacement side rational periodic)
    (sep common : X → X → Prop) (irreflexive : ∀ x, ¬ sep x x)
    (closure : ∀ x y, x ≠ y → common x y → sep x y)
    (reduceLine : ∀ x y, x ≠ y → ¬ common x y → (sep x y ↔ Separated side rational x y))
    (x y : X) :
    ¬ sep x y ↔ x = y ∨ (¬ common x y ∧ ¬ Separated side periodic x y) := by
  by_cases eq : x = y
  · subst y
    simp [irreflexive]
  by_cases hc : common x y
  · simp [eq, hc, closure x y eq hc]
  rw [reduceLine x y eq hc, replacePair R]
  simp [eq, hc]

end C1.FiberBridges.Tan
