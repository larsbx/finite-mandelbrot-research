# box_side.mojo
#
# The side of a periodic parameter ray pair on which a whole disc of parameters
# lies. Both dynamic rays are enclosed by discs, uniformly in the parameter, and
# pulled back until repelling cycles catch them. Statement and proof:
# docs/C1_box_side_certificates.md.
#
# Machine integers in units of 2^-22. Discs lie within |z| < 2^9 and parameters
# within |c| <= 9/4. No intermediate value reaches 2^62: the bound is derived in
# the note and tests/test_C1_box_side.py measures it. Anything undecided is
# UNRESOLVED.

from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair

comptime UNIT = 1 << 22
comptime CIRCLE_SLACK = 32
comptime MAX_LEVELS = 80

comptime UNRESOLVED_SIDE = 0
comptime INSIDE_WAKE = 1
comptime OUTSIDE_WAKE = 2


struct Disc(ImplicitlyCopyable):
    """Closed disc; center and radius in units of 1/UNIT."""
    var x: Int
    var y: Int
    var r: Int

    def __init__(out self, x: Int, y: Int, r: Int):
        self.x = x
        self.y = y
        self.r = r

    def __neg__(self) -> Self:
        return Self(-self.x, -self.y, self.r)

    def distance_squared(self, other: Self) -> Int:
        return (self.x - other.x) * (self.x - other.x) + (self.y - other.y) * (self.y - other.y)

    def disjoint(self, other: Self) -> Bool:
        return self.distance_squared(other) > (self.r + other.r) * (self.r + other.r)

    def inside(self, other: Self) -> Bool:
        """Lies in the interior of `other`."""
        return other.r > self.r and self.distance_squared(other) < (other.r - self.r) * (other.r - self.r)


struct BoxSide(ImplicitlyCopyable):
    """The verdict and the level of the rays at which it was reached."""
    var side: Int
    var level: Int

    def __init__(out self, side: Int, level: Int):
        self.side = side
        self.level = level


comptime Row = List[Disc]
comptime Ray = List[Row]


