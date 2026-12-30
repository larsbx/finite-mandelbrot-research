# A strict separation of two complete input sets. Membership in M is
# checked separately. See docs/C1_periodic_boxes.md.

from c1.bridge.box_side_adapter import INSIDE_WAKE, OUTSIDE_WAKE, box_side
from c1.bridge.common_closure_adapter import _cover, strictly_apart
from c1.separator.closure_records import BoxNest, Cell
from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair, root_pairs
from c1.separator.ray_traps import UNIT


def _floor_grid(x: Int, s: Int) -> Int:
    # x/(4*s) in units of 1/UNIT. Shift by three so division is nonnegative.
    return ((x + 12*s) * (UNIT // 4)) // s - 3*UNIT


def grid_enclosure(b: Cell) -> Optional[Cell]:
    """Round both axes outward and verify containment by exact cross products."""
    if not b.valid():
        return None
    if b.s == UNIT // 4:
        return b
    var g = Cell(
        _floor_grid(b.xl, b.s), -_floor_grid(-b.xh, b.s),
        _floor_grid(b.yl, b.s), -_floor_grid(-b.yh, b.s),
    )
    if not b.within(g):
        return None
    return g


struct SideRecord(ImplicitlyCopyable):
    var index: Int
    var side: Int
    var level: Int

    def __init__(out self, index: Int, side: Int, level: Int):
        self.index = index
        self.side = side
        self.level = level

    def replays(self, n: BoxNest, p: RootPair) -> Bool:
        var b = n.stage(self.index)
        if not b or not p.valid() or p.period < 2 or (self.side != INSIDE_WAKE and self.side != OUTSIDE_WAKE):
            return False
        var g = grid_enclosure(b.value())
        if not g:
            return False
        var hit = box_side(p, _cover(g.value()))
        return hit.side == self.side and hit.level == self.level


struct PeriodicBoxWitness(ImplicitlyCopyable):
    var pair: RootPair
    var left: SideRecord
    var right: SideRecord

    def __init__(out self, pair: RootPair, left: SideRecord, right: SideRecord):
        self.pair = pair
        self.left = left
        self.right = right

    def replays(self, a: BoxNest, b: BoxNest) -> Bool:
        return (
            self.left.side != self.right.side and self.left.replays(a, self.pair) and
            self.right.replays(b, self.pair)
        )


def _choose(n: BoxNest, p: RootPair) -> Optional[SideRecord]:
    # Caller validates the entire prefix and the tail first. A second
    # certified stage of the same nest cannot reverse a strict side.
    for i in range(n.count() - 1, -1, -1):
        var cell = n.target.value() if i == len(n.cells) else n.cells[i]
        var g = grid_enclosure(cell)
        if g:
            var hit = box_side(p, _cover(g.value()))
            if hit.side == INSIDE_WAKE or hit.side == OUTSIDE_WAKE:
                return SideRecord(i, hit.side, hit.level)
    return None


def try_pair(a: BoxNest, b: BoxNest, p: RootPair) -> Optional[PeriodicBoxWitness]:
    if p.period < 2 or not p.valid() or not strictly_apart(a, b):
        return None
    var x = _choose(a, p)
    if not x:
        return None
    var y = _choose(b, p)
    if not y or x.value().side == y.value().side:
        return None
    return PeriodicBoxWitness(p, x.value(), y.value())


def find_periodic(a: BoxNest, b: BoxNest, bound: Int) -> Optional[PeriodicBoxWitness]:
    """Search is only a producer. Replay a returned witness without the bound."""
    if bound < 2 or bound > MAX_RAY_PERIOD or not strictly_apart(a, b):
        return None
    for period in range(2, bound + 1):
        for p in root_pairs(period):
            var found = try_pair(a, b, p)
            if found:
                return found
    return None
