import Std

/-!
Conditional consequences of the quadratic fiber arguments after #65.
All geometric content enters as hypotheses. Rat is for rational witnesses in
the chart cut at zero. No analytic theorem or kernel tag is declared here.
-/
namespace C1.FiberBridges

section Pullback
variable {X : Type} {k : Nat} {f : X → X} {orbit grand : X → Prop}
  {c : X} {z : Nat → X} {cell : (X → Prop) → (Fin k → X) → Prop}

/-- The set W represents a finite-plane closure. The supplied geometric
predicate cell records a region with k rational cuts and their landings. -/
def Isolates (orbit : X → Prop) (a : X) (W : X → Prop) :=
  W a ∧ ∀ x, orbit x → W x → x = a

/-- Only the one-step geometric lift is imported. It cannot be invoked
until the current closure has been shown to miss the critical value. -/
def Lift (f : X → X) (c : X) (cell : (X → Prop) → (Fin k → X) → Prop) :=
  ∀ W b y, cell W b → W (f y) → ¬ W c →
    ∃ V d, cell V d ∧ V y ∧ (∀ x, V x → W (f x)) ∧
      (∀ x x', V x → V x' → f x = f x' → x = x') ∧
      ∀ j, f (d j) = b j

theorem stepA (hc : orbit c) (hz : ∀ n, z n ≠ c) (chain : ∀ n, f (z (n+1)) = z n)
    (forward : ∀ x, orbit x → orbit (f x)) (stable : ∀ x, grand x → grand (f x))
    (lift : Lift f c cell) {W b} (start : cell W b) (isolated : Isolates orbit (z 0) W)
    (safe : ∀ j, ¬ grand (b j)) (n : Nat) :
    ∃ V d, cell V d ∧ Isolates orbit (z n) V ∧ (¬ V c) ∧ ∀ j, ¬ grand (d j) := by
  induction n with
  | zero => exact ⟨W, b, start, isolated, fun h => hz 0 (isolated.2 c hc h).symm, safe⟩
  | succ n ih =>
    obtain ⟨U, e, ce, iso, miss, off⟩ := ih
    obtain ⟨V, d, cd, hy, maps, inj, lands⟩ :=
      lift U e (z (n+1)) ce (by rw [chain]; exact iso.1) miss
    have only : Isolates orbit (z (n+1)) V := by
      refine ⟨hy, fun x hx vx => inj x _ vx hy ?_⟩
      exact (iso.2 _ (forward x hx) (maps x vx)).trans (chain n).symm
    refine ⟨V, d, cd, only, fun h => hz _ (only.2 c hc h).symm, fun j h => off j ?_⟩
    rw [← lands j]
    exact stable _ h
end Pullback

/-- Closed interval injectivity at scale D (positive integer in use).
A width of exactly 1/D already gives the same doubled residue twice. -/
theorem rate {a b D : Rat} (pos : 0 < D)
    (inj : ∀ x y : Rat, a ≤ x → x ≤ b → a ≤ y → y ≤ b → D*y = D*x + 1 → x = y) :
    b - a < 1 / D := by
  have hi := Rat.inv_pos.mpr pos
  have hp : (0 : Rat) < 1 / D := by grind
  have he : D * (a + 1 / D) = D * a + 1 := by grind
  apply Classical.byContradiction
  intro h
  have eq := inj a (a + 1 / D) (by grind) (by grind) (by grind) (by grind) he
  grind

/-- Outer approximation with arbitrary collars, also when lo = hi. -/
def Outer (periodic : Rat → Rat → Prop) (lo hi : Rat) :=
  ∀ L R : Rat, L < lo → hi < R →
    ∃ a b, periodic a b ∧ L < a ∧ a < lo ∧ hi < b ∧ b < R

section Limits
variable {X : Type} {near : (X → Prop) → Prop} {lands : X → Rat → Prop}
  {periodic : Rat → Rat → Prop} {lo hi : Rat}

/-- Compact avoidance input for a continuous dynamical landing map.
The bad compact angle set is [0,L] ∪ [R,1]. -/
def Avoids (near : (X → Prop) → Prop) (lands : X → Rat → Prop) (lo hi : Rat) :=
  ∀ L R : Rat, L < lo → hi < R →
    ∃ U, near U ∧ ∀ x, U x → ∀ t, lands x t → L < t ∧ t < R