def floor_sqrt(n: Int) -> Int:
    if n <= 0:
        return 0
    var x = 1
    while x * x <= n >> 2:
        x <<= 1
    x <<= 1
    while True:
        var y = (x + n // x) >> 1
        if y >= x:
            return x
        x = y


def ceil_sqrt(n: Int) -> Int:
    return floor_sqrt(n - 1) + 1 if n > 0 else 0


def covering(x: Int, y: Int, half: Int) -> Disc:
    """A disc containing the square of half-width `half` around (x, y)."""
    return Disc(x, y, (3 * half + 1) // 2)


def root_disc(d: Disc, c: Disc) -> Optional[Disc]:
    """A disc s without 0 such that, for z in d and q in c, z - q has one square root in s and one in -s."""
    var mx = d.x - c.x
    var my = d.y - c.y
    var h = floor_sqrt(mx * mx + my * my)
    var large = floor_sqrt((h + abs(mx)) * UNIT // 2)
    if large == 0:
        return None
    var small = my * UNIT // (2 * large)
    var x = large if mx >= 0 else small
    var y = small if mx >= 0 else large
    var ex = x * x - y * y - mx * UNIT
    var ey = 2 * x * y - my * UNIT
    var low = floor_sqrt(x * x + y * y)
    var rest = low * low - (d.r + c.r) * UNIT - ceil_sqrt(ex * ex + ey * ey)
    if rest <= 0:
        return None
    return Disc(x, y, low - floor_sqrt(rest))


def pull_back(d: Disc, c: Disc, near: Disc) -> Optional[Disc]:
    """The branch of the square root that can meet `near`; None unless the other one cannot."""
    var s = root_disc(d, c)
    if not s:
        return None
    var t = s.value()
    if (-t).disjoint(near):
        return t
    if t.disjoint(near):
        return -t
    return None


def roots_of_unity(num: Int, period: Int) -> Row:
    """Discs around exp(2 pi i 2^k num / (2^period - 1)), identified by squaring and by half-planes; empty on failure."""
    var out = Row()
    for _ in range(period):
        out.append(Disc(0, 0, 0))
    var z = Disc(0, UNIT, 0)
    for k in range(40 * period - 1, -1, -1):
        var s = root_disc(z, Disc(0, 0, 0))
        if not s:
            return Row()
        var t = s.value()
        if (t.y >= 0) != _upper(num, period, k % period):
            t = -t
        z = Disc(t.x, t.y, 0)
        out[k % period] = Disc(z.x, z.y, CIRCLE_SLACK)
    for k in range(period):
        var s = root_disc(out[(k + 1) % period], Disc(0, 0, 0))
        if not s or not (s.value().inside(out[k]) or (-s.value()).inside(out[k])):
            return Row()
        if abs(out[k].y) <= out[k].r or (out[k].y > 0) != _upper(num, period, k):
            return Row()
    return out^


def _upper(num: Int, period: Int, k: Int) -> Bool:
    return (num >> (period - 1 - k)) & 1 == 0


def level_radii() -> List[Int]:
    """Increasing from 16 to 256 = 16^2."""
    var steps: List[Int] = [UNIT]
    var root = 2 * UNIT
    for _ in range(3):
        root = floor_sqrt(root * UNIT)
        var finer = List[Int]()
        for w in steps:
            finer.append(w)
            finer.append(w * root // UNIT)
        steps = finer^
    var out = List[Int]()
    for k in range(4):
        for w in steps:
            out.append((16 * w) << k)
    out.append(256 * UNIT)
    return out^


def outer_level(num: Int, period: Int) -> Ray:
    var out = Ray()
    var rho = level_radii()
    for z in roots_of_unity(num, period):
        var row = Row()
        for j in range(len(rho) - 1):
            var middle = (rho[j] + rho[j + 1]) // 2
            row.append(Disc(
                middle * z.x // UNIT, middle * z.y // UNIT,
                (rho[j + 1] - rho[j]) // 2 + rho[j + 1] // 40 + rho[j + 1] * CIRCLE_SLACK // UNIT + 4,
            ))
        out.append(row^)
    return out^


def next_level(ray: Ray, c: Disc) -> Ray:
    """One level closer to the Julia set; empty when a branch is not certified."""
    var out = Ray()
    for k in range(len(ray)):
        var near = ray[k][0]
        ref above = ray[(k + 1) % len(ray)]
        var row = Row()
        for j in range(len(above) - 1, -1, -1):
            var d = pull_back(above[j], c, near)
            if not d:
                return Ray()
            near = d.value()
            row.append(near)
        row.reverse()
        out.append(row^)
    return out^


def holds(discs: Row, ray: Ray) -> Bool:
    for k in range(len(ray)):
        for e in ray[k]:
            if not e.inside(discs[k]):
                return False
    return True


def trap(ray: Ray, c: Disc, radius: Int) -> Row:
    """Discs around the landing points, each pulled back into the one before, that hold the level; empty on failure."""
    var first = Disc(ray[0][0].x, ray[0][0].y, radius)
    var out = Row()
    for _ in range(len(ray)):
        out.append(first)
    var d = first
    for k in range(len(ray) - 1, -1, -1):
        var pulled = pull_back(d, c, ray[k][0])
        if not pulled:
            return Row()
        d = pulled.value()
        if k > 0:
            out[k] = d
    if not (d.inside(first) and (-d).disjoint(first) and holds(out, ray)):
        return Row()
    return out^


def traps(ray: Ray, c: Disc) -> List[Row]:
    var out = List[Row]()
    for e in range(2, 16):
        var t = trap(ray, c, UNIT >> e)
        if len(t) > 0:
            out.append(t^)
    return out^


def box_side(pair: RootPair, c: Disc) -> BoxSide:
    """The side of `pair` on which every parameter in c lies. Period one is refused: its wake separates nothing."""
    if pair.period < 2 or not pair.valid() or c.r < 0 or c.r > 3 * UNIT or abs(c.x) > 3 * UNIT or abs(c.y) > 3 * UNIT:
        return BoxSide(UNRESOLVED_SIDE, 0)
    if ceil_sqrt(c.x * c.x + c.y * c.y) + c.r > 9 * UNIT // 4:
        return BoxSide(UNRESOLVED_SIDE, 0)
    var a = outer_level(pair.lo, pair.period)
    var b = outer_level(pair.hi, pair.period)
    for level in range(1, MAX_LEVELS + 1):
        a = next_level(a, c)
        b = next_level(b, c)
        if len(a) == 0 or len(b) == 0:
            return BoxSide(UNRESOLVED_SIDE, level)
        var at_a = traps(a, c)
        if len(at_a) == 0:
            continue
        for t in at_a:
            if holds(t, b):
                return BoxSide(INSIDE_WAKE, level)
        for t in traps(b, c):
            for s in at_a:
                if s[0].disjoint(t[0]):
                    return BoxSide(OUTSIDE_WAKE, level)
    return BoxSide(UNRESOLVED_SIDE, MAX_LEVELS)


def boxes_separated(pair: RootPair, c: Disc, q: Disc) -> Bool:
    """`pair` separates every parameter in c from every parameter in q."""
    var s = box_side(pair, c).side
    var t = box_side(pair, q).side
    return s != UNRESOLVED_SIDE and t != UNRESOLVED_SIDE and s != t


def box_sides_bear_on_residual_closure() -> Bool:
    return False


def box_side_smoke() -> Bool:
    var half = UNIT >> 12
    var basilica = RootPair(1, 2, 2)
    var rabbit = RootPair(1, 2, 3)
    var tip = covering(-2 * UNIT, 0, half)
    var i = covering(0, UNIT, half)
    if box_side(basilica, tip).side != INSIDE_WAKE or box_side(rabbit, tip).side != OUTSIDE_WAKE:
        return False
    if box_side(basilica, i).side != OUTSIDE_WAKE or box_side(rabbit, i).side != INSIDE_WAKE:
        return False
    if not boxes_separated(rabbit, tip, i) or boxes_separated(rabbit, tip, tip):
        return False
    # A disc meeting the separator is never decided: around -3/4, and across the ray pair.
    if box_side(basilica, covering(-3 * UNIT // 4, 0, half)).side != UNRESOLVED_SIDE:
        return False
    if box_side(basilica, covering(-3 * UNIT // 4, 0, UNIT // 2)).side != UNRESOLVED_SIDE:
        return False
    # Refused: a pair that is no root, the period-one pair, a disc outside the range.
    for p in [RootPair(1, 4, 3), RootPair(0, 1, 1)]:
        if box_side(p, tip).side != UNRESOLVED_SIDE:
            return False
    return box_side(basilica, covering(3 * UNIT, 0, half)).side == UNRESOLVED_SIDE and not box_sides_bear_on_residual_closure()
