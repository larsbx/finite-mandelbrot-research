# representative_separation.mojo
#
# Three kinds of finite representative of a parameter (component root, component
# center, Misiurewicz point), the side of a periodic ray pair each one lies on,
# and the fiber relation between two of them. Ray pairs alone do not give the
# classical fibers; the closure clause is what they miss. Statements, proofs and
# sources: docs/C1_fiber_separator_family.md.

from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair, components_at, root_pairs
from c1.separator.two_ray_catalogue import MAX_DENOMINATOR, co_landing
from dynamics.ray_address import RayAddr, same_ray_addr

comptime ROOT = 0
comptime CENTER = 1
comptime MISIUREWICZ = 2

comptime OUTSIDE = 0
comptime INSIDE = 1
comptime ON_SEPARATOR = 2

comptime REFUSED = 0
comptime SAME_POINT = 1
comptime COMMON_CLOSURE = 2
comptime SEPARATED = 3
comptime UNRESOLVED = 4


struct Representative(ImplicitlyCopyable):
    """`pair` names the component of a root or center; `ray` is one ray of a Misiurewicz point."""
    var kind: Int
    var pair: RootPair
    var ray: RayAddr

    def __init__(out self, kind: Int, pair: RootPair):
        self.kind = kind
        self.pair = pair
        self.ray = RayAddr(0, 1)

    def __init__(out self, ray: RayAddr):
        self.kind = MISIUREWICZ
        self.pair = RootPair(0, 1, 1)
        self.ray = ray

    def valid(self) -> Bool:
        if self.kind == MISIUREWICZ:
            return self.ray.normalized() and self.ray.den % 2 == 0 and self.ray.den <= MAX_DENOMINATOR
        return (self.kind == ROOT or self.kind == CENTER) and self.pair.valid()


struct SeparatorPrefix(Movable):
    """Every periodic ray pair of ray period at most `bound`, the least period first."""
    var pairs: List[RootPair]

    def __init__(out self, bound: Int):
        self.pairs = List[RootPair]()
        if bound <= MAX_RAY_PERIOD:
            for period in range(1, bound + 1):
                for r in root_pairs(period):
                    self.pairs.append(r)


struct Separation(ImplicitlyCopyable):
    """`witness` is meaningful only when `verdict` is SEPARATED."""
    var verdict: Int
    var witness: RootPair

    def __init__(out self, verdict: Int, witness: RootPair):
        self.verdict = verdict
        self.witness = witness


def side(r: RootPair, x: Representative) -> Int:
    """The side of the ray pair r on which a valid x lies; the wake of r is INSIDE."""
    if x.kind == MISIUREWICZ:
        var after = r.lo * x.ray.den < x.ray.num * r.den()
        var before = x.ray.num * r.den() < r.hi * x.ray.den
        return INSIDE if after and before else OUTSIDE
    if r == x.pair:
        return ON_SEPARATOR if x.kind == ROOT else INSIDE
    return INSIDE if r.encloses(x.pair) else OUTSIDE


def closures_containing(x: Representative) -> List[RootPair]:
    """The hyperbolic components, named by their roots, whose closure contains a valid x."""
    if x.kind == ROOT:
        return components_at(x.pair)
    var out = List[RootPair]()
    if x.kind == CENTER:
        out.append(x.pair)
    return out^


def same_point(x: Representative, y: Representative) -> Bool:
    if x.kind != y.kind:
        return False
    if x.kind == MISIUREWICZ:
        return same_ray_addr(x.ray, y.ray) or co_landing(x.ray, y.ray).co_landing
    return x.pair == y.pair


def common_closure(x: Representative, y: Representative) -> Bool:
    var at_y = closures_containing(y)
    for component in closures_containing(x):
        if component in at_y:
            return True
    return False


def separates(r: RootPair, x: Representative, y: Representative) -> Bool:
    var a = side(r, x)
    var b = side(r, y)
    return a != ON_SEPARATOR and b != ON_SEPARATOR and a != b


def separation(x: Representative, y: Representative, prefix: SeparatorPrefix) -> Separation:
    var none = RootPair(0, 1, 1)
    if not (x.valid() and y.valid()) or len(prefix.pairs) == 0:
        return Separation(REFUSED, none)
    if same_point(x, y):
        return Separation(SAME_POINT, none)
    if common_closure(x, y):
        return Separation(COMMON_CLOSURE, none)
    for r in prefix.pairs:
        if separates(r, x, y):
            return Separation(SEPARATED, r)
    return Separation(UNRESOLVED, none)