/-- B. Tan 2.3 supplies nearby candidates, 2.11 transfers them and
2.12 plus the rational accesses at the target fixes the side. -/
theorem stepB {good : X → Prop}
    (supply : ∀ U, near U → ∃ x a b, U x ∧ good x ∧ lands x a ∧ lands x b ∧ a < b)
    (transfer : ∀ x a b, good x → lands x a → lands x b → a < b → periodic a b)
    (side : ∀ x a b, good x → lands x a → lands x b → a < b → a < lo ∧ hi < b)
    (avoid : Avoids near lands lo hi) : Outer periodic lo hi := by
  intro L R hl hr
  obtain ⟨U, hU, bound⟩ := avoid L R hl hr
  obtain ⟨x, a, b, hx, g, ha, hb, ab⟩ := supply U hU
  obtain ⟨h1,h2⟩ := side x a b g ha hb ab
  exact ⟨a,b,transfer x a b g ha hb ab,(bound x hx a ha).1,h1,h2,(bound x hx b hb).2⟩

/-- D. Rank only orders the finite orbit points on the terminal tree arc.
The closed sector intersects the orbit only along this arc, up to the base. -/
theorem nearest {eligible : X → Prop} (rank : X → Nat) (x : X) (hx : eligible x) :
    ∃ w, eligible w ∧ ∀ y, eligible y → ¬ rank y < rank w := by
  by_cases h : ∃ y, eligible y ∧ rank y < rank x
  · obtain ⟨y,hy,lt⟩ := h
    exact nearest rank y hy
  · exact ⟨x,hx,fun y hy lt => h ⟨y,hy,lt⟩⟩
termination_by rank x

structure TerminalArc (X : Type) (U : X → Prop) (lands : X → Rat → Prop)
    (lo hi : Rat) (portrait : X → Rat → Rat → Prop) (orbit closedSector : X → X → Prop) where
  eligible : X → Prop
  rank : X → Nat
  seed : ∃ x, eligible x
  localizes : ∀ w, eligible w → U w
  rays : ∀ w, eligible w → ∃ a b, portrait w a b ∧ lands w a ∧ lands w b ∧ a < lo ∧ hi < b
  tree : ∀ w y, eligible w → orbit w y → closedSector w y → y ≠ w →
    eligible y ∧ rank y < rank w

/-- portrait includes the valence and critical-value incidence assumptions.
Milnor 1.1 uses the closure. Milnor 1.2 then gives parameter co-landing. -/
theorem stepD {portrait characteristic : X → Rat → Rat → Prop}
    {orbit closedSector : X → X → Prop}
    (supply : ∀ U, near U → Nonempty (TerminalArc X U lands lo hi portrait orbit closedSector))
    (milnor11 : ∀ w a b, portrait w a b → (∀ y, orbit w y → closedSector w y → y = w) →
      characteristic w a b)
    (milnor12 : ∀ w a b, characteristic w a b → periodic a b)
    (avoid : Avoids near lands lo hi) : Outer periodic lo hi := by
  intro L R hl hr
  obtain ⟨U, hU, bound⟩ := avoid L R hl hr
  obtain ⟨A⟩ := supply U hU
  obtain ⟨x,hx⟩ := A.seed
  obtain ⟨w,hw,minimal⟩ := nearest A.rank x hx
  obtain ⟨a,b,p,ha,hb,al,bh⟩ := A.rays w hw
  have small := bound w (A.localizes w hw)
  refine ⟨a,b,milnor12 w a b (milnor11 w a b p ?_), (small a ha).1,al,bh,(small b hb).2⟩
  intro y hy ys
  apply Classical.byContradiction
  intro ne
  obtain ⟨ey,lt⟩ := A.tree w y hw hy ys ne
  exact minimal y ey lt
end Limits

/-- The wrap gap includes zero. Endpoints of a separator do not count. -/
theorem wrapGap {P : Rat → Rat → Prop} {l r e : Rat} (h : Outer P l r) (he : 0 < e) :
    ∃ a b, P a b ∧ a < l ∧ r < b ∧ ∀ t, t ≤ l - e ∨ r + e ≤ t → t < a ∨ b < t := by
  obtain ⟨a,b,p,left,al,rb,right⟩ := h (l-e) (r+e) (by grind) (by grind)
  exact ⟨a,b,p,al,rb,by intros; grind⟩

