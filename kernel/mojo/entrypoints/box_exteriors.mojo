# box_exteriors.mojo
#
# Checks certificates that squares miss every closed hyperbolic component whose
# period divides P. Arguments, repeated: P EXPONENT X Y and then the 2^P hints
# as pairs of integers, in units of 2^-22 (pixi run box-exteriors ...). The
# hints are untrusted; reference/python/c1/box_exterior_reference.py makes them.
# "none" is no verdict. See docs/C1_box_boundary_squares.md.

from std.sys import argv

from c1.bridge.box_exterior_adapter import misses_closures
from c1.bridge.box_side_adapter import covering
from c1.separator.component_roots import MAX_RAY_PERIOD
from c1.separator.ray_traps import UNIT, Bound


def main() raises:
    var given = argv()
    var k = 1
    while k + 3 < len(given):
        var period = Int(given[k])
        if period < 1 or period > MAX_RAY_PERIOD or k + 4 + (2 << period) > len(given):
            raise Error("malformed certificate")
        var exponent = Int(given[k + 1])
        var x = Int(given[k + 2])
        var y = Int(given[k + 3])
        k += 4
        var hints = List[Bound]()
        for _ in range(1 << period):
            hints.append(Bound(Int(given[k]), Int(given[k + 1]), 0))
            k += 2
        print(period, exponent, x, y, "misses" if misses_closures(hints, covering(x, y, UNIT >> exponent), period) else "none")
