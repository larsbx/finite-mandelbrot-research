# square_payloads.mojo
#
# For squares given as EXPONENT X Y (half-width 2^-EXPONENT, center in units of
# 2^-22), prints the admitted trivial-fiber payload of each and the admitted
# separation payload of every two, searched up to ray period BOUND
# (pixi run square-payloads 14 -8388608 0 14 0 4194304). "none" is no verdict.
# See docs/C1_square_payload_instances.md.

from std.sys import argv

from c1.bridge.box_side_adapter import covering
from c1.separator.component_roots import RootPair
from c1.separator.ray_traps import UNIT, Bound
from c1.separator.representative_separation import SeparatorPrefix
from c1.theorem_tags.square_payload_instances import Place, square_fiber_payload, square_separation_payload

comptime BOUND = 4


def shown(p: RootPair) -> String:
    return String(p.lo) + " " + String(p.hi) + " " + String(p.period)


def main() raises:
    var given = argv()
    var squares = List[Bound]()
    for k in range(1, len(given) - 2, 3):
        squares.append(covering(Int(given[k + 1]), Int(given[k + 2]), UNIT >> Int(given[k])))
    for i in range(len(squares)):
        var fiber = square_fiber_payload(squares[i])
        print("fiber", i, shown(fiber.value().component) if fiber and fiber.value().admissible() else "none")
    var prefix = SeparatorPrefix(BOUND)
    for i in range(len(squares)):
        for j in range(i + 1, len(squares)):
            var apart = square_separation_payload(Place(squares[i]), Place(squares[j]), prefix)
            print("apart", i, j, shown(apart.value().witness) if apart and apart.value().admissible() else "none")