/-- C. u,v are the extrema of *all rational* accesses at the auxiliary
landing. The supplied pair s,t need not be extremal. -/
theorem stepC {P : Rat → Rat → Prop} {l r s t u v e : Rat}
    (range : l < u ∧ u ≤ s ∧ s < t ∧ t ≤ v ∧ v < r)
    (rateL : s - l < e) (rateR : r - t < e) (outer : Outer P u v) :
    ∃ a b, P a b ∧ l < a ∧ a < u ∧ v < b ∧ b < r ∧
      ∀ q, l + e ≤ q → q ≤ r - e → a < q ∧ q < b := by
  obtain ⟨a,b,p,la,au,vb,br⟩ := outer l r range.1 range.2.2.2.2
  exact ⟨a,b,p,la,au,vb,br,by intros; grind⟩

inductive Side where | home | onLine | far
  deriving DecidableEq

/-- M sees no equipotential. A closed cut retains the home side and the
line itself. The center m must be strictly on the home side of each cut. -/
def ClosedPiece {X I : Type} (side : I → X → Side) (cuts : List I) (x : X) :=
  ∀ i ∈ cuts, side i x ≠ .far

theorem outside {X I : Type} {side : I → X → Side} {cuts : List I} {x : X}
    (h : ¬ ClosedPiece side cuts x) : ∃ i ∈ cuts, side i x = .far := by
  induction cuts with
  | nil => exact False.elim (h (by simp [ClosedPiece]))
  | cons i rest ih =>
    by_cases far : side i x = .far
    · exact ⟨i,by simp,far⟩
    · obtain ⟨j,hj,f⟩ := ih (fun keep => h (by
        intro t ht
        rcases List.mem_cons.mp ht with rfl | ht
        · exact far
        · exact keep t ht))
      exact ⟨j,List.mem_cons_of_mem _ hj,f⟩

/-- Direct route. X is the subtype of parameters in M. The Tan input is
shrinkage for the actual closed cuts, not local connectivity in isolation. -/
theorem direct {X I : Type} {m : X} {side : I → X → Side} {cuts : Nat → List I}
    {rational : I → Prop}
    (boundary : ∀ n, ∀ i ∈ cuts n, rational i ∧ side i m = .home)
    (shrinks : ∀ x, x ≠ m → ∃ n, ¬ ClosedPiece side (cuts n) x)
    (x : X) (ne : x ≠ m) :
    ∃ i, rational i ∧ side i m = .home ∧ side i x = .far := by
  obtain ⟨n,out⟩ := shrinks x ne
  obtain ⟨i,hi,far⟩ := outside out
  exact ⟨i,(boundary n i hi).1,(boundary n i hi).2,far⟩

end C1.FiberBridges

namespace C1.FiberBridges

/-- A Tan cut around m viewed in the chart omitting zero.
In the surrounding case l,r are the extreme accesses at m. In the
internal case l,r delimit a gap of m and u,v are the extreme accesses
at the landing of the cut. "inside" always refers to the nonzero arc. -/
inductive Location (P inside outsideWake : Rat → Rat → Prop) (s t : Rat) : Prop where
  | surrounding (l r : Rat) (left : s < l) (right : r < t) (outer : Outer P l r)
      (access : ∀ a b, P a b → a < l → r < b → inside a b)
  | internal (l u v r : Rat) (order : l < u ∧ u ≤ s ∧ t ≤ v ∧ v < r)
      (outer : Outer P u v)
      (gap : ∀ a b, P a b → l < a → b < r → outsideWake a b)

/-- The new pair must strictly separate m from x. The other parameter
x may have no given access. Its side travels by strict nesting alone. -/
theorem promote {X : Type} {m x : X} {P : Rat → Rat → Prop}
    {inside out : X → Rat → Rat → Prop} {s t : Rat}
    (loc : Location P (inside m) (out m) s t)
    (farSide : (inside m s t → out x s t) ∧ (out m s t → inside x s t))
    (shrink : ∀ a b, P a b → s < a → b < t → inside m a b → inside m s t ∧
      (out x s t → out x a b))
    (expand : ∀ a b, P a b → a < s → t < b → out m a b → out m s t ∧
      (inside x s t → inside x a b)) :
    ∃ a b, P a b ∧ ((inside m a b ∧ out x a b) ∨ (out m a b ∧ inside x a b)) := by
  cases loc with
  | surrounding l r left right outer access =>
    obtain ⟨a,b,p,sa,al,rb,bt⟩ := outer _ _ left right
    have hm := access a b p al rb
    obtain ⟨old,move⟩ := shrink a b p sa bt hm
    exact ⟨a,b,p,.inl ⟨hm,move (farSide.1 old)⟩⟩
  | internal l u v r order outer gap =>
    obtain ⟨a,b,p,la,au,vb,br⟩ := outer _ _ order.1 order.2.2.2
    have hm := gap a b p la br
    obtain ⟨old,move⟩ := expand a b p (by grind) (by grind) hm
    exact ⟨a,b,p,.inr ⟨hm,move (farSide.2 old)⟩⟩