def replays(claim: Separation, x: Representative, y: Representative) -> Bool:
    """The claimed relation holds, checked from its witness without a search. UNRESOLVED never replays."""
    if not (x.valid() and y.valid()):
        return False
    if claim.verdict == SAME_POINT:
        return same_point(x, y)
    if claim.verdict == COMMON_CLOSURE:
        return common_closure(x, y) and not same_point(x, y)
    return claim.verdict == SEPARATED and claim.witness.valid() and separates(claim.witness, x, y)


# --- the fiber relation on these representatives ------------------------------


def certifies_same_fiber(verdict: Int) -> Bool:
    return verdict == SAME_POINT


def certifies_different_fibers(verdict: Int) -> Bool:
    """A common closure certifies it too: points of a closed component have trivial fibers."""
    return verdict == SEPARATED or verdict == COMMON_CLOSURE


# --- non-claims ---------------------------------------------------------------


def ray_pair_non_separation_is_the_fiber_relation() -> Bool:
    return False


def unresolved_means_same_fiber() -> Bool:
    return False


def covers_every_parameter() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def representative_separation_smoke() -> Bool:
    var prefix = SeparatorPrefix(4)
    var basilica = RootPair(1, 2, 2)
    var rabbit = RootPair(1, 2, 3)
    var doubled = RootPair(6, 9, 4)
    var root = Representative(ROOT, basilica)
    # Non-separation by ray pairs is not transitive: the basilica root is the hinge.
    if separation(Representative(ROOT, rabbit), root, prefix).verdict != COMMON_CLOSURE:
        return False
    if separation(root, Representative(ROOT, doubled), prefix).verdict != COMMON_CLOSURE:
        return False
    var apart = separation(Representative(ROOT, rabbit), Representative(ROOT, doubled), prefix)
    if apart.verdict != SEPARATED or apart.witness != basilica:
        return False
    # The same pair passes through the root but not through the center.
    if side(basilica, root) != ON_SEPARATOR or side(basilica, Representative(CENTER, basilica)) != INSIDE:
        return False
    if separation(root, Representative(CENTER, basilica), prefix).verdict != COMMON_CLOSURE:
        return False
    # Rays 9/56, 11/56, 15/56 name one Misiurewicz point; 1/2 is another, in the period-two wake.
    var branch = Representative(RayAddr(9, 56))
    var tip = Representative(RayAddr(1, 2))
    if separation(branch, Representative(RayAddr(15, 56)), prefix).verdict != SAME_POINT:
        return False
    if side(basilica, branch) != OUTSIDE or side(basilica, tip) != INSIDE:
        return False
    if separation(branch, tip, prefix).verdict != SEPARATED:
        return False
    # The airplane root needs a pair of period four to leave the basilica root.
    var airplane = Representative(ROOT, RootPair(3, 4, 3))
    if separation(root, airplane, SeparatorPrefix(3)).verdict != UNRESOLVED:
        return False
    if separation(root, airplane, prefix).verdict != SEPARATED:
        return False
    # Refusals: a periodic ray, unnormalized, not a pair, wrong exact period, empty or excessive prefix.
    if separation(Representative(RayAddr(1, 3)), tip, prefix).verdict != REFUSED:
        return False
    if separation(Representative(RayAddr(2, 4)), tip, prefix).verdict != REFUSED:
        return False
    if separation(Representative(ROOT, RootPair(1, 4, 3)), tip, prefix).verdict != REFUSED:
        return False
    if separation(Representative(CENTER, RootPair(5, 10, 4)), tip, prefix).verdict != REFUSED:
        return False
    if separation(root, tip, SeparatorPrefix(0)).verdict != REFUSED:
        return False
    if separation(root, tip, SeparatorPrefix(MAX_RAY_PERIOD + 1)).verdict != REFUSED:
        return False
    if certifies_same_fiber(UNRESOLVED) or certifies_different_fibers(UNRESOLVED) or certifies_same_fiber(COMMON_CLOSURE):
        return False
    return not (
        ray_pair_non_separation_is_the_fiber_relation() or unresolved_means_same_fiber() or covers_every_parameter()
    )
