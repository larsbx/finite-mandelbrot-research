"""Check the compiled Tan payload against a small independent table of exact sides."""

from __future__ import annotations

import subprocess
import sys
from fractions import Fraction as Q
from pathlib import Path

from mojo_include import mojo_run

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from reference.python.c1.representative_separation_reference import root_pairs  # noqa: E402

S = (Q(5, 12), Q(7, 12))
T = (Q(9, 56), Q(11, 56))
B = (Q(1, 3), Q(2, 3))
A = (Q(3, 7), Q(4, 7))
CASES = [(S,), (T,), (B,), (S, T), (T, S), (B, A), (S, S)]
ACCESS = {S: set(S), T: {*T, Q(15, 56)}}
NAMES = [Q(1, 2), Q(1, 6), *S, *T, Q(15, 56), Q(1, 4)]
PAIRS = [p for n in range(2, 5) for p in root_pairs(n)]
TARGETS = [('ray', q) for q in NAMES] + [(k, p) for p in PAIRS for k in ('root', 'center')]


def side(cut, target):
    kind, name = target
    if kind == 'ray':
        if name in ACCESS.get(cut, set()):
            return None
        return cut[0] < name < cut[1]
    if name == cut:
        return None if kind == 'root' else True
    return cut[0] < name[0] and name[1] < cut[1]


def expected(cuts, m, x):
    # S and T have disjoint open intervals. A is strictly inside B.
    home = [side(c, m) for c in cuts]
    if None in home or cuts == (S, S):
        return -2, 0
    if len(cuts) == 2 and home != ([True, False] if cuts == (B, A) else [False, False]):
        return -2, 0
    for i, c in enumerate(cuts):
        if side(c, x) in (None, home[i]):
            continue
        mask = 0
        for h, p in enumerate(PAIRS):
            if c in ACCESS:
                # The periodic replacement preserves the center orientation.
                if home[i]:
                    if not c[0] < p[0] < p[1] < c[1]:
                        continue
                elif not p[0] < c[0] < c[1] < p[1]:
                    continue
            elif c != p:
                continue
            if side(p, m) == home[i] and side(p, x) == (not home[i]):
                mask |= 1 << h
        return i, mask
    return -1, 0


def via_landing(old, m, x, aux):
    if old not in ACCESS:
        return 0
    q = ('ray', old[0])
    if {side(aux, m), side(aux, q)} != {True, False}:
        return 0
    inner, other = (m, q) if side(aux, m) else (q, m)
    _, mask = expected((aux,), inner, other)
    # Derive separation by transfer independently of the final payload replay.
    for h, p in enumerate(PAIRS):
        if mask & (1 << h):
            assert {side(p, m), side(p, x)} == {True, False}
    return mask


def row(cuts, m, x):
    i, mask = expected(cuts, m, x)
    if i < 0:
        return i, mask, 0, 0
    return i, mask, via_landing(cuts[i], m, x, S), via_landing(cuts[i], m, x, B)


def test_closed_side_and_replacement_matrix():
    result = subprocess.run(mojo_run('kernel/mojo/entrypoints/tan_replacement.mojo'),
                            cwd=ROOT, capture_output=True, text=True, check=True)
    rows = [tuple(map(int, line.split())) for line in result.stdout.splitlines()]
    oracle = [(k, i, j, *row(cuts, ('ray', m), x))
              for k, cuts in enumerate(CASES) for i, m in enumerate(NAMES)
              for j, x in enumerate(TARGETS)]
    assert len(PAIRS) == 10 and len(oracle) == 1568
    assert rows == oracle
    assert any(r[5] & ~r[4] for r in rows)  # transfer works beyond one-step nesting
    assert any(r[6] for r in rows)
    assert {row[3] for row in rows} == {-2, -1, 0, 1}
    assert any(row[3] == 1 and row[4] for row in rows)
    assert any(row[3] >= 0 and not row[4] for row in rows)  # a rational cut alone is insufficient
