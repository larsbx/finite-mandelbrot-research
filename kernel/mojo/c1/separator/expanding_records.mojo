# expanding_records.mojo
#
# Finite checker: given 2^p hints, are there 2^p integer records (x, y, r),
# pairwise apart, each of which comes back refined after p square roots taken
# along the orbit of its hint? The hints are untrusted input. It uses the
# records and quadrance inequalities of ray_traps.mojo and names no disc, cycle
# or multiplier. What the records mean for parameters is supplied by
# kernel/mojo/c1/bridge/box_exterior_adapter.mojo and
# docs/C1_box_boundary_squares.md.
#
# Machine integers in units of 2^-22, within the range of return_records.mojo.

from c1.separator.component_roots import MAX_RAY_PERIOD
from c1.separator.ray_traps import UNIT, Bound, ceil_sqrt, pull_back
from c1.separator.return_records import in_range, square_step


def expanding_record(hint: Bound, c: Bound, period: Int) -> Optional[Bound]:
    """A record around the hint that returns refined after `period` square roots along the orbit of the hint."""
    var orbit: List[Bound] = [Bound(hint.x, hint.y, 0)]
    for k in range(period):
        if not in_range(orbit[k]):
            return None
        var next = square_step(orbit[k], c)
        orbit.append(Bound(next.x, next.y, 0))
    for e in range(18, 1, -1):
        var first = Bound(hint.x, hint.y, UNIT >> e)
        var d: Optional[Bound] = first
        for k in range(period - 1, -1, -1):
            if d:
                d = pull_back(d.value(), c, orbit[k])
        if d and d.value().refines(first):
            return first
    return None


def all_expand(hints: List[Bound], c: Bound, period: Int) -> Bool:
    """2^period records, pairwise apart, that all return refined."""
    if period < 1 or period > MAX_RAY_PERIOD or len(hints) != 1 << period:
        return False
    if not in_range(c) or ceil_sqrt(c.x * c.x + c.y * c.y) + c.r > 9 * UNIT // 4:
        return False
    var found = List[Bound]()
    for hint in hints:
        var d = expanding_record(hint, c, period)
        if not d:
            return False
        for e in found:
            if not d.value().apart(e):
                return False
        found.append(d.value())
    return True
