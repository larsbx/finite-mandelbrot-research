# representative_payload_instances.mojo
#
# Theorem-tag payload instances for the representatives of
# c1/separator/representative_separation.mojo: the orbit portrait of a component
# root, ray landing, trivial fiber, and the fiber definition on a pair. Each instance pins the statement it imports
# and carries a finite witness that is recomputed on checking, so no field is
# accepted because it was declared. The analytic theorems are imported, not
# reproved. Scope and sources: docs/C1_representative_payload_instances.md.

from c1.separator.component_roots import RootPair
from c1.separator.representative_separation import (
    CENTER, COMMON_CLOSURE, INSIDE, MISIUREWICZ, ROOT, Representative, SAME_POINT, SEPARATED, Separation, SeparatorPrefix,
    UNRESOLVED, replays, separation,
)
from c1.separator.tan_cuts import INVALID_CUTS, RETAINED, TanCut, closed_side_scan, replacement_replays
from c1.separator.two_ray_catalogue import _orbit, _portrait_classes
from c1.theorem_tags.theorem_tag_assumption_payloads import (
    AssumptionPayloadKind, PayloadConclusionKind, PayloadStrengthClass, TheoremTagPayload,
    theorem_tag_payload_admissible,
)
from c1.theorem_tags.theorem_tag_import_ledger import (
    ImportConclusionKind, ImportStatus, ImportStrengthClass, TheoremTagRecord, theorem_tag_admissible_for_final,
)
from dynamics.ray_address import RayAddr

comptime PORTRAITS_VERSION = "arXiv:math/9905169v1"
comptime PORTRAITS_SHA256 = "3cd967a197726c4f6629089f2dd2df209c9e2fb67733f7fd853e9bfda648ab5c"
comptime RAYS_VERSION = "arXiv:math/9711213v2"
comptime RAYS_SHA256 = "3581efcf5668b9bb769ec43b26d41307af7cb2e9db99add587c95ec09d9ebceb"
comptime FIBERS_VERSION = "arXiv:math/9902155v1"
comptime FIBERS_SHA256 = "2ad1d8850bbf6c4ed9ae6e7f292479de71e26a4eb77c3628fd36caf151f151ae"
comptime MISIUREWICZ_SOURCE_VERSION = "doi:10.5802/aif.1307"
comptime MISIUREWICZ_SOURCE_SHA256 = "62814c83a69566bfcc8cb2e59eeda149b5a4506cfe68af5855a6814717535ec2"
comptime PARABOLIC_SOURCE_VERSION = "LMS Lecture Note Series 274, 2000, 133-160"
comptime PARABOLIC_SOURCE_SHA256 = "b784c8639d105d6b2384362461c29cef192f47b510ac795c9739b043e2974d39"

comptime LANDING = 0
comptime TRIVIAL_FIBER = 1


struct SecondSource(Copyable, Equatable):
    """Pinned external results with the separate local implications needed to apply them."""
    var replaces: String
    var version: String
    var sha256: String
    var locator: String
    var own_steps: String

    def __init__(out self, replaces: String, version: String, sha256: String, locator: String, own_steps: String):
        self.replaces = replaces
        self.version = version
        self.sha256 = sha256
        self.locator = locator
        self.own_steps = own_steps

    def __eq__(self, other: Self) -> Bool:
        return (
            self.replaces == other.replaces and self.version == other.version and self.sha256 == other.sha256 and
            self.locator == other.locator and self.own_steps == other.own_steps
        )

    def __ne__(self, other: Self) -> Bool:
        return not self == other


