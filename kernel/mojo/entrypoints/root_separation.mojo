# root_separation.mojo
#
# Prints the verdict for every two roots of ray period at most ROOTS, trying
# separating pairs of ray period at most BOUND (pixi run root-separation).
# See docs/C1_fiber_separator_family.md for what a verdict asserts.

from c1.separator.root_separation import (
    COMMON_CLOSURE, REFUSED, RootPair, SEPARATED, root_pairs, root_separation,
)

comptime ROOTS = 5
comptime BOUND = 7


def shown(p: RootPair) -> String:
    return String(p.lo) + "," + String(p.hi) + "/" + String(p.den())


def main() raises:
    var roots = List[RootPair]()
    for period in range(1, ROOTS + 1):
        for p in root_pairs(period):
            roots.append(p)
    for i in range(len(roots)):
        for j in range(i + 1, len(roots)):
            var found = root_separation(roots[i], roots[j], BOUND)
            if found.verdict == REFUSED:
                raise Error("root separation refused a listed root")
            var verdict = String("UNRESOLVED")
            if found.verdict == COMMON_CLOSURE:
                verdict = "COMMON_CLOSURE"
            elif found.verdict == SEPARATED:
                verdict = "SEPARATED " + shown(found.witness)
            print(shown(roots[i]) + " " + shown(roots[j]) + " " + verdict)
