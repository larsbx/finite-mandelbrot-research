# root_separation.mojo
#
# Roots of hyperbolic components: separated by a periodic ray pair, or in the
# closure of one component. Ray pairs alone do not give the classical fibers;
# the closure clause is what they miss. Statement, proof and sources:
# docs/C1_fiber_separator_family.md.
#
# Machine-integer arithmetic. Ray periods are at most MAX_RAY_PERIOD, so every
# denominator is below 2^7. Beyond the bound the answer is a refusal.

from c1.separator.two_ray_catalogue import _orbit, _periodic_co_landing, _portrait_classes

comptime MAX_RAY_PERIOD = 7

comptime REFUSED = 0
comptime SAME_ROOT = 1
comptime COMMON_CLOSURE = 2
comptime SEPARATED = 3
comptime UNRESOLVED = 4


struct RootPair(ImplicitlyCopyable, Equatable):
    """The root whose rays are lo/den and hi/den, den = 2^period - 1; (0, 1) for period one."""
    var lo: Int
    var hi: Int
    var period: Int

    def __init__(out self, lo: Int, hi: Int, period: Int):
        self.lo = lo
        self.hi = hi
        self.period = period

    def __eq__(self, other: Self) -> Bool:
        return self.lo == other.lo and self.hi == other.hi and self.period == other.period

    def __ne__(self, other: Self) -> Bool:
        return not self == other

    def den(self) -> Int:
        return (1 << self.period) - 1

    def valid(self) -> Bool:
        if self.period < 1 or self.period > MAX_RAY_PERIOD:
            return False
        if self.period == 1:
            return self.lo == 0 and self.hi == 1
        if not (0 < self.lo and self.lo < self.hi and self.hi < self.den()):
            return False
        return len(_orbit(self.lo, self.den())) == self.period and _periodic_co_landing(self.lo, self.hi, self.den())

    def encloses(self, other: Self) -> Bool:
        return (
            self != other
            and self.lo * other.den() <= other.lo * self.den()
            and other.hi * self.den() <= self.hi * other.den()
        )


struct RootSeparation(ImplicitlyCopyable):
    """`witness` is meaningful only when `verdict` is SEPARATED."""
    var verdict: Int
    var witness: RootPair

    def __init__(out self, verdict: Int, witness: RootPair):
        self.verdict = verdict
        self.witness = witness


def root_pairs(period: Int) -> List[RootPair]:
    """Every root of exact ray period `period`, by ascending first ray; empty beyond the bound."""
    var out = List[RootPair]()
    if period < 1 or period > MAX_RAY_PERIOD:
        return out^
    if period == 1:
        out.append(RootPair(0, 1, 1))
        return out^
    var den = (1 << period) - 1
    for lo in range(1, den):
        if len(_orbit(lo, den)) != period:
            continue
        for hi in range(lo + 1, den):
            if _periodic_co_landing(lo, hi, den):
                out.append(RootPair(lo, hi, period))
                break
    return out^


def components_at(p: RootPair) -> List[RootPair]:
    """Components, named by their roots, whose closure contains the root p."""
    var out = List[RootPair]()
    out.append(p)
    if p.period == 1:
        return out^
    var orbit_period = len(_portrait_classes(_orbit(p.lo, p.den()), _orbit(p.hi, p.den())))
    if orbit_period == p.period:
        return out^
    # Root pairs of one period are nested or disjoint, so the last to start is the narrowest around p.
    var parent = p
    for r in root_pairs(orbit_period):
        if r.encloses(p):
            parent = r
    out.append(parent)
    return out^


def root_separation(p: RootPair, q: RootPair, bound: Int) -> RootSeparation:
    """Separating pairs of ray period at most `bound` are tried, the least period first."""
    if not (p.valid() and q.valid()) or bound < 1 or bound > MAX_RAY_PERIOD:
        return RootSeparation(REFUSED, p)
    if p == q:
        return RootSeparation(SAME_ROOT, p)
    var at_q = components_at(q)
    for component in components_at(p):
        if component in at_q:
            return RootSeparation(COMMON_CLOSURE, p)
    for period in range(1, bound + 1):
        for r in root_pairs(period):
            if r != p and r != q and r.encloses(p) != r.encloses(q):
                return RootSeparation(SEPARATED, r)
    return RootSeparation(UNRESOLVED, p)


# --- non-claims ---------------------------------------------------------------


def ray_pair_non_separation_is_the_fiber_relation() -> Bool:
    return False


def unresolved_means_same_fiber() -> Bool:
    return False


# --- smoke --------------------------------------------------------------------


def root_separation_smoke() -> Bool:
    var rabbit = RootPair(1, 2, 3)
    var basilica = RootPair(1, 2, 2)
    var doubled = RootPair(6, 9, 4)
    var airplane = RootPair(3, 4, 3)
    # Non-separation by ray pairs is not transitive: the basilica root is the hinge.
    if root_separation(rabbit, basilica, 6).verdict != COMMON_CLOSURE:
        return False
    if root_separation(basilica, doubled, 6).verdict != COMMON_CLOSURE:
        return False
    var apart = root_separation(rabbit, doubled, 6)
    if apart.verdict != SEPARATED or apart.witness != basilica:
        return False
    # A primitive root inside a wake is separated from the root of that wake.
    if root_separation(basilica, airplane, 3).verdict != UNRESOLVED:
        return False
    if root_separation(basilica, airplane, 4).verdict != SEPARATED:
        return False
    if root_separation(rabbit, rabbit, 6).verdict != SAME_ROOT:
        return False
    # Refusals: not a co-landing pair, wrong exact period, beyond the bound.
    if root_separation(RootPair(1, 4, 3), basilica, 6).verdict != REFUSED:
        return False
    if root_separation(RootPair(5, 10, 4), basilica, 6).verdict != REFUSED:
        return False
    if root_separation(rabbit, basilica, MAX_RAY_PERIOD + 1).verdict != REFUSED:
        return False
    return not (ray_pair_non_separation_is_the_fiber_relation() or unresolved_means_same_fiber())
