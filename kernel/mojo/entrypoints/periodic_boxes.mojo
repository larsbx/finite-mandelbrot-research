# Reuse #71's input format. Each batch item has a period bound and two nests.
# This is the periodic-pair branch only. A miss is never a fiber verdict.

from std.sys import argv
from entrypoints.common_closures import read_nest
from c1.bridge.periodic_box_adapter import find_periodic
from c1.separator.component_roots import MAX_RAY_PERIOD
from c1.theorem_tags.periodic_box_payload import PeriodicBoxPayload


def main() raises:
    var k = 1
    var args = argv()
    while k < len(args):
        var bound = Int(args[k])
        k += 1
        var a = read_nest(k)
        var b = read_nest(k)
        if bound < 2 or bound > MAX_RAY_PERIOD or not a.valid() or not b.valid():
            print("refused")
            continue
        var hit = find_periodic(a, b, bound)
        if not hit:
            print("unresolved")
            continue
        var w = hit.value()
        var payload = PeriodicBoxPayload(w)
        if not payload.separated(a, b):
            raise Error("periodic witness failed replay")
        var conclusion = "different-fibers" if payload.different_fibers(a, b) else "separated"
        print(
            conclusion, w.pair.lo, w.pair.hi, w.pair.period,
            w.left.index, w.left.side, w.left.level, w.right.index, w.right.side, w.right.level,
        )
