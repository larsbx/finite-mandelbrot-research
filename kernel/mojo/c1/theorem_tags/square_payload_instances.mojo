# square_payload_instances.mojo
#
# Theorem-tag payload instances for parameters given by a square: the trivial
# fiber of every parameter in a square inside a named component, and the fiber
# definition applied to a separated pair of which at least one is a square. As
# in representative_payload_instances.mojo each instance pins what it imports
# and its finite witness is recomputed on checking. The analytic theorems are
# imported, not reproved. Scope: docs/C1_square_payload_instances.md.

from c1.bridge.box_component_adapter import box_component
from c1.bridge.box_side_adapter import INSIDE_WAKE, OUTSIDE_WAKE, box_side, covering
from c1.separator.component_roots import RootPair
from c1.separator.ray_traps import UNIT, Bound
from c1.separator.representative_separation import (
    CENTER, INSIDE, MISIUREWICZ, ON_SEPARATOR, OUTSIDE, ROOT, Representative, SeparatorPrefix, side,
)
from c1.theorem_tags.representative_payload_instances import (
    FIBERS_SHA256, FIBERS_VERSION, PORTRAITS_SHA256, PORTRAITS_VERSION, PinnedStatement, _fiber_definition_import,
    _trivial_fiber_import, landing_payload, portrait_payload, trivial_fiber_statement,
)
from dynamics.ray_address import RayAddr

comptime NO_SIDE = -1


# --- the pinned statements ----------------------------------------------------


def square_side_statement() -> PinnedStatement:
    return PinnedStatement(
        PORTRAITS_VERSION, PORTRAITS_SHA256, "Thms. 1.1, 1.2, Lemmas 2.7, 2.9",
        "parameters at which the rays of the pair land at repelling points",
    )


def square_component_statement() -> PinnedStatement:
    return PinnedStatement(
        PORTRAITS_VERSION, PORTRAITS_SHA256, "Lemmas 6.1-6.3", "parameters with an attracting cycle",
    )


def separation_statement() -> PinnedStatement:
    return PinnedStatement(FIBERS_VERSION, FIBERS_SHA256, "Defs. 3.1, 3.2", "points of the Mandelbrot set")


# --- what a payload speaks about ----------------------------------------------


struct Place(ImplicitlyCopyable):
    """Either every parameter of the Mandelbrot set in a square, or one named representative."""
    var is_square: Bool
    var square: Bound
    var named: Representative

    def __init__(out self, square: Bound):
        self.is_square = True
        self.square = square
        self.named = Representative(CENTER, RootPair(0, 1, 1))

    def __init__(out self, named: Representative):
        self.is_square = False
        self.square = Bound(0, 0, 0)
        self.named = named

    def side_of(self, r: RootPair) -> Int:
        """INSIDE, OUTSIDE or ON_SEPARATOR for a valid pair r; NO_SIDE when a square is undecided."""
        if not self.is_square:
            return side(r, self.named) if self.named.valid() else NO_SIDE
        var found = box_side(r, self.square).side
        return INSIDE if found == INSIDE_WAKE else OUTSIDE if found == OUTSIDE_WAKE else NO_SIDE

    def naming_import_checked(self) -> Bool:
        """A square needs no name. A representative denotes one parameter by its portrait or landing import."""
        if self.is_square:
            return True
        if self.named.kind == MISIUREWICZ:
            return landing_payload(self.named).admissible()
        return portrait_payload(self.named.pair).admissible()


# --- instances ----------------------------------------------------------------


struct SquareFiberPayload(Copyable):
    """Every parameter in `square` is in the component of `component`, hence has a trivial fiber."""
    var statement: PinnedStatement
    var naming: PinnedStatement
    var sides: PinnedStatement
    var square: Bound
    var component: RootPair

    def __init__(
        out self, statement: PinnedStatement, naming: PinnedStatement, sides: PinnedStatement, square: Bound,
        component: RootPair,
    ):
        self.statement = statement.copy()
        self.naming = naming.copy()
        self.sides = sides.copy()
        self.square = square
        self.component = component

    def scope_checked(self) -> Bool:
        if self.statement != trivial_fiber_statement(CENTER) or self.statement.rests_on_sketch():
            return False
        if self.naming != square_component_statement() or self.sides != square_side_statement():
            return False
        if not portrait_payload(self.component).admissible():
            return False
        var found = box_component(self.square)
        return Bool(found) and found.value() == self.component

    def admissible(self) -> Bool:
        return _trivial_fiber_import(self.scope_checked())


