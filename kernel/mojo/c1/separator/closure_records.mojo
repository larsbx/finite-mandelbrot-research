# Closed integer intervals. Coordinates share a positive denominator 4*s.
# All arithmetic before the quartic is signed 64-bit, after widening 128-bit.
# The higher-layer interpretation is in docs/C1_common_closure.md.

from c1.separator.ray_traps import UNIT


struct Cell(ImplicitlyCopyable):
    var xl: Int
    var xh: Int
    var yl: Int
    var yh: Int
    var s: Int

    def __init__(out self, xl: Int, xh: Int, yl: Int, yh: Int, s: Int = UNIT // 4):
        self.xl = xl
        self.xh = xh
        self.yl = yl
        self.yh = yh
        self.s = s

    def valid(self) -> Bool:
        if self.s < 1 or self.s > UNIT:
            return False
        var t = 12 * self.s
        return -t <= self.xl <= self.xh <= t and -t <= self.yl <= self.yh <= t

    def within(self, outer: Self) -> Bool:
        if not self.valid() or not outer.valid():
            return False
        return (
            outer.xl * self.s <= self.xl * outer.s and self.xh * outer.s <= outer.xh * self.s and
            outer.yl * self.s <= self.yl * outer.s and self.yh * outer.s <= outer.yh * self.s
        )

    def apart(self, other: Self) -> Bool:
        if not self.valid() or not other.valid():
            return False
        return (
            self.xh * other.s < other.xl * self.s or other.xh * self.s < self.xl * other.s or
            self.yh * other.s < other.yl * self.s or other.yh * self.s < self.yl * other.s
        )

    def quartic(self) -> Bool:
        if not self.valid():
            return False
        var u = max(abs(self.xl - self.s), abs(self.xh - self.s))
        var v = max(abs(self.yl), abs(self.yh))
        var w = max(0, max(self.yl, -self.yh))
        var q = u * u + v * v
        var t = q + 4 * self.s * (self.xh - self.s)
        return Int128(q) * Int128(t) <= Int128(4 * self.s * self.s) * Int128(w * w)

    def quadratic(self) -> Bool:
        if not self.valid():
            return False
        var u = max(abs(self.xl + 4 * self.s), abs(self.xh + 4 * self.s))
        var v = max(abs(self.yl), abs(self.yh))
        return u * u + v * v <= self.s * self.s


struct BoxNest(Copyable):
    """One or more dyadic cells, optionally followed by a specified infinite halving rule."""
    var cells: List[Cell]
    var target: Optional[Cell]

    def __init__(out self, cells: List[Cell], target: Optional[Cell] = None):
        self.cells = cells.copy()
        self.target = target

    def valid(self) -> Bool:
        if len(self.cells) == 0:
            return False
        for i in range(len(self.cells)):
            var b = self.cells[i]
            if b.s != UNIT // 4 or not b.valid():
                return False
            if i > 0 and not b.within(self.cells[i - 1]):
                return False
        if self.target:
            var t = self.target.value()
            return t.xl == t.xh and t.yl == t.yh and t.within(self.cells[len(self.cells) - 1])
        return True

    def count(self) -> Int:
        return len(self.cells) + Int(Bool(self.target))

    def stage(self, i: Int) -> Optional[Cell]:
        """The extra index denotes only the limit of a specified tail."""
        if not self.valid() or i < 0 or i >= self.count():
            return None
        if i == len(self.cells):
            return self.target
        return self.cells[i]

    def last(self) -> Optional[Cell]:
        return self.stage(self.count() - 1)
