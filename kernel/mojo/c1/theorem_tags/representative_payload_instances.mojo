# representative_payload_instances.mojo
#
# Theorem-tag payload instances for the representatives of
# c1/separator/representative_separation.mojo: ray landing, trivial fiber, and
# the fiber definition on a pair. Each instance pins the statement it imports
# and carries a finite witness that is recomputed on checking, so no field is
# accepted because it was declared. The analytic theorems are imported, not
# reproved. Scope and sources: docs/C1_representative_payload_instances.md.

from c1.separator.component_roots import RootPair
from c1.separator.representative_separation import (
    CENTER, COMMON_CLOSURE, MISIUREWICZ, ROOT, Representative, SAME_POINT, SEPARATED, Separation, SeparatorPrefix,
    UNRESOLVED, replays, separation,
)
from c1.separator.two_ray_catalogue import _orbit
from c1.theorem_tags.theorem_tag_assumption_payloads import (
    AssumptionPayloadKind, PayloadConclusionKind, PayloadStrengthClass, TheoremTagPayload,
    theorem_tag_payload_admissible,
)
from c1.theorem_tags.theorem_tag_import_ledger import (
    ImportConclusionKind, ImportStatus, ImportStrengthClass, TheoremTagRecord, theorem_tag_admissible_for_final,
)
from dynamics.ray_address import RayAddr

comptime RAYS_VERSION = "arXiv:math/9711213v2"
comptime RAYS_SHA256 = "3581efcf5668b9bb769ec43b26d41307af7cb2e9db99add587c95ec09d9ebceb"
comptime FIBERS_VERSION = "arXiv:math/9902155v1"
comptime FIBERS_SHA256 = "2ad1d8850bbf6c4ed9ae6e7f292479de71e26a4eb77c3628fd36caf151f151ae"

comptime LANDING = 0
comptime TRIVIAL_FIBER = 1


struct PinnedStatement(Copyable, Equatable):
    """`rests_on_sketch`: the source proves it through a lemma for which it gives only a sketch."""
    var version: String
    var sha256: String
    var locator: String
    var covered_class: String
    var rests_on_sketch: Bool

    def __init__(out self, version: String, sha256: String, locator: String, covered_class: String, rests_on_sketch: Bool):
        self.version = version
        self.sha256 = sha256
        self.locator = locator
        self.covered_class = covered_class
        self.rests_on_sketch = rests_on_sketch

    def __eq__(self, other: Self) -> Bool:
        return (
            self.version == other.version and self.sha256 == other.sha256 and self.locator == other.locator and
            self.covered_class == other.covered_class and self.rests_on_sketch == other.rests_on_sketch
        )

    def __ne__(self, other: Self) -> Bool:
        return not self == other


struct RayType(ImplicitlyCopyable, Equatable):
    """Exact preperiod and period of a ray address under doubling."""
    var preperiod: Int
    var period: Int

    def __init__(out self, preperiod: Int, period: Int):
        self.preperiod = preperiod
        self.period = period

    def __eq__(self, other: Self) -> Bool:
        return self.preperiod == other.preperiod and self.period == other.period

    def __ne__(self, other: Self) -> Bool:
        return not self == other


def naming_ray_type(x: Representative) -> RayType:
    """The type of the ray that names a valid x; a component is named by the lower ray at its root."""
    var num = x.ray.num if x.kind == MISIUREWICZ else x.pair.lo
    var den = x.ray.den if x.kind == MISIUREWICZ else x.pair.den()
    var orbit = _orbit(num, den)
    var back = 2 * orbit[len(orbit) - 1] % den
    var preperiod = 0
    while orbit[preperiod] != back:
        preperiod += 1
    return RayType(preperiod, len(orbit) - preperiod)


# --- the pinned statements ----------------------------------------------------


def landing_statement(kind: Int) -> PinnedStatement:
    if kind == MISIUREWICZ:
        return PinnedStatement(
            RAYS_VERSION, RAYS_SHA256, "Thm. 1.1 (3), (4)", "strictly preperiodic parameter rays", False
        )
    return PinnedStatement(RAYS_VERSION, RAYS_SHA256, "Thm. 1.1 (1), (2)", "periodic parameter rays", False)


