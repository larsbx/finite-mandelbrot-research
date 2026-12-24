# two_ray_catalogue.mojo
#
# Prints the two-ray separator catalogue with denominators at most BOUND, one
# canonical pair per line (pixi run two-ray-catalogue). See
# docs/C1_two_ray_catalogue.md for what a listed pair does and does not assert.

from c1.separator.two_ray_catalogue import two_ray_catalogue

comptime BOUND = 63


def main() raises:
    var found = two_ray_catalogue(BOUND)
    if found.rejected:
        raise Error("two-ray catalogue refused its bound")
    for i in range(len(found.lefts)):
        var a = found.lefts[i]
        var b = found.rights[i]
        print(String(a.num) + "/" + String(a.den) + " " + String(b.num) + "/" + String(b.den))