struct SquareSeparationPayload(Copyable):
    """The pair `witness` avoids and separates any parameters of the two places, so they are in different fibers."""
    var statement: PinnedStatement
    var sides: PinnedStatement
    var first: Place
    var second: Place
    var witness: RootPair

    def __init__(
        out self, statement: PinnedStatement, sides: PinnedStatement, first: Place, second: Place, witness: RootPair
    ):
        self.statement = statement.copy()
        self.sides = sides.copy()
        self.first = first
        self.second = second
        self.witness = witness

    def scope_checked(self) -> Bool:
        """Two representatives belong to FiberRelationPayload and are refused here."""
        if self.statement != separation_statement() or self.sides != square_side_statement():
            return False
        if not (self.first.is_square or self.second.is_square):
            return False
        if not self.witness.valid() or not landing_payload(Representative(ROOT, self.witness)).admissible():
            return False
        if not (self.first.naming_import_checked() and self.second.naming_import_checked()):
            return False
        return _opposite(self.first.side_of(self.witness), self.second.side_of(self.witness))

    def admissible(self) -> Bool:
        return _fiber_definition_import(self.scope_checked(), False)


def _opposite(a: Int, b: Int) -> Bool:
    return (a == INSIDE and b == OUTSIDE) or (a == OUTSIDE and b == INSIDE)


def square_fiber_payload(square: Bound) -> Optional[SquareFiberPayload]:
    """None when no component is certified."""
    var found = box_component(square)
    if not found:
        return None
    return SquareFiberPayload(
        trivial_fiber_statement(CENTER), square_component_statement(), square_side_statement(), square, found.value()
    )


def square_separation_payload(x: Place, y: Place, prefix: SeparatorPrefix) -> Optional[SquareSeparationPayload]:
    """With the first pair of the prefix that separates. None at the end of the prefix is no verdict."""
    for r in prefix.pairs:
        var a = x.side_of(r)
        if a != NO_SIDE and a != ON_SEPARATOR and _opposite(a, y.side_of(r)):
            return SquareSeparationPayload(separation_statement(), square_side_statement(), x, y, r)
    return None


# --- non-claims ---------------------------------------------------------------


def square_payloads_certify_one_fiber_for_two_parameters() -> Bool:
    return False


def square_payloads_discharge_the_payload_block() -> Bool:
    return False


def square_payloads_bear_on_residual_closure() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def square_payload_instances_smoke() -> Bool:
    var half = UNIT >> 14
    var basilica = RootPair(1, 2, 2)
    var rabbit = RootPair(1, 2, 3)
    var middle = covering(-UNIT, 0, half)
    var tip = covering(-2 * UNIT, 0, half)
    var i = covering(0, UNIT, half)
    var fiber = square_fiber_payload(middle)
    if not fiber or not fiber.value().admissible() or fiber.value().component != basilica:
        return False
    # No component is certified at the tip, and a claimed one does not replay.
    if square_fiber_payload(tip):
        return False
    var pinned = trivial_fiber_statement(CENTER)
    var naming = square_component_statement()
    var sides = square_side_statement()
    for p in [RootPair(0, 1, 1), rabbit, RootPair(1, 4, 3)]:
        if SquareFiberPayload(pinned, naming, sides, middle, p).admissible():
            return False
    if SquareFiberPayload(pinned, naming, sides, tip, basilica).admissible():
        return False
    # Another statement, or another file.
    if SquareFiberPayload(trivial_fiber_statement(ROOT), naming, sides, middle, basilica).admissible():
        return False
    var repinned = square_side_statement()
    repinned.sha256 = FIBERS_SHA256
    if SquareFiberPayload(pinned, naming, repinned, middle, basilica).admissible():
        return False
    # Two squares in no component, and a square against a root, a center and a Misiurewicz point.
    var prefix = SeparatorPrefix(3)
    var branch = Place(Representative(RayAddr(9, 56)))
    for y in [Place(i), branch, Place(Representative(CENTER, rabbit)), Place(Representative(ROOT, rabbit))]:
        var apart = square_separation_payload(Place(tip), y, prefix)
        if not apart or not apart.value().admissible() or apart.value().witness != basilica:
            return False
    # A square and the root on its separator; a square against itself; two representatives; a bad pair.
    var definition = separation_statement()
    var root = Place(Representative(ROOT, basilica))
    var refused = [
        SquareSeparationPayload(definition, sides, Place(tip), root, basilica),
        SquareSeparationPayload(definition, sides, Place(tip), Place(tip), basilica),
        SquareSeparationPayload(definition, sides, Place(tip), Place(i), RootPair(5, 6, 3)),
        SquareSeparationPayload(definition, sides, Place(tip), Place(i), RootPair(1, 4, 3)),
        SquareSeparationPayload(definition, sides, Place(tip), Place(i), RootPair(0, 1, 1)),
        SquareSeparationPayload(definition, sides, Place(Representative(RayAddr(1, 2))), branch, basilica),
        SquareSeparationPayload(definition, sides, Place(tip), Place(Representative(RayAddr(1, 3))), basilica),
        SquareSeparationPayload(definition, sides, Place(covering(-3 * UNIT // 4, 0, half)), Place(tip), basilica),
        SquareSeparationPayload(sides, sides, Place(tip), Place(i), basilica),
        SquareSeparationPayload(definition, repinned, Place(tip), Place(i), basilica),
    ]
    for claim in refused:
        if claim.admissible():
            return False
    return not (
        square_payloads_certify_one_fiber_for_two_parameters() or square_payloads_discharge_the_payload_block() or
        square_payloads_bear_on_residual_closure()
    )
