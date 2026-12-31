# C1 box side certificates

Status: finite side witnesses for parameters given by small squares. `SeparatorCatalogueCompleteness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`; no theorem tag or proof status changes. C1 is not proved.

Kernel: the finite checker `kernel/mojo/c1/separator/ray_traps.mojo` and the adapter `kernel/mojo/c1/bridge/box_side_adapter.mojo`, with reference `reference/python/c1/box_side_reference.py`. [M] is Milnor's paper as pinned in [C1 two-ray separator catalogue](C1_two_ray_catalogue.md).

## Statement

Let `R = (a, b)` be a periodic ray pair of ray period `n >= 2` with open wake `W`, and `C` a closed disc of parameters. `box_side(R, C)` returns `INSIDE`, `OUTSIDE` or `UNRESOLVED`.

**Theorem (soundness).** If it returns `INSIDE`, then `C` lies in `W`. If it returns `OUTSIDE`, then `C` is disjoint from `W`, from both rays of `R` and from its root.

So two squares with opposite verdicts for one pair are separated by it, for every choice of a parameter in each. If both parameters are in `M`, they are in different fibers. `UNRESOLVED` is not a verdict.

The parameters in `C` need not be in `M`, and nothing is assumed about where `C` meets `M`.

## Layers

The finite checker handles integer records `(x, y, r)`, their square roots and quadrance inequalities. It returns `COMMON_TRAP`, `TRAPS_APART` or `UNDECIDED`, and names no disc, wake or landing point. The adapter supplies the reading:

| Finite | Reading |
|---|---|
| record `(x, y, r)` | closed disc with center `(x, y)` and radius `r` |
| `d.refines(e)`: `r_e > r_d` and quadrance of centers `< (r_e - r_d)^2` | `d` lies in the interior of `e` |
| `d.apart(e)`: quadrance of centers `> (r_d + r_e)^2` | the discs are disjoint |
| `COMMON_TRAP`, `TRAPS_APART` | `INSIDE`, `OUTSIDE`, by the soundness theorem |

The rest of this note uses the readings.

## The certificate

Write `f(z) = z^2 + c`, and `a_k = 2^k a` modulo one for `k` modulo `n`. All discs have centers and radii in units of `2^-22`, and every inequality below is checked in integers.

1. **Angles.** Discs of radius 32 units around numbers `z_k`, such that a square root of the disc at `k + 1` lies inside the disc at `k`, and each disc is in the upper or lower half-plane according to the binary digit `k` of `a`.
2. **Outermost level.** For each `k`, 32 discs that cover the part of the dynamic ray `a_k` with `16 <= |phi| <= 256`, where `phi` is the Boettcher coordinate.
3. **Next level.** The discs of level `m + 1` at `k` are square roots of `D - C`, for `D` a disc of level `m` at `k + 1`. The branch is taken from the outside inward: the chosen disc is accepted only if the negative one is disjoint from its outer neighbour.
4. **Trap.** Discs `T_0, ..., T_(n-1)`, where `T_k` is a square root of `T_(k+1) - C` for `0 < k < n`, with `T_n = T_0`, and a square root `S` of `T_1 - C` lies in the interior of `T_0` while `-S` misses `T_0`. At some level all discs at `k` are inside `T_k`, for every `k`.

`INSIDE`: one trap holds a level of both rays. `OUTSIDE`: the two rays have traps with disjoint first discs.

## Proof of soundness

**Square roots.** Let `s` have `|s| > r >= 0` and let `m` satisfy `|s^2 - m| <= r (2|s| - r)`. Then exactly one square root of `m` is within `r` of `s`, and the other is within `r` of `-s`. *Proof.* Let `t`, `-t` be the roots, `x = |t - s|`, `y = |t + s|`. Then `x y = |m - s^2|` and `x + y >= 2|s|`. If both exceeded `r`, then `x y > r (2|s| - r)`. The two discs are disjoint because `r < |s|`. []

