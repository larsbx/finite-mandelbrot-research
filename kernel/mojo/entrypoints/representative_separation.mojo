# representative_separation.mojo
#
# Prints the verdict for every two listed representatives: roots and centers of
# ray period at most PERIOD, then Misiurewicz rays of denominator at most
# DENOMINATOR, against separating pairs of ray period at most BOUND
# (pixi run representative-separation). See docs/C1_fiber_separator_family.md.

from c1.separator.component_roots import RootPair, root_pairs
from c1.separator.representative_separation import (
    CENTER, COMMON_CLOSURE, MISIUREWICZ, REFUSED, ROOT, Representative, SAME_POINT, SEPARATED, SeparatorPrefix,
    separation,
)
from dynamics.ray_address import RayAddr

comptime PERIOD = 4
comptime DENOMINATOR = 14
comptime BOUND = 7


def shown(p: RootPair) -> String:
    return String(p.lo) + "," + String(p.hi) + "/" + String(p.den())


def shown(x: Representative) -> String:
    if x.kind == MISIUREWICZ:
        return "misiurewicz:" + String(x.ray.num) + "/" + String(x.ray.den)
    return ("root:" if x.kind == ROOT else "center:") + shown(x.pair)


def main() raises:
    var listed = List[Representative]()
    for period in range(1, PERIOD + 1):
        for p in root_pairs(period):
            listed.append(Representative(ROOT, p))
            listed.append(Representative(CENTER, p))
    for den in range(2, DENOMINATOR + 1, 2):
        for num in range(1, den):
            if RayAddr(num, den).normalized():
                listed.append(Representative(RayAddr(num, den)))
    var prefix = SeparatorPrefix(BOUND)
    for i in range(len(listed)):
        for j in range(i + 1, len(listed)):
            var found = separation(listed[i], listed[j], prefix)
            if found.verdict == REFUSED:
                raise Error("a listed representative was refused")
            var verdict = String("UNRESOLVED")
            if found.verdict == SAME_POINT:
                verdict = "SAME_POINT"
            elif found.verdict == COMMON_CLOSURE:
                verdict = "COMMON_CLOSURE"
            elif found.verdict == SEPARATED:
                verdict = "SEPARATED " + shown(found.witness)
            print(shown(listed[i]) + " " + shown(listed[j]) + " " + verdict)
