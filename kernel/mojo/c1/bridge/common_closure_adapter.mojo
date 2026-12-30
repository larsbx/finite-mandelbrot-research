# Every positive witness applies to all choices in the indicated boxes,
# or to the intersection of the specified nest. See docs/C1_common_closure.md.

from c1.bridge.box_component_adapter import box_component
from c1.bridge.box_exterior_adapter import misses_closures
from c1.bridge.box_side_adapter import boxes_separated, covering
from c1.separator.closure_records import BoxNest, Cell
from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair
from c1.separator.ray_traps import UNIT, Bound


def _cover(b: Cell) -> Bound:
    # Validated grid cell only. Rounding both midpoints down is conservative
    # because the upper half-width is used in both coordinates.
    var x = (b.xl + b.xh) // 2
    var y = (b.yl + b.yh) // 2
    return covering(x, y, max(b.xh - x, b.yh - y))


def _interior(b: Cell) -> Optional[RootPair]:
    if not b.valid() or b.s != UNIT // 4:
        return None
    return box_component(_cover(b))


def _member(b: Cell, p: RootPair) -> Bool:
    if p.period == 1 and b.quartic():
        return True
    if p.period == 2 and b.quadratic():
        return True
    var name = _interior(b)
    return name and name.value() == p


struct ClosureWitness(ImplicitlyCopyable):
    """A shared component name and two independent indices. No assertion of inequality."""
    var pair: RootPair
    var left: Int
    var right: Int

    def __init__(out self, pair: RootPair, left: Int, right: Int):
        self.pair = pair
        self.left = left
        self.right = right

    def replays(self, a: BoxNest, b: BoxNest) -> Bool:
        if not self.pair.valid():
            return False
        var x = a.stage(self.left)
        var y = b.stage(self.right)
        return x and y and _member(x.value(), self.pair) and _member(y.value(), self.pair)


def _names(b: Cell) -> List[RootPair]:
    var names = List[RootPair]()
    # At the satellite attachment both tests succeed. Keep both.
    if b.quartic():
        names.append(RootPair(0, 1, 1))
    if b.quadratic():
        names.append(RootPair(1, 2, 2))
    if len(names) == 0:
        var p = _interior(b)
        if p:
            names.append(p.value())
    return names^


def find_common(a: BoxNest, b: BoxNest) -> Optional[ClosureWitness]:
    """None means no certificate. A failure to name a cell has no negative meaning."""
    if not a.valid() or not b.valid():
        return None
    var tried = List[RootPair]()
    for i in range(a.count() - 1, -1, -1):
        for p in _names(a.stage(i).value()):
            if p in tried:
                continue
            tried.append(p)
            for j in range(b.count() - 1, -1, -1):
                if _member(b.stage(j).value(), p):
                    return ClosureWitness(p, i, j)
    return None


def strictly_apart(a: BoxNest, b: BoxNest) -> Bool:
    var x = a.last()
    var y = b.last()
    return x and y and x.value().apart(y.value())


def excludes_common(a: BoxNest, b: BoxNest, i: Int, j: Int, r: RootPair) -> Bool:
    """Opposite open sides exclude every shared closure, even without interior names."""
    var x = a.stage(i)
    var y = b.stage(j)
    if not x or not y or x.value().s != UNIT // 4 or y.value().s != UNIT // 4:
        return False
    return r.valid() and r.period > 1 and boxes_separated(r, _cover(x.value()), _cover(y.value()))


def excluded_by_period(
    a: BoxNest, b: BoxNest, i: Int, j: Int, period: Int, hints: List[Bound],
) -> Bool:
    """A return names the ONLY possible closure on the left. Check exclusion on the right."""
    var x = a.stage(i)
    var y = b.stage(j)
    if not x or not y or y.value().s != UNIT // 4 or period < 1 or period > MAX_RAY_PERIOD:
        return False
    var anchor = _interior(x.value())
    if not anchor or period % anchor.value().period != 0:
        return False
    for h in hints:
        if h.r != 0 or not (-3 * UNIT <= h.x <= 3 * UNIT and -3 * UNIT <= h.y <= 3 * UNIT):
            return False
    return misses_closures(hints, _cover(y.value()), period)
