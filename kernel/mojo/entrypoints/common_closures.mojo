# Batch replay. Each nest begins with its count and a 0/1 tail flag, then
# xl xh yl yh for each grid cell, then optional target x y s over 4*s.

from std.sys import argv
from c1.bridge.common_closure_adapter import find_common
from c1.separator.closure_records import BoxNest, Cell
from c1.theorem_tags.common_closure_payload import CommonClosurePayload


def read_nest(mut k: Int) raises -> BoxNest:
    var args = argv()
    if k + 2 > len(args):
        raise Error("missing nest header")
    var n = Int(args[k])
    var tail = Int(args[k+1])
    k += 2
    if n < 1 or n > (len(args) - k) // 4 or (tail != 0 and tail != 1):
        raise Error("invalid nest header")
    var cells = List[Cell]()
    for _ in range(n):
        cells.append(Cell(Int(args[k]), Int(args[k+1]), Int(args[k+2]), Int(args[k+3])))
        k += 4
    if tail == 0:
        return BoxNest(cells)
    if k + 3 > len(args):
        raise Error("missing target")
    var x = Int(args[k])
    var y = Int(args[k+1])
    var s = Int(args[k+2])
    k += 3
    return BoxNest(cells, Cell(x, x, y, y, s))


def main() raises:
    var args = argv()
    var k = 1
    while k < len(args):
        var a = read_nest(k)
        var b = read_nest(k)
        if not a.valid() or not b.valid():
            print("refused")
            continue
        var w = find_common(a, b)
        if not w:
            print("unresolved")
            continue
        var cert = CommonClosurePayload(w.value())
        if not cert.admissible(a, b):
            raise Error("closure witness failed replay")
        var p = w.value().pair
        print(p.lo, p.hi, p.period, w.value().left, w.value().right, Int(cert.different_fibers(a, b)))