def trivial_fiber_statement(kind: Int) -> PinnedStatement:
    if kind == MISIUREWICZ:
        return PinnedStatement(FIBERS_VERSION, FIBERS_SHA256, "Thm. 6.4", "Misiurewicz parameters", True)
    if kind == CENTER:
        return PinnedStatement(FIBERS_VERSION, FIBERS_SHA256, "Prop. 3.3", "interiors of hyperbolic components", False)
    return PinnedStatement(FIBERS_VERSION, FIBERS_SHA256, "Cor. 5.3", "closures of hyperbolic components", True)


def fiber_definition_statement() -> PinnedStatement:
    return PinnedStatement(
        FIBERS_VERSION, FIBERS_SHA256, "Defs. 3.1, 3.2, Cor. 5.3, Prop. 7.6",
        "roots, centers and Misiurewicz points of the Mandelbrot set", True,
    )


# --- instances ----------------------------------------------------------------


struct RepresentativePayload(Copyable):
    """A theorem about one representative. `conclusion` is LANDING or TRIVIAL_FIBER."""
    var conclusion: Int
    var statement: PinnedStatement
    var representative: Representative
    var ray_type: RayType

    def __init__(
        out self, conclusion: Int, statement: PinnedStatement, representative: Representative, ray_type: RayType
    ):
        self.conclusion = conclusion
        self.statement = statement.copy()
        self.representative = representative
        self.ray_type = ray_type

    def scope_checked(self) -> Bool:
        """The representative is in the covered class and the witness is the recomputed one."""
        if not self.representative.valid() or self.ray_type != naming_ray_type(self.representative):
            return False
        var kind = self.representative.kind
        if self.conclusion == LANDING:
            # No ray lands at a center.
            return kind != CENTER and self.statement == landing_statement(kind)
        return self.conclusion == TRIVIAL_FIBER and self.statement == trivial_fiber_statement(kind)

    def admissible(self) -> Bool:
        if self.conclusion == LANDING:
            return _landing_import(self.scope_checked())
        return _trivial_fiber_import(self.scope_checked())


struct FiberRelationPayload(Copyable):
    """The fiber definition applied to two representatives, with the relation it certifies."""
    var statement: PinnedStatement
    var first: Representative
    var second: Representative
    var claim: Separation

    def __init__(out self, statement: PinnedStatement, first: Representative, second: Representative, claim: Separation):
        self.statement = statement.copy()
        self.first = first
        self.second = second
        self.claim = claim

    def separator_import_checked(self) -> Bool:
        """The rays of a separating pair need their own landing import."""
        return self.claim.verdict != SEPARATED or landing_payload(Representative(ROOT, self.claim.witness)).admissible()

    def scope_checked(self) -> Bool:
        return (
            self.statement == fiber_definition_statement() and
            replays(self.claim, self.first, self.second) and
            self.separator_import_checked()
        )

    def admissible(self) -> Bool:
        return _fiber_definition_import(self.scope_checked(), self.claim.verdict == UNRESOLVED)


def landing_payload(x: Representative) -> RepresentativePayload:
    return RepresentativePayload(LANDING, landing_statement(x.kind), x, _witness(x))


def trivial_fiber_payload(x: Representative) -> RepresentativePayload:
    return RepresentativePayload(TRIVIAL_FIBER, trivial_fiber_statement(x.kind), x, _witness(x))


def fiber_relation_payload(x: Representative, y: Representative, prefix: SeparatorPrefix) -> FiberRelationPayload:
    return FiberRelationPayload(fiber_definition_statement(), x, y, separation(x, y, prefix))


def _witness(x: Representative) -> RayType:
    """An invalid representative gets a type no ray has, so its payload is rejected."""
    return naming_ray_type(x) if x.valid() else RayType(-1, -1)


# --- the two tag gates, both fed by the scope check ---------------------------


def _import(record: TheoremTagRecord, payload: TheoremTagPayload) -> Bool:
    return theorem_tag_admissible_for_final(record) and theorem_tag_payload_admissible(payload)


def _record(name: String, kind: ImportConclusionKind, strength: ImportStrengthClass, checked: Bool) -> TheoremTagRecord:
    return TheoremTagRecord(
        name, True, checked, kind, checked, True, strength,
        ImportStatus.checked() if checked else ImportStatus.scaffolded(),
    )


