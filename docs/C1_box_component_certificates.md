# C1 box component certificates

Status: finite closure witnesses for squares of parameters inside a hyperbolic component. `SeparatorCatalogueCompleteness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`; no theorem tag or proof status changes. C1 is not proved.

Kernel: the finite checker `kernel/mojo/c1/separator/return_records.mojo` and the adapter `kernel/mojo/c1/bridge/box_component_adapter.mojo`, with reference `reference/python/c1/box_component_reference.py`. [M] and [F] are pinned in [C1 fiber separator family](C1_fiber_separator_family.md). Records `(x, y, r)` are read as closed discs, as in [C1 box side certificates](C1_box_side_certificates.md).

## Statement

Name a hyperbolic component by the periodic ray pair at its root, with `(0, 1)` for the main cardioid. Let `C` be a closed disc of parameters. `box_component(C)` returns such a pair or nothing. Nothing is not a verdict: it does not say that `C` misses a component.

**Theorem (soundness).** If it returns `P`, every parameter in `C` lies in the component of `P`.

## The certificate

1. **Return.** A disc `D_0` and discs `D_(k+1)` containing `z^2 + c` for all `z` in `D_k` and `c` in `C`, such that `D_p` lies in the interior of `D_0` and `D_1, ..., D_(p-1)` are disjoint from `D_0`.
2. **Name.** For `p = 1` the pair is `(0, 1)`. For `p >= 2`, every pair of ray period `p` has a certified side for `C`, and `P` is the innermost one with `C` inside its wake.

The disc `D_0` is centered on a rounded critical orbit after 4096 steps. That choice is a guess, and only the inequalities in 1 and 2 count.

## Proof of soundness

**The step.** If `|z - m| <= r`, then `|z^2 - m^2| <= r (2|m| + r)`. The kernel rounds this and `|m|` up, adds the radius of `C`, and adds two units for the two rounded coordinates.

**Return.** Fix `c` in `C`. The map `f^p` sends `D_0` into its interior, so by the Schwarz lemma it has one fixed point `w` in `D_0`, and `w` is attracting. For `0 < k < p`, `f^k(w)` lies in `D_k`, which misses `D_0`, so `w` has exact period `p`. Hence `c` is in a hyperbolic component of period `p`. The parameters with an attracting cycle of period `p` form an open set whose connected components are these, and `C` is connected, so one component `K` contains `C`.

**Name.** For `p = 1` there is one component. Let `p >= 2` and let `Q` be the pair of `K`, of ray period `p` ([M] Lemma 6.3). By the side table of the fiber separator family, `K` lies in the wake of a pair `R` iff `R = Q` or the arc of `R` contains that of `Q`. That table is stated for the center of `K`, and `K` is connected and misses `R`. So `Q` is among the pairs of ray period `p` with `C` inside, and each other one encloses it. All sides are decided, so `Q` is found and is the innermost. []

## Existence

**Theorem.** Let `c` lie in a hyperbolic component of period `p`. Then every small enough disc around `c` has a certificate, if the unit, the levels and the list of radii may be refined.

*Proof.* Let `w` be a point of the attracting cycle, with multiplier `mu`. For a disc of radius `r` around `w` the radius after `p` steps is at most `r` times the product of the `2|f^k(w)| + r_k`, plus a multiple of the radius of `C`. As `r` and the radius of `C` over `r` tend to zero, the factor tends to `|mu| < 1`. The points of the cycle are distinct, so the discs are disjoint for small `r`. As `c` has an attracting cycle it has no parabolic one, so it is no root. The extraction theorem for box sides then applies to every pair of ray period `p >= 2`. []

Unlike for sides, no parameter of the open component is excepted. A parameter on its boundary never has a certificate.

## The fiber relation for certified squares

**Theorem.** Let every parameter of `C` be in the component of `P`, let `c` be in `C`, and let `x` be in `M`.

1. The closure of the component of `P` is the only hyperbolic closure containing `c`.
2. `c` is on the same side as the center of `P` for every periodic pair, and never on it.
3. `c` has a trivial fiber. So `x != c` is in a different fiber.
4. If `x` is in the component of another pair `Q`, then the pair at one root separates `c` and `x`: that of `Q` if the arc of `P` contains that of `Q`, and that of `P` otherwise.

*Proof.* (1) Components are open and disjoint. (2) A component is connected and misses every ray pair, as its points are neither on parameter rays nor parabolic. (3) is [F] Cor. 5.3. (4) If the arc of `P` contains that of `Q`, then the component of `Q` is in the wake of `Q` and that of `P` is not. Otherwise the component of `P` is in the wake of `P` and that of `Q` is not. As the arc `(0, 1)` contains all others, the pair used is never `(0, 1)`. []

So the closure clause `H(c, c')` of the fiber separator family is decided between two certified squares, and between one and a named root, center or Misiurewicz point: replace the square by the center of `P`. `COMMON_CLOSURE` then leaves open whether the two parameters are equal. If they are not, they are in different fibers.

These fibers were known to be trivial. What is new is a finite certificate that a parameter given by a square belongs to this case.

## Range and arithmetic

Periods are 1 to 7 and `|c| + radius <= 9/4`. Records are dropped when a coordinate exceeds 3 or a radius exceeds 1, so in units of `2^-22` all products are below `2^52`. Components smaller than about `2^-18` are out of reach of the fixed unit. The most real component of period six, near `-1.99638`, is one.

## Evidence

- With squares of half-width `2^-20` around their centers, the 25 components of ray period 2 to 5 get the 25 root pairs, each once.
- At period six, 26 of 27 are named and all names differ. At period seven, with half-width `2^-21`, 45 of 63 are, again all different. The period seven run is not part of the test suite.
- Components of ray period six above, below and on the real axis have pairs in the upper half, in the lower half and symmetric.
- On 300 random squares the return periods 1 and 2 agree with the rational equations of the cardioid and of the disc of radius `1/4` around `-1`.
- Kernel and reference agree line for line, and squares around roots, the tip `-2` and exterior points get no name.

## What stays open

1. Squares that meet the boundary of a component have no return certificate. [C1 squares at the boundary of a component](C1_box_boundary_squares.md) explains the limit of strict return tests. [Common closure](C1_common_closure.md) also treats specified tails by closed inequalities.
2. That note certifies that a square misses the closed components of finitely many periods. All periods at once are open.
3. The proofs are written, not machine-checked, and use theorems of [M] and [F] as imports. The [common-closure payload](C1_common_closure.md) consumes a successful return and name as an explicit hypothesis.
4. Nothing here bears on `ResidualClosureNoMissingLinks`: parameters in hyperbolic components have trivial fibers by [F] Cor. 5.3.
