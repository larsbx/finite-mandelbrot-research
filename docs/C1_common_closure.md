# A common hyperbolic closure for two boxes or nests

A witness consists of one root pair P and a stage index for each input. Its conclusion is that **every** parameter represented by either input belongs to the closure of the component named by P. The two indices may differ. Existence of a common closure leaves equality open.

C1 and `ResidualClosureNoMissingLinks` are open. No ledger status changes. The [fiber convention](C1_fiber_separator_family.md) and source versions are those of #68.

The [periodic separator](C1_periodic_boxes.md) handles the other positive branch. It can use this membership check separately for each input.

## What the checker concludes

| Evidence | Conclusion |
| --- | --- |
| Two successful membership checks for the same P | Common closure H |
| H and a strict coordinate gap between final enclosures | Different fibers by [F] Cor. 5.3 |
| H and overlapping or touching enclosures | H alone |
| Opposite strict sides of a periodic pair | No common closure |
| A certified interior on one side and exclusion of its period on the other | No common closure |
| No witness found | Unresolved |
| Invalid coordinates, tail or nesting | Refusal |

The [adapter](../kernel/mojo/c1/bridge/common_closure_adapter.mojo) searches for positive witnesses with `find_common`. Its two negative checks require their own evidence. Failure to find H never invokes them implicitly. The [payload](../kernel/mojo/c1/theorem_tags/common_closure_payload.mojo) rechecks both inputs, both indices and the exact root pair. It runs the portrait and landing gates for the name and the class-specific gate for the closed component. The separate `different_fibers` method checks the definition import and strict disjointness. Neither input is replaced by a root or center. No ray separator is claimed for a common closure.

For example, the attachment −3/4 lies in both the closed cardioid and the closed period-two component. Against a box near zero it admits the first name. Against a box near −1 it admits the second. Against itself either name proves H, but neither certifies different fibers. Selecting only the first name would lose one of the two comparisons.

## What an input denotes

The [finite records](../kernel/mojo/c1/separator/closure_records.mojo) are closed coordinate intervals. A cell with scale s has denominator 4s. The prefix consists of one or more rectangles on the grid with denominator U = 2²². A single box is a prefix of length one. Coordinates lie in [−3,3]. Equal endpoints are allowed. Adjacent cells must be nested in both coordinates, including their edges. All links are checked even when the witness uses an earlier cell.

A prefix alone denotes every parameter in the last cell. Consequently the certificate applies to every infinite continuation whose parameter lies in the supplied cells. The prefix need not identify a unique limit.

An optional **specified tail** defines an infinite continuation. Its target T is a singleton with denominator 4s, 1 ≤ s ≤ U, inside the last cell B. The subsequent cells are

$$
B_n = T + 2^{-n}(B-T),\qquad n=0,1,\ldots
$$

The extra index after the prefix denotes the intersection of these cells. This is a rule for the input itself. Appending it changes the input and cannot certify that an arbitrary previously given continuation follows the rule. The target remains in every cell. A nonzero coordinate difference from T would grow without bound after multiplication by 2ⁿ, contradicting the fixed bounds of B. The Lean results `target_retained` and `tail_sound` formalize these statements with explicit power-of-two growth. To compare scaled endpoints or prove strict inequality the checker cross-multiplies positive denominators.

## Membership