def _landing_import(checked: Bool) -> Bool:
    return _import(
        _record(
            "RationalParameterRayLanding", ImportConclusionKind.rational_ray_landing(),
            ImportStrengthClass.classical_local(), checked,
        ),
        TheoremTagPayload(
            "RationalParameterRayLanding", AssumptionPayloadKind.rational_ray_landing(),
            PayloadConclusionKind.ray_landing(), PayloadStrengthClass.local_landing(),
            checked, True, True, True, True, False, False,
        ),
    )


def _trivial_fiber_import(checked: Bool) -> Bool:
    return _import(
        _record(
            "KnownTrivialFiberClass", ImportConclusionKind.known_trivial_fiber_class(),
            ImportStrengthClass.classical_class_specific(), checked,
        ),
        TheoremTagPayload(
            "KnownTrivialFiberClass", AssumptionPayloadKind.known_trivial_fiber(),
            PayloadConclusionKind.class_specific_trivial_fiber(), PayloadStrengthClass.class_specific_fiber_triviality(),
            checked, True, True, True, True, False, False,
        ),
    )


def _fiber_definition_import(checked: Bool, search_only: Bool) -> Bool:
    return _import(
        _record(
            "FiberDefinitionEquivalence", ImportConclusionKind.fiber_definition_equivalence(),
            ImportStrengthClass.classical_local(), checked,
        ),
        TheoremTagPayload(
            "FiberDefinitionEquivalence", AssumptionPayloadKind.fiber_definition(),
            PayloadConclusionKind.fiber_definition_adapter(), PayloadStrengthClass.adapter_only(),
            checked, True, True, True, True, False, search_only,
        ),
    )


# --- non-claims ---------------------------------------------------------------


def instances_discharge_the_payload_block() -> Bool:
    return False


def instances_bear_on_residual_closure() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def representative_payload_instances_smoke() -> Bool:
    var basilica = RootPair(1, 2, 2)
    var root = Representative(ROOT, basilica)
    var center = Representative(CENTER, basilica)
    var branch = Representative(RayAddr(9, 56))
    var tip = Representative(RayAddr(1, 2))
    # Accepted: every statement on the class it covers, and no landing at a center.
    for x in [root, center, branch, tip]:
        if not trivial_fiber_payload(x).admissible() or landing_payload(x).admissible() != (x.kind != CENTER):
            return False
    if naming_ray_type(branch) != RayType(3, 3) or naming_ray_type(tip) != RayType(1, 1):
        return False
    # Rejected: a periodic ray as Misiurewicz point, a wrong ray type, a statement about another class.
    if trivial_fiber_payload(Representative(RayAddr(1, 3))).admissible():
        return False
    if RepresentativePayload(LANDING, landing_statement(MISIUREWICZ), branch, RayType(2, 3)).admissible():
        return False
    if RepresentativePayload(TRIVIAL_FIBER, trivial_fiber_statement(ROOT), branch, RayType(3, 3)).admissible():
        return False
    if RepresentativePayload(LANDING, trivial_fiber_statement(MISIUREWICZ), branch, RayType(3, 3)).admissible():
        return False
    # Rejected: a statement whose pinned file is another one.
    var repinned = landing_statement(MISIUREWICZ)
    repinned.sha256 = FIBERS_SHA256
    if RepresentativePayload(LANDING, repinned, branch, RayType(3, 3)).admissible():
        return False
    # The fiber definition on pairs: accepted relations, then claims that do not replay.
    var prefix = SeparatorPrefix(4)
    if not (fiber_relation_payload(branch, tip, prefix).admissible() and fiber_relation_payload(root, center, prefix).admissible()):
        return False
    if not fiber_relation_payload(branch, Representative(RayAddr(15, 56)), prefix).admissible():
        return False
    var definition = fiber_definition_statement()
    var claims = [
        Separation(SAME_POINT, basilica), Separation(COMMON_CLOSURE, basilica),
        Separation(SEPARATED, RootPair(0, 1, 1)), Separation(SEPARATED, RootPair(1, 4, 3)),
        Separation(UNRESOLVED, basilica),
    ]
    for claim in claims:
        if FiberRelationPayload(definition, branch, tip, claim).admissible():
            return False
    # A search that stopped at its bound is not a payload.
    var airplane = Representative(ROOT, RootPair(3, 4, 3))
    if fiber_relation_payload(root, airplane, SeparatorPrefix(3)).admissible():
        return False
    return not (instances_discharge_the_payload_block() or instances_bear_on_residual_closure())