end C1.FiberBridges

namespace C1.FiberBridges

/-- A finite set of forbidden left endpoints can be avoided by tightening
the collar. Only strictly exterior witnesses are used. -/
theorem fresh {Q : Rat → Rat → Prop} {l r : Rat} (supply : Outer Q l r)
    (bad : List Rat) (L R : Rat) (hl : L < l) (hr : r < R) :
    ∃ a b, Q a b ∧ L < a ∧ a < l ∧ r < b ∧ b < R ∧ a ∉ bad := by
  induction bad generalizing L with
  | nil =>
    obtain ⟨a,b,p,la,al,rb,br⟩ := supply L R hl hr
    exact ⟨a,b,p,la,al,rb,br,by simp⟩
  | cons t ts ih =>
    by_cases h : L < t ∧ t < l
    · obtain ⟨a,b,p,ta,al,rb,br,free⟩ := ih t h.2
      exact ⟨a,b,p,by grind,al,rb,br,by simp; grind⟩
    · obtain ⟨a,b,p,la,al,rb,br,free⟩ := ih L hl
      exact ⟨a,b,p,la,al,rb,br,by simp; grind⟩

/-- An alternative to the terminal-tree proof of D. Q denotes rational
pairs. rays a lists the rational accesses at the landing of a.
For a nonperiodic pair, Step B is needed at that landing. -/
theorem nestedD {P Q : Rat → Rat → Prop} {l r : Rat} (lr : l < r)
    (supply : Outer Q l r) (rays : Rat → List Rat)
    (unlinked : ∀ s t a b, Q s t → Q a b → s < a → a < b → b < t → a ∉ rays s →
      ∀ u ∈ rays a, s < u ∧ u < t)
    (classify : ∀ a b, Q a b → P a b ∨
      ∃ u v, u ∈ rays a ∧ v ∈ rays a ∧ u ≤ a ∧ b ≤ v ∧ Outer P u v) :
    Outer P l r := by
  intro L R hl hr
  obtain ⟨s,t,q,ls,sl,rt,tr⟩ := supply L R hl hr
  obtain ⟨a,b,h,sa,al,rb,bt,distinct⟩ := fresh supply (rays s) s t sl rt
  rcases classify a b h with p | ⟨u,v,hu,hv,ua,bv,outer⟩
  · exact ⟨a,b,p,by grind,al,rb,by grind⟩
  · have between := unlinked s t a b q h sa (by grind) bt distinct
    obtain ⟨x,y,p,sx,xu,vy,yt⟩ := outer s t (between u hu).1 (between v hv).2
    exact ⟨x,y,p,by grind,by grind,by grind,by grind⟩

end C1.FiberBridges

namespace C1.FiberBridges

/-- The closed piece is bounded by an arbitrarily small common scale.
A positive separation scale suffices for each distinct point. This is
formulated with predicates so no numerical encoding of M is assumed. -/
theorem singleton {X I E : Type} {m : X} {side : I → X → Side} {cuts : Nat → List I}
    {rational : I → Prop} {separated : X → X → Prop} {small : E → X → Prop}
    (boundary : ∀ n, ∀ i ∈ cuts n, rational i ∧ side i m = .home)
    (basis : ∀ e, ∃ n, ∀ x, ClosedPiece side (cuts n) x → small e x)
    (distinguish : ∀ x, x ≠ m → ∃ e, ¬ small e x)
    (adapter : ∀ i x, rational i → side i m = .home → side i x = .far → separated m x)
    (irreflexive : ¬ separated m m) (x : X) :
    ¬ separated m x ↔ x = m := by
  constructor
  · intro noSep
    apply Classical.byContradiction
    intro ne
    have shrinks : ∀ y, y ≠ m → ∃ n, ¬ ClosedPiece side (cuts n) y := by
      intro y hy
      obtain ⟨e,far⟩ := distinguish y hy
      obtain ⟨n,bound⟩ := basis e
      exact ⟨n,fun h => far (bound y h)⟩
    obtain ⟨i,rat,home,far⟩ := direct boundary shrinks x ne
    exact noSep (adapter i x rat home far)
  · rintro rfl
    exact irreflexive

end C1.FiberBridges
