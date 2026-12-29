# box_side_adapter.mojo
#
# Higher-layer adapter from the finite outcomes of ray_traps.mojo to a side of a
# periodic parameter ray pair. A record (x, y, r) is read as the closed disc
# with that center and radius; COMMON_TRAP is read as "inside the wake" and
# TRAPS_APART as "outside". Both readings are the soundness theorem of
# docs/C1_box_side_certificates.md, which imports Milnor's Theorems 1.1 and 1.2.
# UNDECIDED carries no reading. The finite checker does not use this module.

from c1.separator.component_roots import RootPair
from c1.separator.ray_traps import COMMON_TRAP, TRAPS_APART, UNIT, Bound, trap_outcome

comptime UNRESOLVED_SIDE = 0
comptime INSIDE_WAKE = 1
comptime OUTSIDE_WAKE = 2


struct BoxSide(ImplicitlyCopyable):
    """The side on which a whole square of parameters lies, and the level at which it was found."""
    var side: Int
    var level: Int

    def __init__(out self, side: Int, level: Int):
        self.side = side
        self.level = level


def covering(x: Int, y: Int, half: Int) -> Bound:
    """The record whose disc contains the square of half-width `half` around (x, y)."""
    return Bound(x, y, (3 * half + 1) // 2)


def box_side(pair: RootPair, c: Bound) -> BoxSide:
    var found = trap_outcome(pair, c)
    if found.kind == COMMON_TRAP:
        return BoxSide(INSIDE_WAKE, found.level)
    if found.kind == TRAPS_APART:
        return BoxSide(OUTSIDE_WAKE, found.level)
    return BoxSide(UNRESOLVED_SIDE, found.level)


def boxes_separated(pair: RootPair, c: Bound, q: Bound) -> Bool:
    """`pair` separates every parameter in c from every parameter in q."""
    var s = box_side(pair, c).side
    var t = box_side(pair, q).side
    return s != UNRESOLVED_SIDE and t != UNRESOLVED_SIDE and s != t


def box_sides_bear_on_residual_closure() -> Bool:
    return False


def box_side_smoke() -> Bool:
    var half = UNIT >> 12
    var basilica = RootPair(1, 2, 2)
    var rabbit = RootPair(1, 2, 3)
    var tip = covering(-2 * UNIT, 0, half)
    var i = covering(0, UNIT, half)
    if box_side(basilica, tip).side != INSIDE_WAKE or box_side(rabbit, tip).side != OUTSIDE_WAKE:
        return False
    if box_side(basilica, i).side != OUTSIDE_WAKE or box_side(rabbit, i).side != INSIDE_WAKE:
        return False
    if not boxes_separated(rabbit, tip, i) or boxes_separated(rabbit, tip, tip):
        return False
    # A disc meeting the separator is never decided: around -3/4, and across the ray pair.
    if box_side(basilica, covering(-3 * UNIT // 4, 0, half)).side != UNRESOLVED_SIDE:
        return False
    if box_side(basilica, covering(-3 * UNIT // 4, 0, UNIT // 2)).side != UNRESOLVED_SIDE:
        return False
    # Refused: a pair that is no root, the period-one pair, a disc outside the range.
    for p in [RootPair(1, 4, 3), RootPair(0, 1, 1)]:
        if box_side(p, tip).side != UNRESOLVED_SIDE:
            return False
    return box_side(basilica, covering(3 * UNIT, 0, half)).side == UNRESOLVED_SIDE and not box_sides_bear_on_residual_closure()