The kernel takes `r` with `(L - r)^2 <= L^2 - e`, where `L <= |s|` and `e` bounds `|s^2 - m|` for all `m` in question. That gives `e <= r (2L - r) <= r (2|s| - r)`. The disc misses zero.

**Step 1.** The square root step maps the disc at `k` into its interior after `n` steps, so by contraction there is one cycle `z_(k+1) = z_k^2` with `z_k` in the discs. It is nonzero, so it lies on the unit circle and `z_k` has a period dividing `n` under squaring. An angle with `2^n - 1` as denominator is determined by its `n` binary digits, and digit `k` is zero iff `z_k` is in the upper half-plane. So `z_k = exp(2 pi i a_k)`.

**Step 2.** Every `c` in `C` has `|c| <= 9/4`, which is checked. For `|z| >= 8` the orbit of `z` does not decrease in modulus, and

```text
log(phi(z)/z) = sum_(k>=0) 2^-(k+1) log(1 + c/f^k(z)^2),   so   |log(phi(z)/z)| <= 2|c|/|z|^2,
```

as `|log(1+u)| <= 2|u|` for `|u| <= 1/2`. This is at most `9/128`, so `|phi| < 9` on `|z| = 8`, and by the maximum principle for the escape rate `|phi(z)| >= 16` forces `|z| > 8`, hence `|z| >= 16 e^(-9/128) > 14`. Then `|log(phi(z)/z)| <= 4.5/196`, so `|z/phi(z) - 1| < 1/40`. The critical point has escape rate below `log 9`, so the ray is defined for `|phi| >= 16`. A disc for `rho <= |phi| <= rho'` is centered near `(rho + rho')/2 z_k`, with radius `(rho' - rho)/2 + rho'/40` plus the errors of `z_k` and of rounding.

**Step 3.** `f` maps the part of ray `a_k` at one level onto the part of ray `a_(k+1)` one level further out. By induction, the latter is in discs `D` for which `D - C` misses zero, so the ray lifts along the square root and does not meet the critical point. Each piece of the lift is connected, so it is in one of the two root discs. It shares an endpoint with the next outer piece, and the check excludes the negative disc. The levels fit together because the outermost radii run from `16` to `16^2`.

**Step 4.** Suppose level `m` at `k` is in `T_k` for all `k`. Level `m + 1` at `k` is a connected preimage of a set in `T_(k+1)`, so it is in one of the two root discs of `T_(k+1) - C`. It shares an endpoint with level `m` at `k`, which is in `T_k`. The negative root disc misses `T_k`: for `k > 0` because `T_k` is a root disc, for `k = 0` by the check on `-S`. So level `m + 1` is in `T_k` as well. The inverse branch of `f^n` along the traps maps `T_0` into its interior. Its iterates contract to one fixed point `w`, which is a repelling point of `f^n`, and the ray `a` lands at `w`.

**Conclusion.** This holds for each `c` in `C`.

*Outside.* The rays `a` and `b` land at different repelling points. If `c` were in `W` or the root, they would land together ([M] Thm. 1.2). If `c` were on one of the two parameter rays, the dynamic ray of that angle would not land ([M] proof of Lemma 2.9).

*Inside.* Both rays land at one repelling point. Let `P` be the portrait with characteristic arc `(a, b)` and `P'` the actual portrait of the orbit. It suffices that `P = P'`, by [M] Thm. 1.2. Let `A`, `A'` be their classes containing `a` and `b`. If both have valence two, `A = A' = {a, b}`. Otherwise one has valence `v >= 3`; say it is `P'` with orbit period `p'`, the other case being the same with the roles exchanged. By [M] Lemma 2.7 the map `g`, doubling iterated `p'` times, permutes `A'` transitively, and it preserves its cyclic order, so it acts as a rotation. Write `b = g^j(a)`. As `g^j` maps the class `A` to the class of `b`, which is `A`, the orbit `G` of `a` under `g^j` is in `A`. If `g(A) = A`, then `A` contains `A'`. If not, `G` and `g(G)` are distinct orbits of one power of a rotation, each with at least two points, so they are linked, although they lie in two different classes of `P`. That is excluded for a portrait. So `A` contains `A'`, and they are equal since nontrivial portraits are maximal ([M], remark after Thm. 1.2). []