struct PinnedStatement(Copyable, Equatable):
    """`sketched` lists dependencies requiring second-source coverage on the selected route."""
    var version: String
    var sha256: String
    var locator: String
    var covered_class: String
    var sketched: List[String]
    var second_sources: List[SecondSource]

    def __init__(
        out self, version: String, sha256: String, locator: String, covered_class: String,
        sketched: List[String] = [], second_sources: List[SecondSource] = [],
    ):
        self.version = version
        self.sha256 = sha256
        self.locator = locator
        self.covered_class = covered_class
        self.sketched = sketched.copy()
        self.second_sources = second_sources.copy()

    def replaced(self, name: String) -> Bool:
        for source in self.second_sources:
            if source.replaces == name and (
                source == primitive_root_source() or source == misiurewicz_fiber_source() or
                source == periodic_replacement_source()
            ):
                return True
        return False

    def rests_on_sketch(self) -> Bool:
        """No second source gives the statement itself, and some sketched lemma has none either."""
        if self.replaced(self.locator):
            return False
        for lemma in self.sketched:
            if not self.replaced(lemma):
                return True
        return False

    def __eq__(self, other: Self) -> Bool:
        return (
            self.version == other.version and self.sha256 == other.sha256 and self.locator == other.locator and
            self.covered_class == other.covered_class and self.sketched == other.sketched and
            self.second_sources == other.second_sources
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


struct PortraitType(ImplicitlyCopyable, Equatable):
    """Orbit period, ray period and rays per orbit point of an orbit portrait."""
    var orbit_period: Int
    var ray_period: Int
    var valence: Int

    def __init__(out self, orbit_period: Int, ray_period: Int, valence: Int):
        self.orbit_period = orbit_period
        self.ray_period = ray_period
        self.valence = valence

    def __eq__(self, other: Self) -> Bool:
        return (
            self.orbit_period == other.orbit_period and self.ray_period == other.ray_period and
            self.valence == other.valence
        )

    def __ne__(self, other: Self) -> Bool:
        return not self == other

    def primitive_or_satellite(self) -> Bool:
        """The two cases that exist besides the zero portrait of ray period one."""
        var primitive = self.ray_period == self.orbit_period and self.valence == 2
        var satellite = self.ray_period > self.orbit_period and self.valence * self.orbit_period == self.ray_period
        return primitive or satellite or self == PortraitType(1, 1, 1)


def portrait_type(p: RootPair) -> PortraitType:
    """The type of the portrait a valid pair generates; (0, 1) names the zero portrait."""
    if p.period == 1:
        return PortraitType(1, 1, 1)
    var classes = _portrait_classes(_orbit(p.lo, p.den()), _orbit(p.hi, p.den()))
    return PortraitType(len(classes), p.period, len(classes[0]))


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


def portrait_statement() -> PinnedStatement:
    return PinnedStatement(
        PORTRAITS_VERSION, PORTRAITS_SHA256, "Thms. 1.2, 1.5, 2.4, Lemmas 2.6, 2.7, 6.1-6.3, Cors. 5.4, 5.5",
        "periodic parameter rays",
    )


def landing_statement(kind: Int) -> PinnedStatement:
    if kind == MISIUREWICZ:
        return PinnedStatement(
            RAYS_VERSION, RAYS_SHA256, "Thm. 1.1 (3), (4), proof of Lemma 4.1", "strictly preperiodic parameter rays"
        )
    return PinnedStatement(RAYS_VERSION, RAYS_SHA256, "Thm. 1.1 (1), (2)", "periodic parameter rays")


def primitive_root_source() -> SecondSource:
    return SecondSource("Lemma 5.1", PARABOLIC_SOURCE_VERSION, PARABOLIC_SOURCE_SHA256, "Lemmas 3.5, 3.6", "")


def misiurewicz_fiber_source() -> SecondSource:
    # T 2.15 supplies the cuts. T 2.18 supplies a basis for the same closed pieces.
    return SecondSource(
        "Thm. 6.4", MISIUREWICZ_SOURCE_VERSION, MISIUREWICZ_SOURCE_SHA256,
        "Lemma 2.15, Thm. 2.18", "Tan.closedAdapter, Tan.locate, Tan.singleton_iff",
    )


def periodic_replacement_source() -> SecondSource:
    # Pointwise replacement, weaker than the uniform assertion of F 6.2.
    return SecondSource(
        "Prop. 7.6 (periodic replacement)", MISIUREWICZ_SOURCE_VERSION, MISIUREWICZ_SOURCE_SHA256,
        "Lemmas 2.3, 2.10, 2.11, 2.12", "Step B, Tan.periodicBetween, Tan.periodicAt, Tan.replacePair",
    )


def trivial_fiber_statement(kind: Int) -> PinnedStatement:
    if kind == MISIUREWICZ:
        return PinnedStatement(
            FIBERS_VERSION, FIBERS_SHA256, "Thm. 6.4", "Misiurewicz parameters",
            ["Thm. 6.4"], [misiurewicz_fiber_source()],
        )
    if kind == CENTER:
        return PinnedStatement(FIBERS_VERSION, FIBERS_SHA256, "Prop. 3.3", "interiors of hyperbolic components")
    return PinnedStatement(
        FIBERS_VERSION, FIBERS_SHA256, "Cor. 5.3", "closures of hyperbolic components",
        ["Lemma 5.1"], [primitive_root_source()],
    )


def fiber_definition_statement() -> PinnedStatement:
    return PinnedStatement(
        FIBERS_VERSION, FIBERS_SHA256, "Defs. 3.1, 3.2, Cor. 5.3, Prop. 7.6",
        "roots, centers and Misiurewicz points of the Mandelbrot set",
        ["Lemma 5.1", "Thm. 6.4", "Prop. 7.6 (periodic replacement)"],
        [primitive_root_source(), misiurewicz_fiber_source(), periodic_replacement_source()],
    )


# --- instances ----------------------------------------------------------------


struct PortraitPayload(Copyable):
    """The two rays of `pair` land together at the root of one component, and pair with no other ray."""
    var statement: PinnedStatement
    var pair: RootPair
    var portrait: PortraitType

    def __init__(out self, statement: PinnedStatement, pair: RootPair, portrait: PortraitType):
        self.statement = statement.copy()
        self.pair = pair
        self.portrait = portrait

    def scope_checked(self) -> Bool:
        """`valid` replays the four portrait conditions and that the pair bounds the shortest arc."""
        return (
            self.statement == portrait_statement() and self.pair.valid() and
            self.portrait == portrait_type(self.pair) and self.portrait.primitive_or_satellite()
        )

    def admissible(self) -> Bool:
        return _portrait_import(self.scope_checked())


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
        if kind != MISIUREWICZ and not portrait_payload(self.representative.pair).admissible():
            return False
        if self.conclusion == LANDING:
            # No ray lands at a center.
            return kind != CENTER and self.statement == landing_statement(kind)
        return (
            self.conclusion == TRIVIAL_FIBER and self.statement == trivial_fiber_statement(kind) and
            not self.statement.rests_on_sketch()
        )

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

    def naming_imports_checked(self) -> Bool:
        """Each name denotes one parameter: by its orbit portrait, or by the landing of its ray."""
        for x in [self.first, self.second]:
            var named = landing_payload(x).admissible() if x.kind == MISIUREWICZ else portrait_payload(x.pair).admissible()
            if not named:
                return False
            if x.kind == MISIUREWICZ and not trivial_fiber_payload(x).admissible():
                return False
        return True

    def admits_replacement(self, cuts: List[TanCut]) -> Bool:
        """Bind the closed-side derivation to this ordered pair and its actual periodic witness."""
        if self.claim.verdict != SEPARATED or not self.admissible():
            return False
        if not replacement_replays(cuts, self.first, self.second, self.claim.witness):
            return False
        return self._cut_imports(cuts)

    def admits_via_landing(self, cuts: List[TanCut], auxiliary: List[TanCut]) -> Bool:
        """The second scan separates the center from the first hit's actual landing."""
        if self.claim.verdict != SEPARATED or not self.admissible():
            return False
        var i = closed_side_scan(cuts, self.first, self.second)
        if i < 0 or cuts[i].periodic or not self._cut_imports(cuts):
            return False
        var q = cuts[i].landing()
        var j = closed_side_scan(auxiliary, self.first, q)
        if j < 0 or not self._cut_imports(auxiliary):
            return False
        # Step B at whichever of the two Misiurewicz points lies inside.
        # The first claim and the intermediate claim must use the same pair.
        var inner = self.first
        var other = q
        if auxiliary[j]._side(q) == INSIDE:
            inner = q
            other = self.first
        var middle = FiberRelationPayload(self.statement, inner, other, self.claim)
        return middle.admits_replacement([auxiliary[j]])

    def _cut_imports(self, cuts: List[TanCut]) -> Bool:
        for cut in cuts:
            if not landing_payload(cut.landing()).admissible():
                return False
            if not cut.periodic and not landing_payload(Representative(cut.hi)).admissible():
                return False
        return True

    def separator_import_checked(self) -> Bool:
        """The rays of a separating pair need their own landing import."""
        if self.claim.verdict != SEPARATED:
            return True
        var p = self.claim.witness
        if not landing_payload(Representative(ROOT, p)).admissible():
            return False
        # A supplied periodic witness needs no approximation. Replay the
        # strict side test in either orientation with a Misiurewicz center.
        if self.first.kind == MISIUREWICZ:
            return replacement_replays([TanCut(p)], self.first, self.second, p)
        if self.second.kind == MISIUREWICZ:
            return replacement_replays([TanCut(p)], self.second, self.first, p)
        return True

    def scope_checked(self) -> Bool:
        return (
            self.statement == fiber_definition_statement() and not self.statement.rests_on_sketch() and
            replays(self.claim, self.first, self.second) and
            self.naming_imports_checked() and
            self.separator_import_checked()
        )

    def admissible(self) -> Bool:
        return _fiber_definition_import(self.scope_checked(), self.claim.verdict == UNRESOLVED)


def portrait_payload(p: RootPair) -> PortraitPayload:
    return PortraitPayload(portrait_statement(), p, portrait_type(p) if p.valid() else PortraitType(0, 0, 0))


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


def _portrait_import(checked: Bool) -> Bool:
    return _import(
        _record(
            "OrbitPortraitRayPairing", ImportConclusionKind.orbit_portrait_ray_pairing(),
            ImportStrengthClass.classical_local(), checked,
        ),
        TheoremTagPayload(
            "OrbitPortraitRayPairing", AssumptionPayloadKind.orbit_portrait(),
            PayloadConclusionKind.ray_pairing(), PayloadStrengthClass.local_landing(),
            checked, True, True, True, True, False, False,
        ),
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


def tan_direct_smoke() -> Bool:
    var m = Representative(RayAddr(1, 2))
    var x = Representative(RayAddr(9, 56))
    var s = TanCut(RayAddr(5, 12), RayAddr(7, 12))
    var b = RootPair(1, 2, 2)
    var a = RootPair(3, 4, 3)
    var statement = fiber_definition_statement()
    var shrink = FiberRelationPayload(statement, m, x, Separation(SEPARATED, a))
    var expand = FiberRelationPayload(statement, x, m, Separation(SEPARATED, b))
    if not (shrink.admits_replacement([s]) and expand.admits_replacement([s])):
        return False
    if not shrink.admits_replacement([TanCut(a)]) or shrink.admits_replacement([TanCut(b)]):
        return False
    # Both periodic witnesses separate, but the wrong nesting cannot replay.
    if FiberRelationPayload(statement, m, x, Separation(SEPARATED, b)).admits_replacement([s]):
        return False
    if FiberRelationPayload(statement, x, m, Separation(SEPARATED, a)).admits_replacement([s]):
        return False
    # A periodic pair through the target does not separate it.
    if FiberRelationPayload(statement, x, Representative(ROOT, b), Separation(SEPARATED, b)).admits_replacement([s]):
        return False
    var q = TanCut(RayAddr(9, 56), RayAddr(11, 56))
    # Auxiliary scan in each orientation, including a periodic witness
    # disjoint from the first cut and an instance at the period cap.
    var sixth = Representative(RayAddr(1, 6))
    var via_center = FiberRelationPayload(statement, m, sixth, Separation(SEPARATED, a))
    if not via_center.admits_via_landing([q], [s]) or via_center.admits_replacement([q]):
        return False
    if via_center.admits_via_landing([q], [q]) or via_center.admits_via_landing([q], []):
        return False
    var tight = TanCut(RayAddr(211, 504), RayAddr(293, 504))
    var via_landing = FiberRelationPayload(statement, x, m, Separation(SEPARATED, RootPair(53, 74, 7)))
    if not via_landing.admits_via_landing([tight], [s]):
        return False
    if via_landing.admits_via_landing([tight], [TanCut(a)]):
        return False
    var third_ray = Representative(RayAddr(15, 56))
    if closed_side_scan([q], m, third_ray) != RETAINED or closed_side_scan([q], third_ray, m) != INVALID_CUTS:
        return False
    if closed_side_scan([s], x, Representative(s.hi)) != RETAINED:
        return False
    if closed_side_scan([], m, x) != INVALID_CUTS or closed_side_scan([s, s], m, x) != INVALID_CUTS:
        return False
    # A malformed or inactive later wall invalidates even an earlier hit.
    if shrink.admits_replacement([s, TanCut(RayAddr(1, 514), RayAddr(3, 514))]):
        return False
    if shrink.admits_replacement([s, TanCut(b)]) or shrink.admits_replacement([TanCut(s.hi, s.lo)]):
        return False
    # Reject omissions, substitutions and stale adapter bindings even with a valid pair.
    for j in range(3):
        var missing = statement.copy()
        _ = missing.second_sources.pop(j)
        if not missing.rests_on_sketch() or FiberRelationPayload(missing, m, x, shrink.claim).admissible():
            return False
    for old in ["Lemma 2.15", "Thm. 2.18", "Lemmas 2.2-2.6"]:
        var incomplete = statement.copy()
        incomplete.second_sources[1].locator = old
        if not incomplete.rests_on_sketch() or FiberRelationPayload(incomplete, m, x, shrink.claim).admissible():
            return False
    var stale = statement.copy()
    stale.second_sources[2].own_steps = "Step B, Step C"
    if not stale.rests_on_sketch() or FiberRelationPayload(stale, m, x, shrink.claim).admissible():
        return False
    var wrong = trivial_fiber_statement(MISIUREWICZ)
    wrong.second_sources[0].sha256 = FIBERS_SHA256
    return wrong.rests_on_sketch() and not RepresentativePayload(
        TRIVIAL_FIBER, wrong, m, naming_ray_type(m)
    ).admissible()


def representative_payload_instances_smoke() -> Bool:
    if not tan_direct_smoke():
        return False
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
    # Portraits: zero, satellite, primitive, and a satellite of valence three.
    if portrait_type(RootPair(0, 1, 1)) != PortraitType(1, 1, 1) or portrait_type(basilica) != PortraitType(1, 2, 2):
        return False
    if portrait_type(RootPair(3, 4, 3)) != PortraitType(3, 3, 2) or portrait_type(RootPair(1, 2, 3)) != PortraitType(1, 3, 3):
        return False
    for p in [RootPair(0, 1, 1), basilica, RootPair(3, 4, 3), RootPair(1, 2, 3)]:
        if not portrait_payload(p).admissible():
            return False
    # Rejected: rays of one portrait that do not bound its shortest arc, a wrong type, another source.
    if portrait_payload(RootPair(1, 4, 3)).admissible():
        return False
    if PortraitPayload(portrait_statement(), basilica, PortraitType(2, 2, 2)).admissible():
        return False
    if PortraitPayload(landing_statement(ROOT), basilica, PortraitType(1, 2, 2)).admissible():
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
    # The sketch flag follows from the second sources: none is left, and dropping one restores it.
    for statement in [trivial_fiber_statement(ROOT), trivial_fiber_statement(MISIUREWICZ), fiber_definition_statement()]:
        var stripped = statement.copy()
        _ = stripped.second_sources.pop()
        if statement.rests_on_sketch() or not stripped.rests_on_sketch() or stripped == statement:
            return False
    # Rejected: a statement without the second source it needs.
    var unsupported = trivial_fiber_statement(MISIUREWICZ)
    unsupported.second_sources = []
    if RepresentativePayload(TRIVIAL_FIBER, unsupported, branch, RayType(3, 3)).admissible():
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
