# Only the common-closure branch of the fiber definition, with an independent
# strict inequality check for the different-fiber exit. The class-specific
# import is F Cor. 5.3. No root is substituted for either parameter.

from c1.bridge.common_closure_adapter import (
    ClosureWitness, excluded_by_period, excludes_common, find_common, strictly_apart,
)
from c1.separator.closure_records import BoxNest, Cell
from c1.separator.component_roots import RootPair
from c1.separator.ray_traps import UNIT, Bound
from c1.separator.representative_separation import ROOT, Representative
from c1.theorem_tags.representative_payload_instances import (
    FIBERS_SHA256, FIBERS_VERSION, PinnedStatement, _fiber_definition_import, _trivial_fiber_import,
    landing_payload, portrait_payload, primitive_root_source, trivial_fiber_statement,
)


def common_branch_statement() -> PinnedStatement:
    return PinnedStatement(
        FIBERS_VERSION, FIBERS_SHA256, "Defs. 3.1, 3.2, Cor. 5.3",
        "distinct parameters certified in one closed hyperbolic component",
        ["Lemma 5.1"], [primitive_root_source()],
    )


struct CommonClosurePayload(Copyable):
    var statement: PinnedStatement
    var branch: PinnedStatement
    var witness: ClosureWitness

    def __init__(out self, witness: ClosureWitness):
        self.statement = trivial_fiber_statement(ROOT)
        self.branch = common_branch_statement()
        self.witness = witness

    def admissible(self, a: BoxNest, b: BoxNest) -> Bool:
        var p = self.witness.pair
        var checked = (
            self.statement == trivial_fiber_statement(ROOT) and not self.statement.rests_on_sketch() and
            self.witness.replays(a, b) and portrait_payload(p).admissible() and
            landing_payload(Representative(ROOT, p)).admissible()
        )
        return _trivial_fiber_import(checked)

    def different_fibers(self, a: BoxNest, b: BoxNest) -> Bool:
        # A common closure alone can include the diagonal. Never reuse the
        # representative API's COMMON_CLOSURE verdict for overlapping boxes.
        return _fiber_definition_import(
            self.branch == common_branch_statement() and not self.branch.rests_on_sketch() and
            self.admissible(a, b) and strictly_apart(a, b), False,
        )


def common_closure_smoke() -> Bool:
    var u = UNIT
    var main = RootPair(0, 1, 1)
    var second = RootPair(1, 2, 2)
    var origin = BoxNest([Cell(-32, 32, -32, 32)])
    var near = BoxNest([Cell(32, 64, 0, 1)])
    var bulb = BoxNest([Cell(-u - 3, -u + 3, -3, 3)])
    var coarse = Cell(-u, 0, -u // 4, u // 4)
    var at = Cell(-3, -3, 0, 0, 1)
    var joint = BoxNest([coarse], at)
    var first = CommonClosurePayload(ClosureWitness(main, 0, 1))
    var other = CommonClosurePayload(ClosureWitness(second, 0, 1))
    if not first.different_fibers(origin, joint) or not other.different_fibers(bulb, joint):
        return False
    if first.admissible(bulb, joint) or other.admissible(origin, joint):
        return False
    # The terminal rule matters. The same finite prefix permits many limits.
    if first.admissible(origin, BoxNest([coarse])) or find_common(origin, BoxNest([coarse])):
        return False
    if not find_common(joint, bulb) or not find_common(joint, origin):
        return False
    var same = CommonClosurePayload(ClosureWitness(main, 0, 0))
    if not same.admissible(origin, near) or same.different_fibers(origin, near) or same.different_fibers(origin, origin):
        return False
    if not excludes_common(origin, bulb, 0, 0, second) or excludes_common(origin, origin, 0, 0, second):
        return False
    if excludes_common(origin, bulb, 0, 0, main) or find_common(origin, bulb):
        return False
    var tip = BoxNest([Cell(-2*u-4, -2*u+4, -4, 4)])
    var one: List[Bound] = [Bound(2*u, 0, 0), Bound(-u, 0, 0)]
    var two: List[Bound] = [Bound(2*u, 0, 0), Bound(-u, 0, 0), Bound(2592198, 0, 0), Bound(-6786502, 0, 0)]
    if not excluded_by_period(origin, tip, 0, 0, 1, one) or not excluded_by_period(bulb, tip, 0, 0, 2, two):
        return False
    if not excluded_by_period(origin, tip, 0, 0, 2, two) or excluded_by_period(bulb, tip, 0, 0, 1, one):
        return False
    if excluded_by_period(joint, tip, 0, 0, 1, one) or excluded_by_period(origin, tip, 0, 0, 2, one):
        return False
    two[2] = two[1]
    if excluded_by_period(bulb, tip, 0, 0, 2, two):
        return False
    # A second boundary parameter with period-two multiplier (3 + 4i)/5.
    var oblique = BoxNest([coarse], Cell(-17, -17, 4, 4, 5))
    if not other.different_fibers(bulb, oblique) or first.admissible(origin, oblique):
        return False
    # Neither a malformed suffix nor a target outside the final box may be ignored.
    var small = Cell(-1, 1, -1, 1)
    for bad in [
        BoxNest([]), BoxNest([small, coarse]), BoxNest([small], at), BoxNest([small], small),
        BoxNest([Cell(1, -1, 0, 0)]), BoxNest([Cell(0, 0, 0, 0, 0)]),
        BoxNest([Cell(-(1 << 62), 1, 0, 0)]), BoxNest([small], Cell(0, 0, 0, 0, u + 1)),
    ]:
        if bad.valid() or same.admissible(origin, bad) or find_common(bad, origin):
            return False
    var airplane = Cell(-7360493, -7360487, -3, 3)
    var third = BoxNest([airplane])
    var nested = BoxNest([Cell(-2 * u, -u, -5, 5), airplane])
    var witness = find_common(nested, third)
    if not witness or witness.value().pair != RootPair(3, 4, 3) or witness.value().left != 1:
        return False
    if not CommonClosurePayload(witness.value()).admissible(nested, third):
        return False
    if ClosureWitness(RootPair(1, 4, 3), 0, 0).replays(third, third):
        return False
    first.witness.right = -1
    if first.admissible(origin, joint):
        return False
    first.witness.right = 0
    if first.admissible(origin, joint):
        return False
    same.statement.sha256 = "stale"
    if same.admissible(origin, origin):
        return False
    other.branch.locator = "Defs. 3.1, 3.2"
    if other.different_fibers(bulb, joint) or not other.admissible(bulb, joint):
        return False
    other.statement.second_sources[0].locator = "incomplete"
    return not other.admissible(bulb, joint)
