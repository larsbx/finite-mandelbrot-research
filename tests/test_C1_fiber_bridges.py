"""Exact finite controls for the conditional bridges, without analytic or kernel claims."""

from fractions import Fraction as Q
from functools import cache
from itertools import combinations, product
from math import lcm
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from reference.python.c1.two_ray_catalogue_reference import (  # noqa: E402
    MAX_DENOMINATOR, co_landing, lavaurs_pairs, orbit, periodic_co_landing,
)


@cache
def candidates():
    return sorted(lavaurs_pairs(10))


def test_A_all_four_state_maps_and_closed_subsets():
    """The orbit starts at c = 0. Take every strictly preperiodic c and cycle edge y -> z."""
    points = range(4)
    checks = bad_sheets = 0
    for f in product(points, repeat=4):
        path = []
        a = 0
        while a not in path:
            path.append(a)
            a = f[a]
        if a == 0:
            continue
        critical = set(path)
        for y in path[path.index(a):]:
            z = f[y]
            for mask in range(16):
                V = {i for i in points if mask & (1 << i)}
                W = {f[i] for i in V}
                if y not in V or W & critical != {z}:
                    continue
                assert 0 not in W
                if len(V) != len(W):
                    bad_sheets += 0 in V
                    continue
                checks += 1
                assert V & critical == {y} and 0 not in V
    assert checks > 0 and bad_sheets > 0  # base exclusion alone can fail


def test_rate_closed_endpoint_collision():
    for m in range(1, 9):
        D = 2**m
        base = Q(1, 7)
        end = base + Q(1, D)
        assert base < end and D * base % 1 == D * end % 1
        samples = [base + Q(j, 17 * D) for j in range(17)]
        assert len({D * x % 1 for x in samples}) == len(samples)


def classes(depth):
    """Exact doubling type (tail, period), grouped by the reference predicate."""
    for tail in range(1, depth):
        for period in range(1, depth - tail + 1):
            d = (2**tail) * (2**period - 1)
            assert d <= MAX_DENOMINATOR
            free = {Q(i, d) for i in range(1, d, 2) if len(orbit(i, d)) == tail + period}
            while free:
                a = min(free)
                group = sorted(t for t in free if a == t or co_landing(a, t) is True)
                assert all(co_landing(s, t) is True for s, t in combinations(group, 2))
                free.difference_update(group)
                yield group


def side(pair, t):
    a, b = pair
    return None if t in pair else a < t < b


def test_B_C_all_gaps_of_bounded_doubling_types():
    targets = list(classes(7))
    assert len(targets) == 408
    internal = 0
    pairs = candidates()
    for args in targets:
        l, r = args[0], args[-1]
        e = Q(1, 24)
        outer = next((a, b) for a, b in pairs if l-e < a < l and r < b < r+e)
        assert all(side(outer, t) is True for t in args)
        assert side(outer, Q(0)) is False
        for q in (l-e, r+e):
            if 0 <= q < 1:
                assert side(outer, q) is False
        for l, r in zip(args, args[1:]):
            e = Q(1, 1024)
            inner = next((a, b) for a, b in pairs if l < a < l+e and r-e < b < r)
            assert all(side(inner, t) is False for t in args)
            assert l+e <= r-e and all(side(inner, t) is True for t in (l+e, r-e))
            internal += 1
    assert internal == 35


def test_C_auxiliary_landing_then_strict_enlargement():
    # Interior pairs need not be characteristic. Each auxiliary class below
    # is computed separately. Its periodic envelope must stay in the old gap.
    aux = [g for g in classes(9) if len(g) >= 2]
    for l, r, u, v, a, b in [
        (Q(5,12), Q(7,12), Q(211,504), Q(293,504), Q(213,511), Q(298,511)),
        (Q(9,56), Q(11,56), Q(83,504), Q(97,504), Q(41,255), Q(10,51)),
        (Q(11,56), Q(15,56), Q(49,240), Q(21,80), Q(67,341), Q(274,1023)),
    ]:
        assert [u, v] in aux and (a, b) in candidates()
        assert l < a < u < v < b < r
        assert max(u-l, r-v) < Q(1, 100)
        assert side((a,b), u) and side((a,b), v)
        assert side((a,b), a) is None and side((a,b), b) is None
        assert side((a,b), l) is False and side((a,b), r) is False


def test_D_portrait_crosscheck_and_primitive_targets():
    pairs = candidates()
    assert len(pairs) == 982
    targets = refused = 0
    for l, r in pairs:
        d = lcm(l.denominator, r.denominator)
        s, t = int(l*d), int(r*d)
        assert periodic_co_landing(s, t, d)  # uncapped portrait calculation
        if max(l.denominator, r.denominator) > MAX_DENOMINATOR:
            assert co_landing(l, r) is None
            refused += 1
        else:
            assert co_landing(l, r) is True
        cycle = orbit(s, d)
        if len(cycle) <= 6 and t not in cycle:  # two ray cycles
            targets += 1
            e = Q(1, 64)
            assert any(l-e < a < l and r < b < r+e for a, b in pairs)
    assert targets == 35 and refused > 0
    # Two rays in a portrait need not delimit its characteristic arc.
    assert co_landing(Q(1,7), Q(4,7)) is False
    assert co_landing(Q(1,7), Q(2,7)) is True


def test_direct_closed_sides_and_on_line_refusal():
    # Complete sign tables for up to four cuts. Closure includes the cuts.
    for k in range(5):
        for signs in product((True, None, False), repeat=k):
            retained = all(s is not False for s in signs)
            witness = next((j for j, s in enumerate(signs) if s is False), None)
            assert retained == (witness is None)
            if witness is not None:
                assert signs[witness] is False


def test_nested_D_strict_collars_and_extra_access():
    # In the middle case the inner pair 11/56,15/56 hides the third
    # access at 9/56. The replacement has to surround all three.
    aux = [g for g in classes(9) if len(g) >= 2]
    pairs = candidates()
    for fence, group, target, replacement in [
        ([Q(217,508), Q(291,508)], [Q(53,124), Q(71,124)],
         (Q(3,7), Q(4,7)), (Q(437,1023), Q(586,1023))),
        ([Q(1,7), Q(2,7)], [Q(9,56), Q(11,56), Q(15,56)],
         (Q(1,5), Q(4,15)), (Q(82,511), Q(137,511))),
        ([Q(235,504), Q(269,504)], [Q(209,448), Q(239,448)],
         (Q(7,15), Q(8,15)), (Q(159,341), Q(182,341))),
    ]:
        assert fence in aux or tuple(fence) in pairs
        assert group in aux and target in pairs and replacement in pairs
        s, t = fence
        a, b = replacement
        l, r = target
        assert s < a < min(group) <= group[-2] < l < r < max(group) < b < t
