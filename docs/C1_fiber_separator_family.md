# C1 fiber separator family

Status: matching statement between the computed two-ray catalogue and the classical fiber definition. `SeparatorCatalogueCompleteness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`; no theorem tag or proof status changes. C1 is not proved.

The computed part is `kernel/mojo/c1/separator/root_separation.mojo`, with reference `reference/python/c1/root_separation_reference.py`.

## Source and convention

The fiber convention of this repository is that of [F] = D. Schleicher, *On Fibers and Local Connectivity of Mandelbrot and Multibrot Sets*, arXiv:math/9902155v1, for degree two. SHA-256 of the PDF read: `2ad1d8850bbf6c4ed9ae6e7f292479de71e26a4eb77c3628fd36caf151f151ae`.

- **Separation line** ([F] Def. 3.1): either two rational parameter rays landing at one point (a *ray pair*), or two rational parameter rays landing on the boundary of one interior component, joined by a simple curve inside it (a *component line*). By [F] Cor. 2.3 such a component is hyperbolic.
- **Separated**: some separation line *avoiding both* `c` and `c'` has them in different components of its complement.
- **Fiber** ([F] Def. 3.2): the points of `M` not separated from `c`.

So `OnSeparator` never separates, and it is not evidence of equality either: another line has to be tried.

Wakes are open. The wake of the period-one component is the plane without the ray at angle zero and its landing point `1/4`.

## Ray pairs alone do not give fibers

Any two points of the main cardioid are unseparated by every ray pair, but each has a trivial fiber ([F] Prop. 3.3). Hence, for a catalogue of ray pairs only, the implication

```text
(forall k. not Separated_k(A,B))  =>  SameFiber(A,B)
```

is **false**. Ray-pair non-separation is not even an equivalence relation. The root `-3/4` is unseparated from the root of `(1/7, 2/7)` and from the root `-5/4` of `(2/5, 3/5)`, yet the pair `(1/3, 2/3)` at `-3/4` separates those two.

## Statement

For `c, c'` in `M` write `H(c,c')` when both lie in the closure of one hyperbolic component.

**Proposition.** Let `c != c'` be points of `M`.

1. If `H(c,c')`, they are in different fibers.
2. If not `H(c,c')`, they are in different fibers iff a ray pair at *periodic* angles, avoiding both, separates them.

Therefore

```text
SameFiber(c,c')  iff  c = c'  or  ( not H(c,c')  and  no periodic ray pair separates c, c' ).
```

Component lines need no codes of their own: the clause `H` replaces them. Preperiodic pairs are sound separators but redundant.

### Proof

(1) is [F] Cor. 5.3: every point in the closure of a hyperbolic component has a trivial fiber. In (2), "if" is the definition. For "only if" let `L` separate `c` and `c'`.

**Step A: some rational ray pair separates them.** [F] asserts this inside the proof of Prop. 7.4; here is the argument. Suppose `L` is a component line through `H`, with root `rho`. It meets `M` only in `H` and at most two points of its boundary. Since not `H(c,c')`, say `c` is outside the closure of `H`.

*`c` in the wake of `H`.* By [F] Thm. 4.1 `c` is in the limb `S` of a satellite `H_r` attached at a parabolic `r != rho` of the boundary of `H`.

- `c'` in `S`: impossible, because `S` is connected ([F] Cor. 4.3) and disjoint from `L`.
- `c' = r`: not `H(c,c')` puts `c` outside the closure of `H_r`, so by Thm. 4.1 in a sublimb of `H_r` at some `r' != r`. The pair at `r'` separates.
- otherwise the pair at `r` separates.

*`c` outside the wake of `H`.* Then `c != rho`, and `H` has period greater than one.

- `c'` in the wake of `H`: the pair at `rho` separates.
- `c' != rho` outside the wake: impossible, because `M` minus the limb and `rho` is connected ([F] Cor. 5.4) and disjoint from `L`.
- `c' = rho`, `H` primitive: [F] Lemma 5.2 gives a rational ray pair.
- `c' = rho`, `H` a satellite of `H_0`: then `rho` is on the boundary of `H_0`, so `c` is outside the closure of `H_0`. If `c` is in the wake of `H_0` it lies in a sublimb at some `r != rho`, and the pair at `r` separates. If not, the pair at the root of `H_0` does.

**Step B: a periodic pair suffices** ([F] Prop. 7.6). Let a preperiodic pair at a Misiurewicz point `m` separate `c` and `c'`. No Misiurewicz point is in the closure of a hyperbolic component ([F] Cor. 5.5) and `m` has a trivial fiber ([F] Thm. 6.4), so Step A gives a ray pair separating `m` from `c`. If that pair is preperiodic, [F] Lemma 6.2 gives a periodic pair separating `m` from it, hence from `c`. Let `R` be the periodic pair so obtained and `D` its side containing `c`. The rays at `m` do not meet `R` or `D`. If `c'` were in `D` or on `R`, the connected set `D` with `R` would join `c` to `c'` without meeting the pair at `m`. So `R` separates `c` from `c'`. []

## Consequence for C1

By [F] Cor. 3.6 local connectivity of `M` is equivalent to triviality of all fibers. With the proposition:

```text
MLC  iff  every two distinct points of M with no common hyperbolic closure
          are separated by some periodic ray pair.
```

The right side is not proved here. This restates the open problem over a family that `C1_two_ray_catalogue.md` enumerates. It does not make the problem smaller.

Pairs with `H(c,c')` leave through the existing trivial-fiber exit, class "closure of a hyperbolic component". They are not separations by a catalogue entry and must not be recorded as such.

## Computed case: roots

Milnor (*Periodic orbits, external rays and the Mandelbrot set*, arXiv:math/9905169v1, Thms. 1.2, 1.5, Lemma 6.3) puts periodic pairs, their roots and hyperbolic components in bijection. Ray period one is the pair `(0, 1)`, root `1/4`. For a root both sides of the proposition are finite data:

- pair `R` separates the roots of `P` and `Q` iff `R` is neither, and its arc contains exactly one of their arcs;
- the root of `P` lies in the closure of its own component and, when its orbit period `p` is less than its ray period, of exactly one other, of period `p` (Milnor, Lemmas 6.1, 6.2). That other is the narrowest pair of ray period `p` around `P`. *Proof.* The other component `K` has the root of `P` on its boundary, so the arc of `K` contains that of `P`. If a pair `R'` of ray period `p` lay strictly between, the open wake of `R'` would contain the root of `P`, so it would meet `K`. As `K` is connected and misses the boundary of that wake, `K` and its root would lie inside it or on its root, contradicting that the arc of `K` is strictly wider. []

`root_separation` returns `SEPARATED` with a witness, `COMMON_CLOSURE`, `SAME_ROOT`, or `UNRESOLVED` at its period bound. `UNRESOLVED` is not a verdict.

Evidence, over all 1378 pairs of distinct roots of ray period at most six and separating pairs of period at most ten: 1303 are separated, 75 share a closure, none is both and none neither. For ray periods at most five the kernel and the reference agree line for line.

## What stays open

1. `H(c,c')` and the side of a periodic pair are decided here for roots only. Other representatives need side witnesses (`SideWitnessExtraction`) and a closure certificate.
2. The cited theorems need payload instances in the theorem-tag ledger. [F] gives sketches for Lemmas 5.1, 6.1 and 6.2 and refers to other papers for details.
3. No bound is known here for the period of a separating pair, so failure at a bound shows nothing.
