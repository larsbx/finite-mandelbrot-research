# Periodic separation of boxes and nests

A single periodic ray pair can put two closed boxes on opposite strict sides. For a conclusion about fibers, both boxes must also represent subsets of M. The [payload](../kernel/mojo/c1/theorem_tags/periodic_box_payload.mojo) checks those two requirements separately.

C1 and `ResidualClosureNoMissingLinks` remain open. No proof status changes.

## Reading the result

| Output | Meaning |
| --- | --- |
| `different-fibers` | Every represented parameter on the left belongs to M and is in a different fiber from every represented parameter on the right, also in M. |
| `separated` | A strict geometric separation succeeded. At least one input lacks a membership certificate. |
| `unresolved` | The bounded search supplied no strict pair. This gives no evidence for equality, a common closure or a common fiber. |
| `refused` | The period bound or a parsed nest is invalid. Malformed framing is a command error. |

For example, the pair with angles 1/3 and 2/3 separates a short real interval starting at −2 from a small box around zero. Widening the interval by one unit to the left preserves separation but includes an escaping parameter. The result then changes from `different-fibers` to `separated`. The attachment −3/4 is on this separator and cannot supply a strict side for it. It is covered separately by the [common-closure branch](C1_common_closure.md).

## What is replayed

The [adapter](../kernel/mojo/c1/bridge/periodic_box_adapter.mojo) uses the #71 nest format. A finite prefix represents its entire last box. A specified halving tail represents its limit. In both cases the parameter belongs to every prefix box. A witness names one root pair and two independent triples of stage index, strict side and successful trap level. Replay validates both complete inputs, checks the pair and recomputes the two triples with [the box side checker](C1_box_side_certificates.md). The payload also rechecks portrait and landing evidence and the pinned statements.

The producer tries ray periods 2 through the requested bound, at most 7. It skips inputs without a strict coordinate gap and scans each nest from its last stage backward. For a fixed pair, two successful stages on one input must have the same strict label since both contain the represented parameter. The chosen stages need not agree in index or trap level. Replay needs no search bound.

Write U = 2²². A target coordinate x/(4s) rounds down to grid index
`((x + 12*s) * (U // 4)) // s - 3*U`. The upper endpoint uses the negative of the lower rounding of the negated coordinate. Validation gives 1 ≤ s ≤ U and |x| ≤ 12s before negation. The shifted dividend lies between 0 and 6U². Containment is checked again by cross products bounded by 12U². These quantities fit signed 64-bit arithmetic. For each axis use the floor midpoint and the distance to the upper endpoint. If h is the larger distance, the squared distance to any corner is at most 2h², bounded by the square of ⌈3h/2⌉. The existing trap arithmetic limits still apply.

Membership is sufficient in any of three cases.

- For a real interval in [−2,0], each c has the invariant interval [c,−c] because c²+c ≤ −c.
- For c = ±i the critical orbit goes from 0 to c to −1+c to −c and back to −1+c.
- A replayed #71 common-closure witness for one input against itself supplies membership. The two inputs can use different components.

## Proof boundary

[PeriodicBoxes.lean](../proof/c1/lean/PeriodicBoxes.lean) proves containment from the checked inequalities and boundedness of the two elementary critical orbits. The factor four in `scaled` converts orbit coordinates to the cell convention. The proof of `periodic_exit` transports two strict readings to a fiber conclusion given the following inputs.

- `TrapLaw` interprets the finite trap on its whole cover. This depends on the analytic argument and Milnor [M] Theorem 1.2, Lemma 2.7 and the proof of Lemma 2.9 in the box side note.
- The #71 reading and inclusion of closed components in M supply the component case.
- Schleicher [F] Definitions 3.1 and 3.2 give the forward implication for members of M. See the [source conventions](C1_fiber_separator_family.md). This direction needs neither triviality of fibers nor periodic replacement.

The auxiliary `excludes_shared` uses the extra hypothesis that no closed component meets both strict sides. The Lean proofs do not verify the compiled Mojo implementation or derive the analytic imports.

For the converse, `hit_iff` assumes fair enumeration of periodic pairs and eventual extraction of each strict side. Under those assumptions every separating pair eventually yields a report, and every report witnesses separation. With #68's replacement and line reduction hypotheses and evidence excluding a common closure, `no_hit_iff` relates absence of reports **at every budget** to non-separation. In `later_hit` a fair one-pair model can delay its second report past any proposed cutoff. This is a counterexample to inferring a cutoff from the abstract assumptions alone. The fixed grid and finite period range supply no such fairness or extraction guarantee.

## Replay

From the repository root with Lean 4.36.0 and the locked environment, run

```sh
set -e
export LEAN_PATH=$(mktemp -d)
for file in FiberBridges TanDirect CommonClosure ClosureNest PeriodicBoxes
do
  lean -o "$LEAN_PATH/$file.olean" "proof/c1/lean/$file.lean"
done
lean proof/c1/lean/PeriodicBoxAudit.lean
pixi run --locked mojo-smoke
pixi run --locked python -m pytest -q tests/test_C1_periodic_boxes.py
pixi run --locked periodic-boxes 2 1 0 -8388608 -8388607 0 0 1 0 -8 8 -8 8
```

Supply the period bound followed by two [encoded nests](C1_common_closure.md#replay). The example returns `different-fibers 1 2 2 0 1 7 0 2 6`. The first three numbers give the two numerators and ray period n, with denominator 2ⁿ−1. The remaining triples select zero-based stages, side codes (1 inside, 2 outside) and trap levels. The index just past the prefix is valid only for a specified limit.

The [exact comparison](../tests/test_C1_periodic_boxes.py) exhausts stage combinations for 12 × 12 ordered inputs at bounds 2, 3 and 4. It compares the full witness and verdict with the exact reference, using known membership cases. It also exercises 16 invalid inputs. Smoke controls alter stages, levels, orientation and sources.

A regression at the upper bound uses the real intervals [−6550001,−6549998]/U and [−6700001,−6699998]/U. The search is unresolved through period 6. At period 7 the pair 53/127 and 74/127 gives outside at level 26 and inside at level 15. The change in verdict concerns this search. It supplies no lower bound on the period needed by a different method.
