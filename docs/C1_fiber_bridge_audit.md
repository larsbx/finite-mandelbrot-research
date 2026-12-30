# Can the Misiurewicz fiber proof be shortened?

Yes for an individual Misiurewicz parameter. Tan's shrinking **closed** pieces and their rational sides already give a separating line for every other parameter. Periodic separation takes an additional step. The audit below concerns degree two at [#65](https://github.com/larsbx/finite-mandelbrot-research/pull/65), merge `88cba847fc683dc519223081909f40b2fccfbdc2`.

**C1 and `ResidualClosureNoMissingLinks` remain open.** The [Lean module](../proof/c1/lean/FiberBridges.lean) checks implications with explicit hypotheses. Only the existing Mojo kernel has acceptance authority. No tag, dependency record, payload flag, cap or generated ledger changes here.

## What was checked against the sources

The SHA-256 of each downloaded file matched its constant in [the payload module](../kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo). The links identify the copies checked. The exact digests are also in the [original note](C1_fiber_second_sources.md), [fiber convention](C1_fiber_separator_family.md) and [catalogue](C1_two_ray_catalogue.md).

| PDF | Relevant statements and qualifications |
|---|---|
| [T, Tan Lei 1992](https://www.numdam.org/item/AIF_1992__42_4_707_0.pdf) | pp. 710–720, Lemmas 2.2–2.4, Cor. 2.5, Lemma 2.6, (5)–(10) give the tree and cuts. Lemma 2.8 gives bijections on the retained angles. Lemmas 2.10–2.12, pp. 724–725, concern rational accesses, transfer and side. Lemma 2.15 and the following definition on p. 728 identify the closed pieces. Thm. 2.18, pp. 733–734, gives shrinkage. |
| [P, Tan Lei, 27-page preprint](https://math.univ-angers.fr/~tanlei/papers/root.pdf) | Prop. 2.2 gives continuous solutions. Lemmas 3.4–3.6 and the one-sided limits on pp. 9–13 concern primitive roots other than 1/4. The printed chapter numbering was not used. |
| [F, Schleicher v1](https://arxiv.org/pdf/math/9902155v1) | Defs. 3.1–3.2 require avoidance of both points. Lemma 5.1 asks for rational pairs. Lemma 6.1 concerns **dynamic** pairs. Lemma 6.2 includes periodic **parameter** pairs. Thm. 6.4 uses the first periodic point. Prop. 7.6 additionally needs periodic replacement. |
| [R, Schleicher v2](https://arxiv.org/pdf/math/9711213v2) | Thm. 1.1(1)–(4) distinguishes the rational landing types. Lemma 4.1 and its proof describe ray counts and itineraries. |
| [M, Milnor v1](https://arxiv.org/pdf/math/9905169v1) | Thms. 1.1–1.2 give the closed-sector criterion and parameter transfer. Lemmas 2.6–2.7 concern shortest arcs and valence. In the primitive case 2.7 gives **at most** two rays. Existence of the two in this application uses P 3.4. |

These are imported mathematical results. The audit checks their statements and the uses below. It does not certify the underlying Douady–Hubbard, Lavaurs, Wittner or Shishikura arguments. In particular the kernel's sketch flag tests source coverage. It cannot validate an application of a theorem.

## A. Pulling a cut back around the cycle

Let O be the forward critical orbit including the critical point and c its critical value. In T, the tree contains the critical point as well as the postcritical orbit. The shrinking star at the first periodic point a eventually misses every other point of O by finiteness. The boundary landings eventually reach the cycle of the periodic point x₀ of T 2.3. By (5), x₀ is outside the positive orbit of c, and strict preperiodicity gives x₀ ≠ c. Two intersecting periodic cycles coincide. Hence this cycle cannot meet the critical grand orbit.

For an intermediate closed region W with W ∩ O = {z}, we have c ∉ W because z is periodic. For a lift V through y with f(y) = z, every orbit point in V maps to z by forward invariance. Injectivity on V forces it to be y. This is the induction in `stepA`, which also propagates exclusion of the grand orbit at each lifted landing. Take the backward cycle for p−i steps to reach aᵢ.

**Geometric obligation.** Exclusion of c alone would not justify a global square root on an arbitrary domain winding around c. Here the cuts are disjoint proper lines with a common retained region. The excluded side containing c provides a simple slit from c to infinity disjoint from the finite-plane closure. Choose the inverse square root of w−c on the slit plane through y. It extends across the finite boundary. Properness of the polynomial prevents another finite boundary limit at infinity. Both rays at each boundary point lift together, with rational half-addresses, and injectivity preserves the k pairs. The hypothesis `Lift` isolates this argument. The conventional meaning of `cell` includes that the cuts separate the retained region from the excluded sides. Lean does not construct the slit, rays or initial star.

## B. The gap containing zero

Use the finite set A of dynamic accesses at c, equal to the **rational** parameter accesses by T 2.10. Equality with all parameter accesses at this stage would need more input. F Cor. 6.3 should not be used to prove its own prerequisite.

The folding argument in #65 can be bypassed. For each sufficiently small U in T 2.3 take its periodic non-endpoint x₀ with two accesses a < b and the orbit exclusion (6). T 2.11 gives parameter co-landing. T 2.12 identifies the side containing c with the interval (a,b) at infinity. A rational ray at c cannot cross that pair or share its landing, since the landing types differ by R 1.1. Therefore a < min A ≤ max A < b. This also covers a single access.

For any L < min A and R > max A in the zero-cut chart, the image of the compact complement of (L,R) under the continuous **dynamic** landing map misses c (T p. 710). Choose U disjoint from that image. Both endpoints now lie in (L,R). This is the input `Avoids` to `stepB`. Taking the outer margins smaller than ε gives `wrapGap`. No parameter landing map continuity is assumed.

## C. Internal gaps

T (8)–(10) and 2.8 concern the retained **closed** intervals. Put D = 2^(ℓ+nkp). Width at least 1/D would retain the left endpoint and its translate by 1/D, contradicting injectivity modulo one. The strict inequality is `rate`. All k rational accesses lie inside the retained set. For k > 1 choose the width also below their minimum circular spacing. The k intervals then contain exactly one each. This avoids assuming alternation without proof.

Between consecutive accesses l < r the removed interval has endpoints s,t with s−l < ε and r−t < ε. The landing of this internal pair is a different Misiurewicz parameter by T 2.15 and its proof. Unlinking with the pair l,r puts **every rational** access of that landing inside (l,r). Write u,v for its extremes. Step B there, with outer bounds l,r, gives

    l < a < u ≤ s < t ≤ v < b < r.

Thus even the closed core [l+ε,r−ε] lies strictly inside (a,b) when nonempty. This is `stepC`. Strict bounds let both ends of the core count while excluding both separator rays. Lean uses rational test angles and tolerances. The real-angle version follows on paper by choosing a smaller positive rational tolerance and applying the same endpoint inequalities. It does not follow from testing a grid.

## D. Primitive roots

**Original route, conditional.** Given a repelling two-ray orbit meeting an arbitrarily short terminal tree arc, order the eligible orbit points by distance **along the arc**, with rank zero nearest z₀. The critical-value side at the nearest w contains no other orbit point if the tree on that side consists only of the remaining terminal segment and the arm into the critical-value Fatou component. A repelling orbit cannot enter that component or contain z₀. The bounding open rays miss the filled Julia set, so the **closed** sector meets the orbit only at w. Apply M 1.1 directly and then M 1.2. The shortest-arc contradiction in #65 is unnecessary. The sector contains z₀ and its two rays by disjointness and the path to the critical value. Its nonzero angle interval therefore strictly brackets the two primitive accesses. Compact avoidance as in B gives convergence, and recursive tightening gives a monotone subsequence. See `nearest` and `stepD`.

There is a qualification on the supply of these arcs. P p. 10 excludes basin points and then uses a preimage of 0 on the same segment. Read literally as the entire attracting basin this is incompatible, since 0 and its preimages are attracted to that orbit. F p. 16 uses **periodic Fatou components** in its related center argument. That narrower reading avoids this objection but does not itself prove the parabolic tree construction. `TerminalArc` keeps existence, two-ray access, bracketing and the tree intersection explicit. The original dynamical construction is not independently discharged.

**Alternative using the stated lemmas.** In P 3.5 the inverse iterates are prerepelling. They need not all be periodic. P 2.2 gives continuity at the joining parameter, and the two one-sided limits of the lifted log paths on p. 12 together with 3.6 give a common landing after a fixed index shift. Hence there are arbitrarily tight *rational* outer pairs as in F 5.1. This uses the conclusions of P as imports, including its analytic machinery.

Choose such a pair s,t inside any requested collar. Choose a tighter pair a,b whose left endpoint avoids the finite rational access set of the first landing. This is possible by `fresh`. If the new pair is periodic, it suffices. Otherwise its landing is Misiurewicz. Unlinking places all its rational accesses between s and t. Step B there surrounds the entire access set strictly inside (s,t), hence brackets the original primitive angles. This is `nestedD`. It avoids a new parabolic tree hypothesis when one accepts P's rational approximation. It is not an independent proof of P or a route free of parabolic implosion.

## What the direct route removes

T 2.18 is a shrinking-neighborhood theorem. The fiber conclusion needs the following adapter.

1. By T 2.15 and (20), the closed parameter piece on M is the intersection of the closed sides retaining m. Indeed the disjoint proper ray pairs bound the common region, so each other complementary region is cut away by a boundary pair. The equipotential excludes no point of M because its potential is zero there.
2. For x ≠ m choose a neighborhood excluding x. T 2.18 puts a closed piece inside it. Failure of closed-side membership gives a **strictly opposite** side for some rational cut. Its landing cannot be x or m. The definitions in F now give a singleton fiber. This is `outside`, `direct` and `singleton`. Local connectivity alone would not supply these cuts.
3. For periodic separation of m from x, use the one successful cut. If already periodic, keep it. For a surrounding preperiodic cut shrink it using B at m. For an internal cut expand it using B at its landing, staying in the gap of m as in C. Strict nesting transports x on the opposite side without giving x an angle. The theorem `promote` assumes the indicated side and nesting laws. The uniform rate in C is unnecessary for this pointwise application.
4. To replace a preperiodic separator of two other points, take m to be its landing. A periodic separator of m from the first point also separates the two points. The old line lies on the m-side of the new one. The opposite side together with its boundary is connected and disjoint from the old line, so cannot contain the second point. This last planar argument and the component-line reduction remain external.

Consequently A is unnecessary in this route to F 6.4 and 7.6. B and the nesting argument still matter for periodic replacement. D is optional for F 5.1. The common-hyperbolic-closure clause in the [separator family](C1_fiber_separator_family.md) remains essential. The original #66 review left both payloads unchanged. The [subsequent implementation](C1_tan_direct.md) binds T 2.15 and 2.18 together. It also proves the transfer implication from unlinking in Lean and uses a second cut to avoid assuming the internal gap location in the general replacement argument.

## Reproduction and finite scope

Run from the checkout with Lean 4.36.0 and the locked pixi environment.

```sh
out=$(mktemp -d)
lean -o "$out/FiberBridges.olean" proof/c1/lean/FiberBridges.lean
LEAN_PATH="$out" lean proof/c1/lean/Audit.lean
pixi run --locked python -m pytest -q tests/test_C1_fiber_bridges.py tests/test_C1_fiber_second_sources.py
```

The [tests](../tests/test_C1_fiber_bridges.py) enumerate four-state maps and subsets, including noninjective failures. They check exact dyadic endpoint collisions, closed-side tables up to four cuts, and three auxiliary enlargements and three nested-root examples. With tail plus ray period at most seven, grouping strictly preperiodic addresses of each type by the reference predicate yields 408 classes and 35 internal gaps. Among periodic pairs of ray period at most ten, all wrap gaps have margins below 1/24 and all internal gaps below 1/1024. All 35 two-cycle primitive targets of periods two through six have outer margins below 1/64.

The portrait predicate accepts all 982 Lavaurs candidates in the uncapped arithmetic calculation. Of these, 432 exceed the denominator limit 512 and the bounded predicate refuses them. The representative payload has a separate period limit of seven. These are finite checks of order and combinatorics. They neither realize the analytic hypotheses nor produce a separator for arbitrary boundary inputs.
