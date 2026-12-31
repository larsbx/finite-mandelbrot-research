# The forward implication of [F] Definitions 3.1 and 3.2. One strict
# periodic pair suffices. This implication never calls the converse.

from c1.bridge.common_closure_adapter import find_common
from c1.bridge.periodic_box_adapter import PeriodicBoxWitness, find_periodic, try_pair
from c1.separator.closure_records import BoxNest, Cell
from c1.separator.component_roots import RootPair
from c1.separator.ray_traps import UNIT
from c1.separator.representative_separation import ROOT, Representative
from c1.theorem_tags.common_closure_payload import CommonClosurePayload
from c1.theorem_tags.representative_payload_instances import (
    FIBERS_SHA256, FIBERS_VERSION, PORTRAITS_SHA256, PORTRAITS_VERSION,
    PinnedStatement, _fiber_definition_import, landing_payload, portrait_payload,
)


def side_statement() -> PinnedStatement:
    return PinnedStatement(
        PORTRAITS_VERSION, PORTRAITS_SHA256, "Thm. 1.2, Lemma 2.7, proof of Lemma 2.9",
        "periodic ray sides via the box trap adapter",
    )


def separator_statement() -> PinnedStatement:
    return PinnedStatement(
        FIBERS_VERSION, FIBERS_SHA256, "Defs. 3.1, 3.2",
        "strict periodic separation of two certified subsets of M",
    )


def certified_in_m(n: BoxNest) -> Bool:
    """Sufficient membership only. A successful trap for a ray is not enough."""
    var last = n.last()
    if not last:
        return False
    var b = last.value()
    # Real interval [c,-c] is forward invariant for -2 <= c <= 0.
    if b.yl == 0 and b.yh == 0 and b.xl >= -8*b.s and b.xh <= 0:
        return True
    # For c = +/-i the critical orbit repeats after two more steps from -1+c.
    if b.xl == 0 and b.xh == 0 and b.yl == b.yh and abs(b.yl) == 4*b.s:
        return True
    # Applying the common-closure certificate to one input twice supplies
    # membership even when the two inputs have no common closure.
    var w = find_common(n, n)
    return w and CommonClosurePayload(w.value()).admissible(n, n)


struct PeriodicBoxPayload(Copyable):
    var geometry: PinnedStatement
    var definition: PinnedStatement
    var witness: PeriodicBoxWitness

    def __init__(out self, witness: PeriodicBoxWitness):
        self.geometry = side_statement()
        self.definition = separator_statement()
        self.witness = witness

    def separated(self, a: BoxNest, b: BoxNest) -> Bool:
        var p = self.witness.pair
        return (
            self.geometry == side_statement() and self.witness.replays(a, b) and
            portrait_payload(p).admissible() and landing_payload(Representative(ROOT, p)).admissible()
        )

    def different_fibers(self, a: BoxNest, b: BoxNest) -> Bool:
        var checked = (
            self.definition == separator_statement() and self.separated(a, b) and
            certified_in_m(a) and certified_in_m(b)
        )
        return _fiber_definition_import(checked, False)


def periodic_box_smoke() -> Bool:
    var u = UNIT
    var p = RootPair(1, 2, 2)
    var tip = BoxNest([Cell(-2*u, -2*u+1, 0, 0)])
    var broad = Cell(-3*u, u, -u, u)
    var zero = BoxNest([broad, Cell(-8, 8, -8, 8)])
    var found = find_periodic(tip, zero, 2)
    if not found or found.value().pair != p or found.value().right.index != 1:
        return False
    var w = found.value()
    var cert = PeriodicBoxPayload(w)
    if not cert.different_fibers(tip, zero) or cert.separated(zero, tip):
        return False
    if find_periodic(tip, zero, 1) or find_periodic(tip, zero, 8) or find_periodic(tip, tip, 2):
        return False
    if try_pair(tip, zero, RootPair(0, 1, 1)) or try_pair(tip, zero, RootPair(1, 4, 3)):
        return False
    if cert.separated(BoxNest([tip.cells[0], broad]), zero) or cert.separated(tip, BoxNest([broad])):
        return False
    # Same successful sides, different domain. The box contains escaping real parameters.
    var straddle = BoxNest([Cell(-2*u-1, -2*u+1, 0, 0)])
    var outside = find_periodic(straddle, zero, 2)
    if not outside:
        return False
    var geometric = PeriodicBoxPayload(outside.value())
    if not geometric.separated(straddle, zero) or geometric.different_fibers(straddle, zero):
        return False
    var root = BoxNest([broad], Cell(-3, -3, 0, 0, 1))
    if try_pair(root, zero, p):
        return False
    var other = BoxNest([broad], Cell(0, 0, 4, 4, 1))
    if not certified_in_m(other) or not find_periodic(tip, other, 3):
        return False
    cert.witness.left.level += 1
    if cert.separated(tip, zero):
        return False
    cert.witness = w
    cert.witness.right.index = 0
    if cert.separated(tip, zero):
        return False
    cert.witness = w
    cert.witness.left.side = 0
    if cert.separated(tip, zero):
        return False
    cert.witness = w
    cert.witness.right.side = w.left.side
    if cert.separated(tip, zero):
        return False
    cert.witness = w
    cert.definition.sha256 = "stale"
    if not cert.separated(tip, zero) or cert.different_fibers(tip, zero):
        return False
    cert.geometry.locator = "incomplete"
    return not cert.separated(tip, zero)
