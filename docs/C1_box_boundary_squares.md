# C1 squares at the boundary of a component

Status: finite witnesses that a square of parameters misses closed hyperbolic components, and the limits of strict interior and exterior tests at a boundary parameter. `SeparatorCatalogueCompleteness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`; no theorem tag or proof status changes. C1 is not proved.

Kernel: the finite checker `kernel/mojo/c1/separator/expanding_records.mojo` and the adapter `kernel/mojo/c1/bridge/box_exterior_adapter.mojo`, with reference `reference/python/c1/box_exterior_reference.py`. [M] and [F] are pinned in [C1 fiber separator family](C1_fiber_separator_family.md). Records `(x, y, r)` are read as closed discs, as in [C1 box side certificates](C1_box_side_certificates.md).

## Answer

For a period `p` and a parameter `c`, exactly one of these holds:

| Case | Finite certificate for small squares around `c` |
|---|---|
| `c` is in a component whose period divides `p` | a return, in [C1 box component certificates](C1_box_component_certificates.md) |
| `c` is in the closure of no such component | `misses_closures`, below |
| `c` is on the boundary of such a component | none exists |

A square containing a boundary parameter cannot certify either strict statement for its entire extent. A [specified continuation](C1_common_closure.md) can give further information about its limit. Shrinking helps unless `c` is itself on the boundary. An undecided square is not a verdict, and it does not show that a boundary is near.

## The certificate

`misses_closures(C, p)` takes `2^p` hints. For each hint it needs a disc `D` centered there and discs `D = D_p, D_(p-1), ..., D_0`, where `D_k` is a square root of `D_(k+1) - C` on the branch of the orbit of the hint, such that `D_0` is in the interior of `D`. The `2^p` discs `D` must be pairwise disjoint.

The hints are untrusted. The reference computes them in floating point, and a wrong hint can only make the check fail.

**Theorem (soundness).** If the check succeeds, no parameter in `C` is in the closure of a hyperbolic component whose period divides `p`.

*Proof.* Fix `c` in `C`. By the square root lemma of the box side note, `D_k` contains a holomorphic branch of the square root of `z - c` for `z` in `D_(k+1)`. So an inverse branch `g` of `f^p` maps `D` into its interior. By the Schwarz lemma `g` has a fixed point `w` in `D` with `|g'(w)| < 1`. It is a fixed point of `f^p`, and it is repelling. The discs are disjoint, so there are `2^p` such points. As `f^p(z) - z` has degree `2^p`, these are all, and every cycle whose period divides `p` is repelling. Let `c` be in the closure of a component of period `d` dividing `p`. Then `c` is a limit of parameters with a fixed point of `f^d` of multiplier below one in modulus. These points are bounded, so `f_c^d` has a fixed point with multiplier at most one in modulus. That is a contradiction. []

**Theorem (existence).** Let `c` be in the closure of no component whose period divides `p`. Then every small enough disc around `c` has a certificate, if the unit and the list of radii may be refined.

*Proof.* Suppose a cycle of exact period `d` dividing `p` is not repelling. If it is attracting, `c` is in a component of period `d`. If it is indifferent, `c` with this cycle is a point of the curve `Per_d / Z_d` of [M] section 5, on which the multiplier is a holomorphic open map. So `c` is a limit of parameters with attracting cycles of period `d`. Both are excluded. So all fixed points of `f^p` are repelling, hence simple, and there are `2^p`. None of their orbits contains zero. Near each one the inverse branch along its orbit contracts, and the root discs of small discs exceed the true images by a factor near one. []

**Corollary (the table).** The first two rows are exclusive, since a component is part of its closure. In the third row `c` has an indifferent cycle of period dividing `p`, so it has no attracting cycle, and neither certificate exists for any square containing `c`. []

A certificate for `p` covers every divisor of `p`. It is also stronger near the boundary: the multipliers of `f^(kp)` are powers of those of `f^p`. At `-3/4 + i/16` the fixed unit is too coarse for `p = 1`, where one fixed point has a multiplier of modulus about `1.002`, and sufficient for `p = 3`.

## Missing one closed component

**Theorem.** Let `K` be the component of the pair `P` and `c` in `M`. Then `c` is outside the closure of `K` iff some periodic ray pair that avoids `c` separates it from the center of `K`.

*Proof.* Let `c` be outside the closure. The center of `K` lies in no other hyperbolic closure, so it shares none with `c`. It has a trivial fiber ([F] Cor. 5.3), so the two are in different fibers, and the proposition of the fiber separator family gives the pair. Conversely, let `R` be such a pair. `K` misses `R`, so its closure lies in the closed side of `R` containing the center, and `c` is strictly on the other side. []

So the closure of `K` is the intersection of `M` with the closed sides that contain `K`, over all periodic pairs. `excluding_pair(C, P)` searches for `R` by certified box sides, up to ray period seven. By the extraction theorem for box sides it succeeds at every such `c` once `R` is within the bound and the precision suffices, unless `c` is a root of the ray period of `R`. Those are decided by name.

## Boundary parameters by name

**Theorem.** Let `c` be on the boundary of the component `K` of `P`, and let `c` not be a root. Then `K` is the only component with `c` in its closure, `c` is on the same side as the center of `K` for every periodic pair and on none, and `c` has a trivial fiber.

*Proof.* Closures of components meet only at roots of satellites ([M] Thm. 6.5). The landing point of a periodic pair is parabolic, hence a root, so `c` is on no pair. The union of `K` and `c` is connected and misses every pair. The last claim is [F] Cor. 5.3. []

So a boundary parameter that is no root behaves like the center of `K` in every comparison. Together with the named roots this settles the fiber relation for each boundary parameter **given as such**, by `P` and an internal angle. A nest of squares does not give it as such: by the table, no finite stage shows that its limit is on the boundary.

## Range and arithmetic

Periods are 1 to 7 and `|c| + radius <= 9/4`. Hints and their orbits have coordinates of at most 3, and discs a radius of at most `1/4`. The products are those of the root step, bounded in the box side note.

## Evidence

- On 250 random squares of half-width `2^-20` the verdicts for `p = 1` and `p = 2` never contradict the rational equations of the cardioid and of the disc of radius `1/4` around `-1`.
- Squares around the tip `-2` and around `i` miss all closed components of each period 1 to 7.
- No square has both kinds of certificate for one period, and squares around the roots `1/4`, `-3/4` and `-5/4` have neither for the periods concerned.
- Dropped, repeated, wrong and out-of-range hints are refused. Kernel and reference agree line for line.

## What stays open

1. Each certificate covers finitely many periods. That a parameter misses the closures of all periods has no finite certificate here.
2. Parameters in no hyperbolic closure are where triviality of the fiber is not given by [F] Cor. 5.3. Certifying that a square misses closures says nothing about their fibers, so nothing here bears on `ResidualClosureNoMissingLinks`.
3. The proofs are written, not machine-checked, and use theorems of [M] and [F] as imports. The [common-closure payload](C1_common_closure.md) is separate from these exclusion tests.
