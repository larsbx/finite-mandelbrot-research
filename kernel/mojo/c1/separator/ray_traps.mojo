# ray_traps.mojo
#
# Finite checker: integer records (x, y, r), their square roots and quadrance
# inequalities between them, iterated along the binary digits of a ray pair.
# It names no disc, wake or landing point. What a trap means for parameters is
# supplied by kernel/mojo/c1/bridge/box_side_adapter.mojo and
# docs/C1_box_side_certificates.md.
#
# Machine integers in units of 2^-22. No intermediate value reaches 2^62: the
# bound is derived in the note and tests/test_C1_box_side.py measures it.
# Anything undecided is UNDECIDED.

from c1.separator.component_roots import MAX_RAY_PERIOD, RootPair

comptime UNIT = 1 << 22
comptime UNIT_SLACK = 32
comptime MAX_LEVELS = 240

comptime UNDECIDED = 0
comptime COMMON_TRAP = 1
comptime TRAPS_APART = 2


struct Bound(ImplicitlyCopyable):
    """Integer center (x, y) and bound r, in units of 1/UNIT. Only the quadrance inequalities below use it."""
    var x: Int
    var y: Int
    var r: Int

    def __init__(out self, x: Int, y: Int, r: Int):
        self.x = x
        self.y = y
        self.r = r

    def __neg__(self) -> Self:
        return Self(-self.x, -self.y, self.r)

    def center_quadrance(self, other: Self) -> Int:
        return (self.x - other.x) * (self.x - other.x) + (self.y - other.y) * (self.y - other.y)

    def apart(self, other: Self) -> Bool:
        return self.center_quadrance(other) > (self.r + other.r) * (self.r + other.r)

    def refines(self, other: Self) -> Bool:
        """The bound of `other` exceeds self.r plus the root of the quadrance between the centers."""
        return other.r > self.r and self.center_quadrance(other) < (other.r - self.r) * (other.r - self.r)


struct TrapOutcome(ImplicitlyCopyable):
    """What the traps of two rays show, and the level at which they were found."""
    var kind: Int
    var level: Int

    def __init__(out self, kind: Int, level: Int):
        self.kind = kind
        self.level = level


comptime Row = List[Bound]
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


def root_bound(d: Bound, c: Bound) -> Optional[Bound]:
    """A record s with r below the length of its center, for the square roots of d - c up to sign."""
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
    return Bound(x, y, low - floor_sqrt(rest))


def pull_back(d: Bound, c: Bound, near: Bound) -> Optional[Bound]:
    """The branch of the square root that can meet `near`; None unless the other one cannot."""
    var s = root_bound(d, c)
    if not s:
        return None
    var t = s.value()
    if (-t).apart(near):
        return t
    if t.apart(near):
        return -t
    return None


def roots_of_unity(num: Int, period: Int) -> Row:
    """One record per binary rotation of num, closed under squaring, with signs of y read off the digits; empty on failure."""
    var out = Row()
    for _ in range(period):
        out.append(Bound(0, 0, 0))
    var z = Bound(0, UNIT, 0)
    for k in range(40 * period - 1, -1, -1):
        var s = root_bound(z, Bound(0, 0, 0))
        if not s:
            return Row()
        var t = s.value()
        if (t.y >= 0) != _upper(num, period, k % period):
            t = -t
        z = Bound(t.x, t.y, 0)
        out[k % period] = Bound(z.x, z.y, UNIT_SLACK)
    for k in range(period):
        var s = root_bound(out[(k + 1) % period], Bound(0, 0, 0))
        if not s or not (s.value().refines(out[k]) or (-s.value()).refines(out[k])):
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
            row.append(Bound(
                middle * z.x // UNIT, middle * z.y // UNIT,
                (rho[j + 1] - rho[j]) // 2 + rho[j + 1] // 40 + rho[j + 1] * UNIT_SLACK // UNIT + 4,
            ))
        out.append(row^)
    return out^


def next_level(ray: Ray, c: Bound) -> Ray:
    """The next level of square roots; empty when a sign is not certified."""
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


def holds(bounds: Row, ray: Ray) -> Bool:
    for k in range(len(ray)):
        for e in ray[k]:
            if not e.refines(bounds[k]):
                return False
    return True


def trap(ray: Ray, c: Bound, radius: Int) -> Row:
    """Records, each a square root of the next, that return refined after one cycle and hold the level; empty on failure."""
    var first = Bound(ray[0][0].x, ray[0][0].y, radius)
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
    if not (d.refines(first) and (-d).apart(first) and holds(out, ray)):
        return Row()
    return out^


def traps(ray: Ray, c: Bound) -> List[Row]:
    var out = List[Row]()
    for e in range(2, 16):
        var t = trap(ray, c, UNIT >> e)
        if len(t) > 0:
            out.append(t^)
    return out^


def trap_outcome(pair: RootPair, c: Bound) -> TrapOutcome:
    """Whether one trap holds a level of both rays of `pair`, or two traps apart hold one each. Period one is refused."""
    if pair.period < 2 or not pair.valid() or c.r < 0 or c.r > 3 * UNIT or abs(c.x) > 3 * UNIT or abs(c.y) > 3 * UNIT:
        return TrapOutcome(UNDECIDED, 0)
    if ceil_sqrt(c.x * c.x + c.y * c.y) + c.r > 9 * UNIT // 4:
        return TrapOutcome(UNDECIDED, 0)
    var a = outer_level(pair.lo, pair.period)
    var b = outer_level(pair.hi, pair.period)
    for level in range(1, MAX_LEVELS + 1):
        a = next_level(a, c)
        b = next_level(b, c)
        if len(a) == 0 or len(b) == 0:
            return TrapOutcome(UNDECIDED, level)
        var at_a = traps(a, c)
        if len(at_a) == 0:
            continue
        for t in at_a:
            if holds(t, b):
                return TrapOutcome(COMMON_TRAP, level)
        for t in traps(b, c):
            for s in at_a:
                if s[0].apart(t[0]):
                    return TrapOutcome(TRAPS_APART, level)
    return TrapOutcome(UNDECIDED, MAX_LEVELS)
