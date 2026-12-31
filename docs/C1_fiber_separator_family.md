# C1 fiber separator family

Status: matching statement between the computed two-ray catalogue and the classical fiber definition. `SeparatorCatalogueCompleteness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`; no theorem tag or proof status changes. C1 is not proved.

The computed part is `kernel/mojo/c1/separator/representative_separation.mojo`, over `component_roots.mojo`, with reference `reference/python/c1/representative_separation_reference.py`.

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

**Step B: a periodic pair suffices** ([F] Prop. 7.6). Let a preperiodic pair at a Misiurewicz point m separate x and y. By the [Tan direct route](C1_tan_direct.md), a rational pair separates m from x. If it is preperiodic with landing q, take a second rational pair separating m from q. Both are Misiurewicz points. Apply the zero-gap approximation at the one inside this second pair. It gives a periodic pair separating m from q, hence also m from x by unlinking. If the first pair separating m from x was already periodic, keep it. One more application of unlinking to the original line through m shows that the resulting periodic pair separates x and y. []

## Consequence for C1

By [F] Cor. 3.6 local connectivity of `M` is equivalent to triviality of all fibers. With the proposition:

```text
MLC  iff  every two distinct points of M with no common hyperbolic closure
          are separated by some periodic ray pair.
```

The right side is not proved here. This restates the open problem over a family that `C1_two_ray_catalogue.md` enumerates. It does not make the problem smaller.

Pairs with `H(c,c')` leave through the existing trivial-fiber exit, class "closure of a hyperbolic component". They are not separations by a catalogue entry and must not be recorded as such.

## Computed case: roots, centers and Misiurewicz points

Sources: [M] and [R] as pinned in [C1 two-ray separator catalogue](C1_two_ray_catalogue.md), and [F] above.

A *representative* is finite data naming one parameter:

- a **root** or a **center**, named by the periodic ray pair `P` at the root of its component. Periodic pairs, their roots and hyperbolic components are in bijection ([M] Thms. 1.2, 1.5, Lemma 6.3). Ray period one is the pair `(0, 1)`, root `1/4`;
- a **Misiurewicz point**, named by any strictly preperiodic ray `x` landing on it. Two rays name one point iff they are equal or co-landing.

For these both sides of the proposition are finite data.

### Side of a periodic pair

Let `R = (a, b)` be a periodic pair other than `(0, 1)`. Its wake is the side with rays in the open arc `(a, b)`.

| Representative | In the wake of `R` iff | On `R` iff |
| --- | --- | --- |
| Misiurewicz, ray `x` | `a < x < b` | never |
| center of `P` | `R = P`, or the arc of `R` contains that of `P` | never |
| root of `P` | the arc of `R` strictly contains that of `P` | `R = P` |

*Proof.* A Misiurewicz point is not parabolic, so it and its ray miss `R`; the two form a connected set, which lies on the side of its angle. The same argument with a ray of `P` settles the root when `R != P`, since distinct pairs have distinct roots. A component is disjoint from `R` and has its root on its boundary, so for `R != P` center and root are on one side. For `R = P` the component lies in the wake ([M] Lemmas 6.1, 6.2). []

The pair `(0, 1)` has every representative in its wake except its own root, so it never separates.

### Common closure

- A Misiurewicz point is in the closure of no hyperbolic component ([F] Cor. 5.5).
- A center is in the closure of its own component only, since components are open and disjoint.
- The root of `P` lies in the closure of its own component and, when its orbit period `p` is less than its ray period, of exactly one other, of period `p` ([M] Lemmas 6.1, 6.2). That other is the narrowest pair of ray period `p` around `P`. *Proof.* The other component `K` has the root of `P` on its boundary, so the arc of `K` contains that of `P`. If a pair `R'` of ray period `p` lay strictly between, the open wake of `R'` would contain the root of `P`, so it would meet `K`. As `K` is connected and misses the boundary of that wake, `K` and its root would lie inside it or on its root, contradicting that the arc of `K` is strictly wider. []

### The search decides, and when it is bounded

`separation` returns `SAME_POINT`, `COMMON_CLOSURE`, `SEPARATED` with a witness, or `UNRESOLVED` at its period bound. The first is the only one that certifies one fiber; the next two certify different fibers. `UNRESOLVED` is not a verdict.

**Corollary.** For two representatives, the search over all periods terminates.

*Proof.* Every representative has a trivial fiber ([F] Cor. 5.3, Thm. 6.4). If they are distinct with no common closure, the proposition gives a separating periodic pair, of some finite period. []

**Lemma (kneading bound).** Let `x < y` in `(0, 1)` be strictly preperiodic with kneading sequences that differ at entry `n`. Then a periodic pair whose ray period divides `n` separates their Misiurewicz points.

*Proof.* As the angle varies, entry `n` flips exactly at the nonzero angles whose period divides `n` ([R], after Def. 3.8). So an odd number of them lies in `(x, y)`. They come in pairs of equal period ([M] Cor. 5.5), so some pair has exactly one ray in `(x, y)`, hence exactly one of `x`, `y` in its arc. []

Kneading sequences are eventually periodic with preperiod and period bounded by those of the ray ([R] Lemma 4.1), so if they differ, they do so within `max(l, l') + k + k'` entries (Fine-Wilf). This is an explicit bound. Different points can share a kneading sequence, for example the landing points of `x` and `1 - x` when these are not real. For those, and for pairs with a root or center, termination is proved here but no explicit bound is.

### Evidence

- Roots of ray period at most six, bound ten: of 1378 pairs, 1303 are separated, 75 share a closure, none is both and none neither.
- Roots and centers of ray period at most five with Misiurewicz rays of denominator at most thirty, bound ten: all 10731 pairs are decided, and no pair with one point or a common closure is separated.
- The Misiurewicz sides equal a dynamical test that does not use the order of parameter rays: `R` has the point of `x` in its wake iff its two dynamic rays have equal itineraries against `{x/2, (x+1)/2}` ([M] Thm. 1.2 and Lemma 2.8, [R] proof of Lemma 4.1).
- The kernel and the reference agree line for line on 990 pairs.

## What stays open

1. Sides and closures are decided for these countably many representatives only. For a general parameter, given by a box or a nest, sides are certified in [C1 box side certificates](C1_box_side_certificates.md), except at roots of the ray period in question. Closures are certified for squares inside a hyperbolic component in [C1 box component certificates](C1_box_component_certificates.md). The [boundary analysis](C1_box_boundary_squares.md) explains the limits of strict tests. [Common closure](C1_common_closure.md) covers pairs of certified boxes and nests, including specified boundary limits. [Periodic separation](C1_periodic_boxes.md) replays a strict pair for boxes and nests with independent membership evidence for the fiber conclusion.
2. These representatives all have trivial fibers by the cited theorems, so nothing here bears on `ResidualClosureNoMissingLinks`.
3. The full representative comparison has payload instances on this domain ([C1 representative payload instances](C1_representative_payload_instances.md)). [F] only sketches Lemmas 5.1, 6.1 and 6.2; other sources and the steps to apply them are in [C1 second sources for the sketched fiber lemmas](C1_fiber_second_sources.md).
