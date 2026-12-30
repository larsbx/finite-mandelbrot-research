# box_components.mojo
#
# Prints the hyperbolic component that contains each square given on the command
# line as EXPONENT X Y: half-width 2^-EXPONENT, center (X, Y) in units of 2^-22
# (pixi run box-components 12 0 0 12 -4194304 0). "none" is no verdict.
# See docs/C1_box_component_certificates.md.

from std.sys import argv

from c1.bridge.box_component_adapter import box_component
from c1.bridge.box_side_adapter import covering
from c1.separator.ray_traps import UNIT


def main() raises:
    var given = argv()
    for k in range(1, len(given) - 2, 3):
        var exponent = Int(given[k])
        var x = Int(given[k + 1])
        var y = Int(given[k + 2])
        var found = box_component(covering(x, y, UNIT >> exponent))
        if found:
            print(exponent, x, y, found.value().lo, found.value().hi, found.value().period)
        else:
            print(exponent, x, y, "none")
