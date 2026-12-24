# component_roots.mojo
#
# Hyperbolic components named by the periodic ray pair at their root, and the
# components whose closure contains a given root. Statements and sources:
# docs/C1_fiber_separator_family.md.
#
# Machine-integer arithmetic. Ray periods are at most MAX_RAY_PERIOD, so every
# denominator is below 2^7. Beyond the bound the answer is a refusal.

from c1.separator.two_ray_catalogue import _orbit, _periodic_co_landing, _portrait_classes

comptime MAX_RAY_PERIOD = 7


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
