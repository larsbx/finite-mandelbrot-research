# box_component_adapter.mojo
#
# Higher-layer adapter from the finite outcomes of return_records.mojo and the
# sides of box_side_adapter.mojo to the hyperbolic component that contains a
# whole square of parameters, named by the ray pair at its root. The readings
# are the theorems of docs/C1_box_component_certificates.md, which import
# results of Milnor and Schleicher. The finite checkers do not use this module.

from c1.bridge.box_side_adapter import INSIDE_WAKE, UNRESOLVED_SIDE, box_side, covering
from c1.separator.component_roots import RootPair, root_pairs
from c1.separator.ray_traps import UNIT, Bound
from c1.separator.representative_separation import (
    CENTER, COMMON_CLOSURE, REFUSED, ROOT, SAME_POINT, SEPARATED, Representative, Separation, SeparatorPrefix,
    separates, separation,
)
from c1.separator.return_records import return_period


def box_component(c: Bound) -> Optional[RootPair]:
    """The component containing every parameter in c. None is no verdict."""
    var period = return_period(c)
    if period == 0:
        return None
    if period == 1:
        return RootPair(0, 1, 1)
    var found: Optional[RootPair] = None
    for p in root_pairs(period):
        var side = box_side(p, c).side
        if side == UNRESOLVED_SIDE:
            return None
        # Pairs of one ray period around c are nested, so the innermost is the last to start.
        if side == INSIDE_WAKE:
            found = p
    return found


def component_separator(p: RootPair, q: RootPair) -> RootPair:
    """For two different components, the pair at one of their roots that separates them."""
    return q if p.encloses(q) else p


def component_relation(p: RootPair, q: RootPair) -> Separation:
    """Between any parameter of the component p and any of q. COMMON_CLOSURE leaves open whether they are equal."""
    if not (p.valid() and q.valid()):
        return Separation(REFUSED, RootPair(0, 1, 1))
    if p == q:
        return Separation(COMMON_CLOSURE, p)
    return Separation(SEPARATED, component_separator(p, q))


def relation_to(p: RootPair, x: Representative, prefix: SeparatorPrefix) -> Separation:
    """Between any parameter of the component p and x. COMMON_CLOSURE leaves open whether they are equal."""
    var found = separation(Representative(CENTER, p), x, prefix)
    return Separation(COMMON_CLOSURE, p) if found.verdict == SAME_POINT else found


# --- non-claims ---------------------------------------------------------------


def undecided_square_misses_every_component() -> Bool:
    return False


def box_components_bear_on_residual_closure() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def box_component_smoke() -> Bool:
    var half = UNIT >> 14
    var main = RootPair(0, 1, 1)
    var basilica = RootPair(1, 2, 2)
    var origin = box_component(covering(UNIT // 8, UNIT // 8, half))
    var middle = box_component(covering(-UNIT, UNIT // 8, half))
    if not origin or origin.value() != main or not middle or middle.value() != basilica:
        return False
    # The airplane's center -1.7548776662..., and a tuned copy of the basilica in the basilica at -1.3107026413...
    var airplane = box_component(covering(-7360490, 0, half))
    var doubled = box_component(covering(-5497485, 0, half))
    if not airplane or airplane.value() != RootPair(3, 4, 3) or not doubled or doubled.value() != RootPair(6, 9, 4):
        return False
    # Undecided: a root, a square across it, the tip, a point outside every component.
    for c in [covering(-3 * UNIT // 4, 0, half), covering(-3 * UNIT // 4, 0, UNIT // 8), covering(-2 * UNIT, 0, half), covering(UNIT, UNIT, half)]:
        if box_component(c):
            return False
    var apart = component_relation(basilica, doubled.value())
    if apart.verdict != SEPARATED or apart.witness != doubled.value():
        return False
    if not separates(apart.witness, Representative(CENTER, basilica), Representative(CENTER, doubled.value())):
        return False
    if component_relation(basilica, basilica).verdict != COMMON_CLOSURE:
        return False
    # The root -3/4 is in the closure of both of its components, and of no other.
    var root = Representative(ROOT, basilica)
    var prefix = SeparatorPrefix(4)
    if relation_to(main, root, prefix).verdict != COMMON_CLOSURE or relation_to(basilica, root, prefix).verdict != COMMON_CLOSURE:
        return False
    if relation_to(airplane.value(), root, prefix).verdict != SEPARATED:
        return False
    return not (undecided_square_misses_every_component() or box_components_bear_on_residual_closure())