The first route uses [#69's return and name](C1_box_component_certificates.md). For a grid rectangle, round each midpoint down and take the larger of the two upper half-widths. The resulting square covers the rectangle, including odd lengths. The existing `covering` function encloses that square. A successful return and complete side table give a component of period at most seven. Membership in its interior implies membership in its closure. A missed return says nothing.

Two additional tests include boundary cases without needing a strict return. Write the actual parameter as c = (x + iy)/(4s). For period two check

$$
(x+4s)^2 + y^2 \le s^2 .
$$

The cycle polynomial is z² + z + c + 1. Its two roots have product c + 1 and multiplier 4(c + 1). The strict inequality gives an attracting cycle of period two. At equality take a radial limit of multipliers of modulus less than one, including the degenerate attachment. This names the unique period-two component. For a rectangle take the maximum absolute value of each shifted coordinate over its interval.

For the main cardioid put q = (x − s)² + y². Check

$$
q\bigl(q+4s(x-s)\bigr)\le 4s^2 y^2 .
$$

For an entire rectangle replace q by its upper bound Q from the two absolute maxima, x by its upper endpoint and y² on the right by its minimum, zero if the interval contains zero. If the actual second factor is negative the conclusion follows from q ≥ 0. Otherwise both factors may be bounded above. This distinction is needed for a valid interval argument.

Take a + ib to be a square root of 1 − 4c with a ≥ 0. Write N = a² + b². Substitution into the left side minus the right gives

$$
s^4(N-2a)(N+2a)(N^2+4b^2).
$$

If N > 2a the product is positive. The test therefore implies that the fixed point multiplier 1 − (a + ib) has squared modulus at most one. The parameter formula for multiplier λ is c = λ/2 − λ²/4. Taking λ radially from inside the unit disk gives closed membership at equality. The two polynomial tests are sufficient on rectangles. A successful test need not imply strict interior. A positive-width square straddling an attachment cannot be certified merely from its center.

**Arithmetic.** Range checks precede absolute values, shifts and products on input coordinates. Each numerator has magnitude at most 12U, each endpoint comparison product at most 12U². The quadratic sum is at most 400U². For the quartic, Q ≤ 313U² and the absolute second factor is at most 365U². These fit signed 64-bit arithmetic. The last two products use signed 128-bit operands before multiplication and have magnitude below 2¹⁰⁵. The older return and side routines retain their own range checks.

## Negative evidence and remaining assumptions

- `excludes_common` uses [#67's side checks](C1_box_side_certificates.md). A hyperbolic component avoids the periodic line and its closure lies on a single closed side. Two strictly opposite points cannot share it.
- `excluded_by_period` uses an interior return on the left. Only that component's closure can contain an interior parameter. On the right [#70's expansion test](C1_box_boundary_squares.md) excludes all periods dividing the tested period. The left period must divide it. A mere closed membership cannot replace the interior return here.
- Without a unique anchor, excluding finitely many periods does not suffice. `misses_all` requires coverage of every positive period, possibly by multiples. `finite_gap` gives an abstract countermodel for every cutoff. For two parameters in M, if one lies in no hyperbolic closure, [#68](C1_tan_direct.md) reduces same fiber to absence of any periodic separator under its existing hypotheses. This is `outside_relation`. No finite failed search supplies the universal premise or the conclusion.

[CommonClosure.lean](../proof/c1/lean/CommonClosure.lean) verifies the interval bounds, multiplier algebra, conditional membership, joint replay and distinctness. [ClosureNest.lean](../proof/c1/lean/ClosureNest.lean) verifies containment, the specified continuation and the exclusion arguments. The real or complex interpretation of the coordinates, square-root existence, identification of multiplier regions with closed components, return and side soundness, expansion soundness and [F] Cor. 5.3 remain external. The Lean statements operate on mathematical values. The translation from compiled Mojo and machine operations is tested separately. There is no general boundary recognizer, unbounded search guarantee or proof that all fibers are trivial.

## Replay

Use Lean 4.36.0 and the locked Mojo environment from the repository root.

```sh
set -e
export LEAN_PATH=$(mktemp -d)
for file in FiberBridges TanDirect CommonClosure ClosureNest
do
  lean -o "$LEAN_PATH/$file.olean" "proof/c1/lean/$file.lean"
done
lean proof/c1/lean/ClosureAudit.lean
pixi run --locked mojo-smoke
pixi run --locked python -m pytest -q tests/test_C1_common_closure.py
pixi run --locked common-closures 1 0 -16 16 -16 16 1 1 -4194304 0 -1048576 1048576 -3 0 1
```

Each input starts with the cell count and a flag 0 or 1 for the specified tail. Supply each grid cell as four integers in the order lower x, upper x, lower y, upper y. With flag 1 append the two target numerators and s. The example returns `0 1 1 0 1 1`. The first three fields identify the main component. The next two select the first box and the second input's limit, using zero-based indices. The last field certifies different fibers. A zero there leaves equality undecided. The command reports only positive certificates, refusals and unresolved cases.

The [exact oracle](../tests/test_C1_common_closure.py) checks 1,710 limit comparisons, 504 rectangle comparisons and 26 targeted cases. The rectangle tests require admission where the interval bounds suffice and reject any result contradicted by a corner. They allow the return test to settle additional cases. The smoke suite separately exercises negative witnesses, dropped and repeated hints, index substitution, stale sources and touching boxes.
