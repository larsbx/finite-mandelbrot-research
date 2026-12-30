# box_exterior_adapter.mojo
#
# Higher-layer adapter from the finite outcomes of expanding_records.mojo and
# the sides of box_side_adapter.mojo to statements that a whole square of
# parameters misses closed hyperbolic components. The readings are the theorems
# of docs/C1_box_boundary_squares.md, which import results of Milnor and
# Schleicher. The finite checkers do not use this module.

from c1.bridge.box_component_adapter import box_component
from c1.bridge.box_side_adapter import INSIDE_WAKE, UNRESOLVED_SIDE, box_side, covering
from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair, root_pairs
from c1.separator.expanding_records import all_expand
from c1.separator.ray_traps import UNIT, Bound
from c1.separator.representative_separation import CENTER, INSIDE, Representative, side


def misses_closures(hints: List[Bound], c: Bound, period: Int) -> Bool:
    """No parameter in c is in the closure of a component whose period divides `period`. False is no verdict."""
    return all_expand(hints, c, period)


def excluding_pair(c: Bound, p: RootPair, bound: Int) -> Optional[RootPair]:
    """A pair with all of c on the side opposite to the component p, so c misses its closure. None is no verdict."""
    if not p.valid() or bound > MAX_RAY_PERIOD:
        return None
    for period in range(2, bound + 1):
        for r in root_pairs(period):
            var found = box_side(r, c).side
            if found != UNRESOLVED_SIDE and (found == INSIDE_WAKE) != (side(r, Representative(CENTER, p)) == INSIDE):
                return r
    return None


# --- non-claims ---------------------------------------------------------------


def undecided_square_meets_a_boundary() -> Bool:
    return False


def a_square_can_certify_a_boundary_parameter() -> Bool:
    return False


def box_exteriors_bear_on_residual_closure() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def box_exterior_smoke() -> Bool:
    var half = UNIT >> 14
    var tip = covering(-2 * UNIT, 0, half)
    # For c = -2: fixed points 2 and -1, and the cycle (-1 +- sqrt 5)/2.
    var one: List[Bound] = [Bound(2 * UNIT, 0, 0), Bound(-UNIT, 0, 0)]
    var two: List[Bound] = [Bound(2 * UNIT, 0, 0), Bound(-UNIT, 0, 0), Bound(2592198, 0, 0), Bound(-6786502, 0, 0)]
    if not misses_closures(one, tip, 1) or not misses_closures(two, tip, 2):
        return False
    # Refused: too few, a repeated one, one that is no solution, a wrong period.
    var repeated: List[Bound] = [Bound(2 * UNIT, 0, 0), Bound(2 * UNIT, 0, 0)]
    var wrong: List[Bound] = [Bound(2 * UNIT, 0, 0), Bound(UNIT, 0, 0)]
    if misses_closures(one, tip, 2) or misses_closures(repeated, tip, 1) or misses_closures(wrong, tip, 1) or misses_closures(two, tip, 3):
        return False
    # At c = 0 the fixed point 0 attracts, and at c = -3/4 the fixed point -1/2 is indifferent.
    var at_zero: List[Bound] = [Bound(UNIT, 0, 0), Bound(0, 0, 0)]
    var at_root: List[Bound] = [Bound(3 * UNIT // 2, 0, 0), Bound(-UNIT // 2, 0, 0)]
    if misses_closures(at_zero, covering(0, 0, half), 1) or misses_closures(at_root, covering(-3 * UNIT // 4, 0, half), 1):
        return False
    # The tip leaves the closures of the cardioid and of the rabbit, both by the pair (1/3, 2/3).
    var basilica = RootPair(1, 2, 2)
    for p in [RootPair(0, 1, 1), RootPair(1, 2, 3)]:
        var r = excluding_pair(tip, p, 3)
        if not r or r.value() != basilica:
            return False
    # A square inside a component never leaves its closure.
    if not box_component(covering(-UNIT, 0, half)) or excluding_pair(covering(-UNIT, 0, half), basilica, 4):
        return False
    return not (
        undecided_square_meets_a_boundary() or a_square_can_certify_a_boundary_parameter() or box_exteriors_bear_on_residual_closure()
    )
