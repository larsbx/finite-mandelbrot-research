"""The hyperbolic component that contains a whole square of parameters."""

from __future__ import annotations

import cmath
import random
import subprocess
import sys
from fractions import Fraction as F
from functools import cache
from itertools import combinations
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.box_component_reference import (  # noqa: E402
    box_component, component_separator, return_period, returns, square_step,
)
from reference.python.c1.box_side_reference import UNIT, Bound, covering  # noqa: E402
from reference.python.c1.representative_separation_reference import (  # noqa: E402
    MAIN, Representative, inside, ray_period, root_pairs,
)

ADAPTER = ROOT / "kernel/mojo/c1/bridge/box_component_adapter.mojo"
FINITE = ROOT / "kernel/mojo/c1/separator/return_records.mojo"
DOC = ROOT / "docs/C1_box_component_certificates.md"
BASILICA = root_pairs(2)[0]
Square = tuple[int, int, int]  # exponent of the half-width, center in units of 2^-22


@cache
def centers(period: int) -> tuple[complex, ...]:
    """Approximate centers of exact period `period`. They only choose squares; no claim rests on them."""
    def newton(c: complex, n: int) -> complex:
        z = d = 0j
        for _ in range(n):
            z, d = z * z + c, 2 * z * d + 1
        return z / d

    n = 2 ** (period - 1)
    w = [-0.6 + 1.5 * cmath.exp(2j * cmath.pi * (k + 0.3) / n) for k in range(n)]
    for _ in range(200):
        for i in range(n):
            a = newton(w[i], period)
            w[i] -= a / (1 - a * sum(1 / (w[i] - v) for j, v in enumerate(w) if j != i))
    return tuple(c for c in w if all(abs(newton(c, q)) > 1e-9 for q in range(1, period) if period % q == 0))


def squares(period: int, exponent: int = 20) -> list[Square]:
    return [(exponent, round(c.real * UNIT), round(c.imag * UNIT)) for c in centers(period)]


@cache
def kernel(listed: tuple[Square, ...]) -> tuple[str, ...]:
    run = subprocess.run([*mojo_run("kernel/mojo/entrypoints/box_components.mojo"), *(str(v) for s in listed for v in s)],
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    return tuple(run.stdout.splitlines())


def named(line: str):
    lo, hi, period = map(int, line.split()[3:])
    return MAIN if period == 1 else (F(lo, 2**period - 1), F(hi, 2**period - 1))


def line(square: Square, p) -> str:
    n = p and ray_period(p)
    return " ".join(map(str, (*square, *(("none",) if p is None else (int(p[0] * (2**n - 1)), int(p[1] * (2**n - 1)), n)))))


def component(square: Square):
    exponent, x, y = square
    return box_component(covering(x, y, UNIT >> exponent))


UNDECIDED = [(14, -3 * UNIT // 4, 0), (14, -2 * UNIT, 0), (14, UNIT // 4, 0), (12, UNIT, UNIT), (14, 0, UNIT), (3, -3 * UNIT // 4, 0)]
COMPARED = tuple([(12, UNIT // 8, UNIT // 8), *(s for n in range(2, 5) for s in squares(n)), *squares(5)[:5], *UNDECIDED])


def test_kernel_and_reference_agree_line_for_line():
    assert kernel(COMPARED) == tuple(line(s, component(s)) for s in COMPARED)


def test_every_component_of_ray_period_two_to_five_is_named_exactly_once():
    listed = tuple(s for n in range(2, 6) for s in squares(n))
    assert sorted(map(named, kernel(listed))) == sorted(p for n in range(2, 6) for p in root_pairs(n))


def test_components_of_ray_period_six_get_different_names_on_their_own_side_of_the_axis():
    listed = tuple(squares(6))
    found = [(s, named(row)) for s, row in zip(listed, kernel(listed)) if not row.endswith("none")]
    assert len(listed) == 27 and len(found) >= 26
    assert len({p for _, p in found}) == len(found) and {p for _, p in found} <= set(root_pairs(6))
    for (_, _, y), (lo, hi) in found:
        assert hi < F(1, 2) if y > 64 else lo > F(1, 2) if y < -64 else lo + hi == 1


def in_main_cardioid(x: F, y: F) -> bool:
    q = (x - F(1, 4)) ** 2 + y**2
    return q * (q + x - F(1, 4)) < y**2 / 4


def test_the_two_components_with_exact_equations():
    """Independent oracle: the cardioid and the disc of radius 1/4 around -1 have rational equations."""
    rng = random.Random(3)
    decided = {MAIN: 0, BASILICA: 0}
    for _ in range(300):
        x, y = rng.randrange(-5 * UNIT // 4, UNIT // 2), rng.randrange(-3 * UNIT // 4, 3 * UNIT // 4)
        a, b = F(x, UNIT), F(y, UNIT)
        truth = MAIN if in_main_cardioid(a, b) else BASILICA if (a + 1) ** 2 + b**2 < F(1, 16) else None
        n = return_period(covering(x, y, UNIT >> 16))
        assert n in {MAIN: (0, 1), BASILICA: (0, 2), None: (0, 3, 4, 5, 6, 7)}[truth]
        if n in (1, 2):
            decided[truth] += 1
    assert decided[MAIN] > 80 and decided[BASILICA] > 15


def test_a_square_across_two_components_is_never_named():
    for exponent in (1, 3, 8, 14, 20):
        assert component((exponent, -3 * UNIT // 4, 0)) is None


def test_the_named_separator_separates_every_two_components():
    listed = [p for n in range(1, 7) for p in root_pairs(n)]
    for p, q in combinations(listed, 2):
        r = component_separator(p, q)
        assert r in (p, q) and r != MAIN
        assert {inside(r, Representative("center", p)), inside(r, Representative("center", q))} == {True, False}


def test_square_step_holds_exact_squares():
    rng = random.Random(4)
    for _ in range(300):
        d, c = (Bound(rng.randrange(-2 * UNIT, 2 * UNIT), rng.randrange(-2 * UNIT, 2 * UNIT), rng.randrange(0, UNIT // 4)) for _ in "dc")
        s = square_step(d, c)
        for a, b in ((F(1), F(0)), (F(3, 5), F(4, 5)), (F(-5, 13), F(12, 13)), (F(-4, 5), F(-3, 5)), (F(0), F(-1))):
            x, y = d.x + d.r * a, d.y + d.r * b
            for u, v in ((a, b), (-a, b), (F(0), F(0))):
                re, im = (x * x - y * y) / UNIT + c.x + c.r * u, 2 * x * y / UNIT + c.y + c.r * v
                assert (re - s.x) ** 2 + (im - s.y) ** 2 <= s.r**2


def test_a_multiple_of_the_period_is_refused():
    c, first = covering(-UNIT, 0, UNIT >> 14), Bound(0, 0, UNIT >> 6)
    assert returns(first, c, 2) and not returns(first, c, 4)


def test_layers_and_scope_are_disclosed():
    code = "\n".join(row for row in FINITE.read_text(encoding="utf-8").splitlines() if not row.startswith("#")).lower()
    assert not [w for w in ("disc", "disk", "circle", "interior", "wake", "component of", "attract", "hyperbolic", "bridge") if w in code]
    adapter = ADAPTER.read_text(encoding="utf-8")
    for name in ("undecided_square_misses_every_component", "box_components_bear_on_residual_closure"):
        assert f"def {name}() -> Bool:\n    return False" in adapter
    doc = DOC.read_text(encoding="utf-8")
    assert "C1 is not proved" in doc and "is not a verdict" in doc
