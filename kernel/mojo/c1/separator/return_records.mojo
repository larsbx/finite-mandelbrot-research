# return_records.mojo
#
# Finite checker: does an integer record (x, y, r), squared and translated by c
# a number of times, come back refined? It uses the records and quadrance
# inequalities of ray_traps.mojo and names no disc, cycle or component. What a
# return means for parameters is supplied by
# kernel/mojo/c1/bridge/box_component_adapter.mojo and
# docs/C1_box_component_certificates.md.
#
# Machine integers in units of 2^-22. Records are dropped once a coordinate
# exceeds 3 or a bound exceeds 1, so every product stays below 2^52.

from c1.separator.component_roots import MAX_RAY_PERIOD
from c1.separator.ray_traps import UNIT, Bound, ceil_sqrt

comptime SETTLING_STEPS = 4096


def square_step(d: Bound, c: Bound) -> Bound:
    """A record holding z^2 + q for z in d and q in c."""
    var length = ceil_sqrt(d.x * d.x + d.y * d.y)
    return Bound(
        (d.x * d.x - d.y * d.y) // UNIT + c.x,
        2 * d.x * d.y // UNIT + c.y,
        (d.r * (2 * length + d.r) + UNIT - 1) // UNIT + c.r + 2,
    )


def in_range(d: Bound) -> Bool:
    return abs(d.x) <= 3 * UNIT and abs(d.y) <= 3 * UNIT and 0 <= d.r and d.r <= UNIT


def settled(c: Bound) -> Optional[Bound]:
    """The rounded orbit of zero under the center of c after SETTLING_STEPS steps; None if it leaves the range."""
    var z = Bound(0, 0, 0)
    for _ in range(SETTLING_STEPS):
        var next = square_step(z, c)
        z = Bound(next.x, next.y, 0)
        if not in_range(z):
            return None
    return z


def returns(first: Bound, c: Bound, period: Int) -> Bool:
    """`first` returns refined after `period` steps and is apart from every record in between."""
    if period < 1 or not in_range(first) or not in_range(c):
        return False
    var d = first
    for k in range(1, period + 1):
        d = square_step(d, c)
        if not in_range(d) or (k < period and not d.apart(first)):
            return False
    return d.refines(first)


def return_period(c: Bound) -> Int:
    """The number of steps after which some record returns refined; 0 when none is found."""
    if not in_range(c) or ceil_sqrt(c.x * c.x + c.y * c.y) + c.r > 9 * UNIT // 4:
        return 0
    var z = settled(c)
    if not z:
        return 0
    for period in range(1, MAX_RAY_PERIOD + 1):
        for e in range(2, 16):
            if returns(Bound(z.value().x, z.value().y, UNIT >> e), c, period):
                return period
    return 0
