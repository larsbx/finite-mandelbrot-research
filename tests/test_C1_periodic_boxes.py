"""Compare complete periodic witnesses with exact sides and known domain cases."""

from fractions import Fraction as F
from functools import cache
from itertools import product
from math import ceil, floor
from pathlib import Path
import subprocess

from mojo_include import mojo_run
from reference.python.c1.box_side_reference import UNIT as U, box_side, covering
from reference.python.c1.representative_separation_reference import root_pairs

ROOT = Path(__file__).resolve().parents[1]
WIDE = (-3*U, 3*U, -2*U, 2*U)


def nest(cell, target=None):
    return ((WIDE, cell), target) if target is None else ((cell,), target)


# Membership is specified independently. The last two inputs contain
# real parameters outside M, so the whole box cannot be admitted.
NAMES = [
    nest((-8, 8, -8, 8)), nest((-U-4, -U+3, -5, 6)),
    nest((-2*U, -2*U+3, 0, 0)), nest((-7360494, -7360487, -3, 3)),
    nest(WIDE, (0, 4, 1)), nest(WIDE, (0, -4, 1)),
    nest(WIDE, (-20, 0, 3)), nest(WIDE, (-3, 0, 1)),
    nest(WIDE, (-17, 4, 5)), nest(WIDE, (1, 0, 1)),
    nest((-2*U-1, -2*U+1, 0, 0)), nest(WIDE, (4, 0, 1)),
]


def encode(n):
    cells, tail = n
    return (len(cells), int(tail is not None), *(v for b in cells for v in b), *(tail or ()))


def grid(n):
    cells, tail = n
    if tail is None:
        return cells
    x, y, s = tail
    a, b = F(x*U, 4*s), F(y*U, 4*s)
    return (*cells, (floor(a), ceil(a), floor(b), ceil(b)))


@cache
def reading(p, cell):
    l, r, b, t = cell
    x, y = (l+r)//2, (b+t)//2
    return box_side(*p, covering(x, y, max(r-x, t-y)))


@cache
def sides(i, p):
    out = []
    for k, cell in enumerate(grid(NAMES[i])):
        side, level = reading(p, cell)
        if side != "UNRESOLVED":
            out.append((k, {"INSIDE": 1, "OUTSIDE": 2}[side], level))
    return out


def oracle(bound, i, j):
    # Exhaust every pair of eligible stages, independently of the Mojo
    # search, which uses only one successful stage per input.
    for period in range(2, bound+1):
        d = 2**period - 1
        for a, b in root_pairs(period):
            p = int(a*d), int(b*d), period
            hits = [(x, y) for x, y in product(sides(i, p), sides(j, p)) if x[1] != y[1]]
            if hits:
                x, y = max(hits)
                verdict = "different-fibers" if max(i, j) < 10 else "separated"
                return " ".join(map(str, (verdict, *p, *x, *y)))
    return "unresolved"


def run(rows):
    args = [str(v) for bound, a, b in rows for v in (bound, *encode(a), *encode(b))]
    result = subprocess.run([*mojo_run("kernel/mojo/entrypoints/periodic_boxes.mojo"), *args],
                            text=True, capture_output=True, cwd=ROOT, check=True)
    return result.stdout.splitlines()


def test_periodic_matrix():
    keys = list(product([2, 3, 4], range(len(NAMES)), range(len(NAMES))))
    rows = run([(bound, NAMES[i], NAMES[j]) for bound, i, j in keys])
    assert rows == [oracle(*k) for k in keys]
    found = dict(zip(keys, rows))
    assert len(found) == 432
    assert found[2, 0, 1].startswith("different-fibers 1 2 2")
    assert found[2, 0, 7] == "unresolved"  # the attachment is on the pair
    assert found[2, 0, 10].startswith("separated ")
    assert found[2, 4, 5] == "unresolved"
    assert found[3, 4, 5].startswith("different-fibers ")
    assert any(r.startswith("different-fibers ") and r.split()[3] == "4" for r in rows)
    assert all(found[b, k, k] == "unresolved" for b in (2, 3, 4) for k in range(len(NAMES)))


def test_bad_nests_and_bounds():
    a, b = NAMES[:2]
    bad = [
        (((1, 0, 0, 0),), None), (((0, 0, 0, 0), WIDE), None),
        (((0, 0, 0, 0),), (4, 0, 1)), nest(WIDE, (1, 1, 0)),
        nest(WIDE, (-2, 0, U+1)), nest(WIDE, (1 << 62, 0, 1)),
    ]
    rows = [(n, a, b) for n in (0, 1, 8, 999)]
    rows += [(3, x, y) for c in bad for x, y in ((a, c), (c, b))]
    assert run(rows) == ["refused"] * len(rows)


def test_period_seven_after_a_miss():
    # Both real intervals lie in [-2,0]. No earlier period gives the checker
    # a certificate. Recompute the first successful pair's strict labels.
    a = nest((-6550001, -6549998, 0, 0))
    b = nest((-6700001, -6699998, 0, 0))
    assert (F(53, 127), F(74, 127)) in root_pairs(7)
    assert reading((53, 74, 7), a[0][-1]) == ("OUTSIDE", 26)
    assert reading((53, 74, 7), b[0][-1]) == ("INSIDE", 15)
    assert run([(6, a, b), (7, a, b)]) == [
        "unresolved", "different-fibers 53 74 7 1 2 26 1 1 15",
    ]
