"""Sides of periodic ray pairs certified for whole squares of parameters."""

from __future__ import annotations

import random
import subprocess
import sys
from fractions import Fraction as F
from functools import cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1 import box_side_reference  # noqa: E402
from reference.python.c1.box_side_reference import UNIT, box_side, covering, root_bound  # noqa: E402
from reference.python.c1.representative_separation_reference import (  # noqa: E402
    Representative, encloses, inside, root_pairs,
)

KERNEL = ROOT / "kernel/mojo/c1/bridge/box_side_adapter.mojo"
DOC = ROOT / "docs/C1_box_side_certificates.md"
CENTERS = [(0, 0), (-1048576, 0), (-2097152, 0), (0, 1048576), (-1469218, 0), (-1840125, 0), (-1374389, 0),
           (-128514, 781042), (-762210, 198076), (314573, 524288), (419430, 419430), (-786432, 0)]
PAIRS = [(n, p) for n in range(2, 6) for p in root_pairs(n)]


def residues(n: int, p) -> tuple[int, int]:
    return tuple(int(x * (2**n - 1)) for x in p)


@cache
def side(n: int, p, x: int, y: int, exponent: int) -> tuple[str, int]:
    """The square of half-width 2^-exponent around (x, y)/2^20."""
    return box_side(*residues(n, p), n, covering(4 * x, 4 * y, UNIT >> exponent))


def real_center(polynomial, lo: F, hi: F) -> int:
    """A sign change certifies a real root of the center polynomial within 2^-20 of the returned numerator."""
    while hi - lo > F(1, 2**21):
        mid = (lo + hi) / 2
        lo, hi = (lo, mid) if polynomial(lo) * polynomial(mid) <= 0 else (mid, hi)
    return round(lo * 2**20)


def critical(c: F, n: int) -> F:
    z = F(0)
    for _ in range(n):
        z = z * z + c
    return z


