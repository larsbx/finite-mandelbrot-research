"""Squares of parameters that miss closed hyperbolic components, up to the boundary."""

from __future__ import annotations

import random
import subprocess
import sys
from fractions import Fraction as F
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.box_component_reference import box_component, return_period  # noqa: E402
from reference.python.c1.box_exterior_reference import all_expand, excluding_pair, hints  # noqa: E402
from reference.python.c1.box_side_reference import UNIT, Bound, covering  # noqa: E402
from reference.python.c1.representative_separation_reference import MAIN, encloses, root_pairs  # noqa: E402

FINITE = ROOT / "kernel/mojo/c1/separator/expanding_records.mojo"
ADAPTER = ROOT / "kernel/mojo/c1/bridge/box_exterior_adapter.mojo"
DOC = ROOT / "docs/C1_box_boundary_squares.md"
TIP, I, FEIGENBAUM = (-2 * UNIT, 0), (0, UNIT), (-5876868, 0)
AIRPLANE = (-7360490, 0)


def square(center: tuple[int, int], exponent: int = 18) -> Bound:
    return covering(*center, UNIT >> exponent)


def misses(center: tuple[int, int], period: int, exponent: int = 18) -> bool:
    c = square(center, exponent)
    return all_expand(hints(c, period), c, period)


def cardioid(x: F, y: F) -> F:
    """Negative inside, zero on the boundary, positive outside, away from the cusp."""
    q = (x - F(1, 4)) ** 2 + y**2
    return q * (q + x - F(1, 4)) - y**2 / 4


def test_kernel_and_reference_agree_and_reach_period_seven():
    cases = [(p, e, *z) for z in (TIP, I, FEIGENBAUM, AIRPLANE, (0, 0), (-UNIT, 0), (-3 * UNIT // 4, UNIT // 16))
             for p in range(1, 6) for e in (14, 20)] + [(p, 20, *z) for z in (TIP, I) for p in (6, 7)]
    given, expected = [], []
    for p, e, x, y in cases:
        c = covering(x, y, UNIT >> e)
        h = hints(c, p)
        given += [p, e, x, y, *(v for d in h for v in d[:2])]
        expected.append(f"{p} {e} {x} {y} {'misses' if all_expand(h, c, p) else 'none'}")
    run = subprocess.run([*mojo_run("kernel/mojo/entrypoints/box_exteriors.mojo"), *map(str, given)],
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    assert run.stdout.splitlines() == expected
    assert all(row.endswith("misses") for row in expected[-4:])


def test_exact_equations_close_to_the_boundary():
    """Independent oracle: the cardioid, and the disc of radius 1/4 around -1, whose union is the period-two case."""
    rng = random.Random(5)
    seen = {(p, truth): 0 for p in (1, 2) for truth in (True, False)}
    for _ in range(250):
        z = rng.randrange(-3 * UNIT // 2, UNIT // 2), rng.randrange(-3 * UNIT // 4, 3 * UNIT // 4)
        x, y = F(z[0], UNIT), F(z[1], UNIT)
        outside = cardioid(x, y) > 0
        for p, truth in ((1, outside), (2, outside and (x + 1) ** 2 + y**2 > F(1, 16))):
            found = misses(z, p, 20)
            assert truth or not found
            seen[p, truth] += found == truth
    assert min(seen.values()) > 50


def test_inside_and_outside_never_both_hold():
    rng = random.Random(6)
    centers = [TIP, I, FEIGENBAUM, AIRPLANE, (0, 0), (-UNIT, 0)]
    centers += [(rng.randrange(-2 * UNIT, UNIT // 2), rng.randrange(-UNIT, UNIT)) for _ in range(30)]
    for z in centers:
        q = return_period(square(z))
        for p in range(1, 5):
            assert not (q and p % q == 0 and misses(z, p))


def test_a_root_is_never_decided_for_its_period():
    for z, periods in (((UNIT // 4, 0), (1, 2, 3, 4)), ((-3 * UNIT // 4, 0), (1, 2, 3, 4)), ((-5 * UNIT // 4, 0), (2, 4))):
        for e in (6, 12, 20):
            assert return_period(square(z, e)) == 0
            assert not any(misses(z, p, e) for p in periods)


def test_a_multiple_of_the_period_reaches_closer_to_the_boundary():
    z = (-3 * UNIT // 4, UNIT // 16)
    assert not misses(z, 1, 20) and misses(z, 3, 20)


def test_tampered_hints_are_refused():
    c = square(TIP)
    good = hints(c, 3)
    assert all_expand(good, c, 3)
    for bad in (good[:-1], [*good[:-1], good[0]], [*good[:-1], Bound(UNIT // 3, UNIT // 3, 0)], [*good, good[0]],
                [*good[:-1], Bound(4 * UNIT, 0, 0)]):
        assert not all_expand(bad, c, 3)


def test_excluding_pairs_agree_with_the_component_of_the_square():
    listed = [MAIN, *root_pairs(2), *root_pairs(3)]
    for z, own in (((0, 0), MAIN), ((-UNIT, 0), root_pairs(2)[0]), (AIRPLANE, root_pairs(3)[1])):
        c = square(z)
        assert box_component(c) == own
        for p in listed:
            r = excluding_pair(c, p, 4)
            assert (r is None) == (p == own)
            assert r is None or (r == p or encloses(r, p)) != (r == own or encloses(r, own))
    assert all(excluding_pair(square(TIP), p, 5) for p in listed)


def test_layers_and_scope_are_disclosed():
    code = "\n".join(row for row in FINITE.read_text(encoding="utf-8").splitlines() if not row.startswith("#")).lower()
    assert not [w for w in ("disc", "disk", "interior", "boundary", "wake", "repel", "multiplier", "hyperbolic", "bridge") if w in code]
    adapter = ADAPTER.read_text(encoding="utf-8")
    for name in ("undecided_square_meets_a_boundary", "a_square_can_certify_a_boundary_parameter",
                 "box_exteriors_bear_on_residual_closure"):
        assert f"def {name}() -> Bool:\n    return False" in adapter
    doc = DOC.read_text(encoding="utf-8")
    assert "C1 is not proved" in doc and "is not a verdict" in doc
