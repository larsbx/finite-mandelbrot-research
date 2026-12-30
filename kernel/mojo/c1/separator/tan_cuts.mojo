# Finite consequences of the Tan adapter. A cut list is a supplied finite
# witness. Its occurrence in a shrinking analytic family is not inferred.
# Validated denominators are at most 512, including the smaller RootPair
# bound. Products in strict order tests are at most 512 * 512.

from c1.separator.component_roots import RootPair
from c1.separator.representative_separation import (
    INSIDE, MISIUREWICZ, ON_SEPARATOR, OUTSIDE, ROOT, Representative, separates, side,
)
from c1.separator.two_ray_catalogue import co_landing
from dynamics.ray_address import RayAddr, same_ray_addr

comptime INVALID_CUTS = -2
comptime RETAINED = -1


def _lt(a: RayAddr, b: RayAddr) -> Bool:
    return a.num * b.den < b.num * a.den


struct TanCut(ImplicitlyCopyable):
    """Either a periodic root pair or two normalized strictly preperiodic rays."""
    var periodic: Bool
    var pair: RootPair
    var lo: RayAddr
    var hi: RayAddr

    def __init__(out self, pair: RootPair):
        self.periodic = True
        self.pair = pair
        # Invalid periods must never reach the shift in den().
        var den = pair.den() if pair.valid() else 1
        self.lo = RayAddr(pair.lo, den)
        self.hi = RayAddr(pair.hi, den)

    def __init__(out self, lo: RayAddr, hi: RayAddr):
        self.periodic = False
        self.pair = RootPair(0, 1, 1)
        self.lo = lo
        self.hi = hi

    def valid(self) -> Bool:
        if self.periodic:
            # The period-one convention names a single ray.
            return (
                self.pair.valid() and self.pair.period > 1 and
                same_ray_addr(self.lo, RayAddr(self.pair.lo, self.pair.den())) and
                same_ray_addr(self.hi, RayAddr(self.pair.hi, self.pair.den()))
            )
        return (
            self.pair == RootPair(0, 1, 1) and self.lo.den % 2 == 0 and self.hi.den % 2 == 0 and
            co_landing(self.lo, self.hi).co_landing and _lt(self.lo, self.hi)
        )

    def landing(self) -> Representative:
        return Representative(ROOT, self.pair) if self.periodic else Representative(self.lo)

    def _side(self, x: Representative) -> Int:
        """After validation. A third access to the same landing is on the cut."""
        if self.periodic:
            return side(self.pair, x)
        var t = x.ray
        if x.kind == MISIUREWICZ:
            if same_ray_addr(t, self.lo) or co_landing(self.lo, t).co_landing:
                return ON_SEPARATOR
        else:
            # A preperiodic pair misses the entire component closure.
            t = RayAddr(x.pair.lo, x.pair.den())
        return INSIDE if _lt(self.lo, t) and _lt(t, self.hi) else OUTSIDE


def closed_side_scan(cuts: List[TanCut], m: Representative, x: Representative) -> Int:
    """Validate every wall, then return the first strict exclusion or RETAINED."""
    if len(cuts) == 0 or m.kind != MISIUREWICZ or not m.valid() or not x.valid():
        return INVALID_CUTS
    for cut in cuts:
        if not cut.valid() or cut._side(m) == ON_SEPARATOR:
            return INVALID_CUTS
    # Each other landing must be strictly on the retained side. Distinct
    # co-landing pairs cannot cross. This also rejects duplicate landings.
    for i in range(len(cuts)):
        for j in range(len(cuts)):
            if i != j and cuts[i]._side(cuts[j].landing()) != cuts[i]._side(m):
                return INVALID_CUTS
    for i in range(len(cuts)):
        var sx = cuts[i]._side(x)
        if sx != ON_SEPARATOR and sx != cuts[i]._side(m):
            return i
    return RETAINED


def replacement_replays(cuts: List[TanCut], m: Representative, x: Representative, p: RootPair) -> Bool:
    """A periodic cut stays fixed. Otherwise shrink around m or expand around the cut."""
    var index = closed_side_scan(cuts, m, x)
    if index < 0 or not p.valid() or p.period == 1 or not separates(p, m, x):
        return False
    var old = cuts[index]
    if old.periodic:
        return old.pair == p
    var lo = RayAddr(p.lo, p.den())
    var hi = RayAddr(p.hi, p.den())
    if old._side(m) == INSIDE:
        return _lt(old.lo, lo) and _lt(hi, old.hi) and side(p, m) == INSIDE
    return _lt(lo, old.lo) and _lt(old.hi, hi) and side(p, m) == OUTSIDE