def test_kernel_and_reference_agree_line_for_line():
    run = subprocess.run(mojo_run("kernel/mojo/entrypoints/box_sides.mojo"), cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    assert run.stdout.splitlines() == [
        " ".join(map(str, (x, y, e, *residues(n, p), n, *side(n, p, x, y, e))))
        for x, y in CENTERS for e in (8, 12, 16) for n, p in PAIRS]


def test_named_parameters_are_on_the_side_their_ray_data_give():
    """Independent oracle: the order of parameter rays, for points whose ray or root pair is known."""
    real = [((F(3, 7), F(4, 7)), 3, F(-9, 5), F(-17, 10)), ((F(2, 5), F(3, 5)), 4, F(-27, 20), F(-5, 4)),
            ((F(7, 15), F(8, 15)), 4, F(-199, 100), F(-19, 10))]
    named = [(Representative("misiurewicz", F(1, 2)), -2 * 2**20, 0), (Representative("misiurewicz", F(1, 6)), 0, 2**20),
             (Representative("center", (F(0), F(1))), 0, 0), (Representative("center", (F(1, 3), F(2, 3))), -(2**20), 0)]
    named += [(Representative("center", p), real_center(lambda c, n=n: critical(c, n), lo, hi), 0) for p, n, lo, hi in real]
    for x, re, im in named:
        for n, p in PAIRS:
            assert side(n, p, re, im, 16)[0] == ("INSIDE" if inside(p, x) else "OUTSIDE"), (x, p)


def test_verdicts_respect_nesting_of_wakes_conjugation_and_smaller_squares():
    rng = random.Random(1)
    for _ in range(12):
        x, y = rng.randrange(-2 * 2**20, 2**19), rng.randrange(-(2**20), 2**20)
        verdict = {p: side(n, p, x, y, 10)[0] for n, p in PAIRS}
        for n, p in PAIRS:
            mirrored = side(n, (1 - p[1], 1 - p[0]), x, -y, 10)[0]
            assert {verdict[p], mirrored} != {"INSIDE", "OUTSIDE"}
            assert {verdict[p], side(n, p, x + 256, y - 256, 12)[0]} != {"INSIDE", "OUTSIDE"}
            for _, q in PAIRS:
                if verdict[p] == "INSIDE" and encloses(q, p):
                    assert verdict[q] != "OUTSIDE"
                if verdict[p] == verdict[q] == "INSIDE":
                    assert p == q or encloses(p, q) or encloses(q, p)


def test_two_unnamed_real_parameters_are_separated():
    """Squares around the period-doubling limit and around a point of the airplane's side."""
    pair = (26, 37)
    assert (F(26, 63), F(37, 63)) in root_pairs(6)
    assert box_side(*pair, 6, covering(4 * -1469218, 0, UNIT >> 14))[0] == "OUTSIDE"
    assert box_side(*pair, 6, covering(4 * -1600000, 0, UNIT >> 14))[0] == "INSIDE"


def test_every_pair_is_decided_at_a_point_far_from_all_roots():
    for n in (6, 7):
        assert all(box_side(*residues(n, p), n, covering(-2 * UNIT, 0, UNIT >> 14))[0]
                   == ("INSIDE" if p[0] < F(1, 2) < p[1] else "OUTSIDE") for p in root_pairs(n))


def test_a_square_that_meets_the_separator_is_never_decided():
    for exponent in (1, 4, 8, 16, 20):
        assert side(2, (F(1, 3), F(2, 3)), -786432, 0, exponent)[0] == "UNRESOLVED"


def test_root_disc_holds_the_roots_of_exact_squares():
    rng = random.Random(2)
    for _ in range(300):
        d, c = (covering(rng.randrange(-9 * UNIT, 9 * UNIT), rng.randrange(-9 * UNIT, 9 * UNIT), rng.randrange(1, UNIT)) for _ in "dc")
        s = root_bound(d, c)
        if s is None:
            continue
        # For w on the rim of s, w^2 is at least as far from the center of d - c as the two radii together.
        for a, b in ((F(1), F(0)), (F(3, 5), F(4, 5)), (F(-5, 13), F(12, 13)), (F(-4, 5), F(-3, 5)), (F(0), F(-1))):
            x, y = s.x + s.r * a, s.y + s.r * b
            assert ((x * x - y * y) / UNIT - (d.x - c.x)) ** 2 + (2 * x * y / UNIT - (d.y - c.y)) ** 2 >= (d.r + c.r) ** 2


def test_root_step_fits_a_signed_64_bit_integer(monkeypatch):
    squares, residuals = [], []

    def measured(d, c):
        mx, my = d.x - c.x, d.y - c.y
        s = root_bound(d, c)
        squares.append(mx * mx + my * my)
        if s:
            residuals.append((s.x**2 - s.y**2 - mx * UNIT) ** 2 + (2 * s.x * s.y - my * UNIT) ** 2)
        return s

    monkeypatch.setattr(box_side_reference, "root_bound", measured)
    for x, y in [*CENTERS, (0, 9 * 2**18 - 2**10)]:
        for n, p in [(2, root_pairs(2)[0]), (5, root_pairs(5)[-1]), (7, root_pairs(7)[0])]:
            box_side(*residues(n, p), n, covering(4 * x, 4 * y, UNIT >> 12))
    assert max(squares) < 2**61 and max(residuals) < 2**59


def test_scope_is_disclosed():
    doc = DOC.read_text(encoding="utf-8")
    assert "C1 is not proved" in doc and "`UNRESOLVED` is not a verdict" in doc
    assert "def box_sides_bear_on_residual_closure() -> Bool:\n    return False" in KERNEL.read_text(encoding="utf-8")


def test_the_finite_checker_names_no_disc_and_the_adapter_carries_the_reading():
    finite = (ROOT / "kernel/mojo/c1/separator/ray_traps.mojo").read_text(encoding="utf-8")
    code = "\n".join(line for line in finite.splitlines() if not line.startswith("#")).lower()
    assert not [w for w in ("disc", "disk", "circle", "interior", "wake", "landing", "julia") if w in code]
    assert "bridge" not in code
    assert "read as the closed disc" in KERNEL.read_text(encoding="utf-8")
