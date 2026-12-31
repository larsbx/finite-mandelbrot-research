"""Differential replay of closed-box and nest certificates against exact fractions."""

import subprocess
from fractions import Fraction as F
from itertools import product
from pathlib import Path

from mojo_include import mojo_run
from reference.python.c1.box_side_reference import UNIT as U

ROOT = Path(__file__).resolve().parents[1]
MAIN, BULB = (0, 1, 1), (1, 2, 2)
WIDE = (-2 * U, U, -U, U)


def encode(cells, target=None):
    return [len(cells), int(target is not None), *(z for cell in cells for z in cell), *(target or ())]


def run(pairs):
    args = [str(i) for pair in pairs for nest in pair for i in nest]
    result = subprocess.run([*mojo_run('kernel/mojo/entrypoints/common_closures.mojo'), *args],
                            cwd=ROOT, text=True, capture_output=True, check=True)
    return result.stdout.splitlines()


def names(x, y):
    # Closed cardioid and period-two component. At the attachment keep both.
    q = (x - F(1, 4))**2 + y*y
    out = []
    if q * (q + x - F(1, 4)) <= y*y / 4:
        out.append(MAIN)
    if (x + 1)**2 + y*y <= F(1, 16):
        out.append(BULB)
    return out


def test_exact_limits_and_boundaries():
    # The wide prefix certifies neither membership. Each continuation is a
    # different input, with a specified homothetic tail, not a guessed point.
    base = [encode([(-16, 16, -16, 16)]), encode([(-U-16, -U+16, -16, 16)])]
    targets = [(x, y, 4) for x in range(-24, 9) for y in range(-12, 13)]
    # Rational unit multipliers, including genuinely non-dyadic boundary limits.
    for u, v, d in [(3, 4, 5), (5, 12, 13), (7, 24, 25)]:
        for a, b in product([u, -u], [v, -v]):
            targets += [(a - 4*d, b, d), (2*a*d - a*a + b*b, 2*b*d - 2*a*b, d*d)]
    targets += [(-3*U + delta, 0, U) for delta in [-1, 0, 1]]
    targets += [(U, 0, U), (U+1, 0, U), (-4*U, U+1, U)]
    cases, expected = [], []
    for a, b, s in targets:
        x, y = F(a, 4*s), F(b, 4*s)
        n = encode([WIDE], (a, b, s))
        for j, p in enumerate((MAIN, BULB)):
            cases.append((n, base[j]))
            apart = int(abs(x + j) > F(16, U) or abs(y) > F(16, U))
            expected.append(' '.join(map(str, (*p, 1, 0, apart))) if p in names(x, y) else 'unresolved')
    assert run(cases) == expected


def test_boxes_nests_and_rejections():
    a = encode([(-1, 1, -1, 1)])
    touch = encode([(1, 5, -2, 2)])
    apart = encode([(2, 5, -2, 2)])
    joint = encode([WIDE], (-3, 0, 1))
    same_joint = encode([WIDE], (-6, 0, 2))
    left = encode([WIDE, (-U-9, -U+11, -4, 3)])
    origin = encode([WIDE, (-2, 2, -2, 2), (0, 0, 0, 0)])
    plane = encode([WIDE, (-7360495, -7360488, -3, 2)])
    plane2 = encode([(-7360486, -7360480, -3, 2)])
    doubled = encode([(-5497490, -5497480, -3, 2)])
    joint_box = encode([(-3*U//4 - 1, -3*U//4 + 1, -1, 1)])
    rows = [
        (a, touch, '0 1 1 0 0 0'), (a, apart, '0 1 1 0 0 1'),
        (joint, same_joint, '0 1 1 1 1 0'), (left, joint, '1 2 2 1 1 1'),
        (joint, left, '1 2 2 1 1 1'), (origin, joint, '0 1 1 2 1 1'),
        (plane, plane2, '3 4 3 1 0 1'), (doubled, doubled, '6 9 4 0 0 0'),
        (a, left, 'unresolved'), (joint_box, left, 'unresolved'),
        (joint_box, a, 'unresolved'), (encode([WIDE]), joint, 'unresolved'),
    ]
    for bad in [encode([(2, 1, 0, 0)]), encode([(0, 0, 0, 0), WIDE]),
                encode([WIDE], (0, 0, 0)), encode([WIDE], (0, 0, U+1)),
                encode([WIDE], (1 << 62, 0, 1)), encode([(0, 0, 0, 0)], (1, 0, 1)),
                encode([(-(1 << 62), 0, 0, 0)])]:
        rows += [(bad, a, 'refused'), (a, bad, 'refused')]
    assert run([(x, y) for x, y, _ in rows]) == [e for _, _, e in rows]


def test_rectangles_against_independent_rational_bounds():
    # For ambiguous intervals the existing return checker may still succeed.
    # Test both mandatory admissions and mandatory refusals using the
    # analytic inequalities on fractions. Sampled inclusions never suffice.
    cases, facts = [], []
    for x, y, w in product(range(-10, 4), range(-4, 5), [1, U//32]):
        h = w + 1
        xl, xh, yl, yh = x*U//8-w, x*U//8+w+1, y*U//8-h, y*U//8+h
        cell = encode([(xl, xh, yl, yh)])
        corners = [(F(i, U), F(j, U)) for i, j in product([xl, xh], [yl, yh])]
        upper = max((a-F(1, 4))**2 + b*b for a, b in corners)
        lower = max(0, F(yl, U), F(-yh, U))
        for j, p in enumerate((MAIN, BULB)):
            cases.append((encode([(-j*U, -j*U, 0, 0)]), cell))
            possible = all(p in names(a, b) for a, b in corners)
            required = possible if j else upper*(upper + F(xh, U) - F(1, 4)) <= lower**2 / 4
            separate = int(xl > -j*U or xh < -j*U or yl > 0 or yh < 0)
            facts.append((possible, required, ' '.join(map(str, (*p, 0, 0, separate)))))
    rows = run(cases)
    assert len(rows) == len(facts) == 504
    for result, (possible, required, verdict) in zip(rows, facts):
        if result == 'unresolved':
            assert not required
        else:
            assert possible and result == verdict
    assert sum(x[1] for x in facts) > 50