## When a certificate exists

The kernel fixes the unit, the outermost radius, the number of discs per level, the number of levels and the list of trap radii. The next statement is about the same procedure with these allowed to be refined.

**Theorem (extraction).** Let `c` be in `M` and `R` a periodic pair of ray period `n >= 2`. If `c` is not the root of a component of ray period `n`, then every small enough disc around `c` has a certificate for `R`, and its verdict is the side of `c`.

*Proof.* As `c` is in `M`, all rays `a_k`, `b_k` land, at repelling or parabolic points. A parabolic landing point of a ray of period `n` would make `c` the root of a component of ray period `n` ([M] Thm. 1.2, Cor. 5.4), so all are repelling. No ray meets the critical point, and no landing point is `0` or `c`: if the periodic point `c` were repelling, its cycle would contain the only preimage `0` of `c`, and the orbit would be superattracting. So the rays with their landing points have a positive distance from `0` and `c`. With fine enough discs at the outermost level and a small enough unit and disc `C`, the discs of any fixed number of levels are as small as desired and all branch checks succeed. Near a repelling cycle the inverse branch contracts, and the root discs of small discs exceed the true images only by a factor near one. So a small enough trap exists, and a deep enough level is inside it. If the landing points of `a` and `b` agree, one trap holds both rays. If not, small traps are disjoint. The verdict is right by soundness. []

**Corollary.** Let `c`, `c'` in `M` be in different fibers and in no common closure of a hyperbolic component. By [C1 fiber separator family](C1_fiber_separator_family.md) a periodic pair `R` avoiding both separates them. Unless `c` or `c'` is the root of a component with the ray period of `R`, small enough squares around `c` and `c'` have opposite certificates for `R`.

This is `SideWitnessExtraction` for nests of squares, outside countably many parameters. For each ray period the exceptions are finitely many roots, whose sides are decided by name in that note. The corollary starts from different fibers. It gives no reason for two parameters to be in different fibers.

## Range and arithmetic

Ray periods are 2 to 7, `|c| + radius <= 9/4`, and at most 240 levels. In units, a center at the outermost level has modulus below `2^30.1`, so the squared modulus in the root step is below `2^60.3`. The residual of a root is below `2^29`, so its squared modulus is below `2^59`. All other products are smaller. Everything fits a signed 64-bit integer, and a test measures the first two.

## Evidence

- Kernel and reference agree line for line on 900 verdicts with their levels: 12 squares at three sizes against all 25 pairs of ray period 2 to 5. 880 are decided. The others are at the largest sizes or near a root of the same ray period.
- For seven parameters with known ray data, the verdicts equal the order of parameter rays. Three of them are real centers located by an exact sign change.
- All pairs of ray period 6 and 7 are decided correctly at `-2`.
- Random squares respect nesting of wakes, complex conjugation and passage to smaller squares.
- A square around `-3/4` is never decided for `(1/3, 2/3)`.

## What stays open

1. The closure clause is decided for squares inside a hyperbolic component ([C1 box component certificates](C1_box_component_certificates.md)), and refuted for squares outside the closures of given periods ([C1 squares at the boundary of a component](C1_box_boundary_squares.md)). A box straddling a boundary cannot establish membership from its center.
2. The proofs above are written, not machine-checked, and use the theorems of [M] as imports.
3. The [common-closure payload](C1_common_closure.md) covers a separate branch. The [periodic payload](C1_periodic_boxes.md) checks two strict sides and requires independent membership in M for a fiber conclusion. General extraction remains open. [C1 square payload instances](C1_square_payload_instances.md) adds the case of a square against a parameter named by ray data.
4. Nothing here bears on `ResidualClosureNoMissingLinks`.
