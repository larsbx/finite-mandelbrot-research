# box_sides.mojo
#
# Prints the side of every periodic ray pair of ray period 2 to PERIOD on which
# each listed square of parameters lies, with the level reached
# (pixi run box-sides). See docs/C1_box_side_certificates.md.

from c1.bridge.box_side_adapter import INSIDE_WAKE, OUTSIDE_WAKE, box_side, covering
from c1.separator.component_roots import root_pairs
from c1.separator.ray_traps import UNIT

comptime PERIOD = 5


def main():
    # Centers in units of 2^-20; the same list is in tests/test_C1_box_side.py.
    var centers: List[Tuple[Int, Int]] = [
        (0, 0), (-1048576, 0), (-2097152, 0), (0, 1048576), (-1469218, 0), (-1840125, 0), (-1374389, 0),
        (-128514, 781042), (-762210, 198076), (314573, 524288), (419430, 419430), (-786432, 0),
    ]
    for center in centers:
        for exponent in [8, 12, 16]:
            var c = covering(4 * center[0], 4 * center[1], UNIT >> exponent)
            for period in range(2, PERIOD + 1):
                for p in root_pairs(period):
                    var found = box_side(p, c)
                    var side = String("UNRESOLVED")
                    if found.side == INSIDE_WAKE:
                        side = "INSIDE"
                    elif found.side == OUTSIDE_WAKE:
                        side = "OUTSIDE"
                    print(center[0], center[1], exponent, p.lo, p.hi, period, side, found.level)
