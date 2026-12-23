"""The computed two-ray separator catalogue against independent oracles."""

from __future__ import annotations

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
from reference.python.c1.two_ray_catalogue_reference import (  # noqa: E402
    MAX_DENOMINATOR, catalogue, co_landing, code_order, lavaurs_pairs, linked,
)

ENTRYPOINT = "kernel/mojo/entrypoints/two_ray_catalogue.mojo"
KERNEL = ROOT / "kernel/mojo/c1/separator/two_ray_catalogue.mojo"
DOC = ROOT / "docs/C1_two_ray_catalogue.md"


@cache
def cat(n: int) -> tuple:
    return tuple(catalogue(n))


def landing_classes(pairs) -> list[set]:
    classes: list[set] = []
    for a, b in pairs:
        hit = [c for c in classes if a in c or b in c]
        classes = [c for c in classes if c not in hit] + [set().union({a, b}, *hit)]
    return classes


def test_periodic_verdicts_are_lavaurs_pairing():
    expected = lavaurs_pairs(7)
    angles = sorted({x for pair in expected for x in pair})
    assert {p for p in combinations(angles, 2) if co_landing(*p)} == expected


def test_known_misiurewicz_rays_and_non_separators():
    assert all(co_landing(*p) for p in combinations((F(9, 56), F(11, 56), F(15, 56)), 2))
    for a, b in ((F(1, 3), F(1, 2)), (F(1, 6), F(5, 6)), (F(1, 7), F(4, 7)), (F(1, 3), F(1, 3)), (F(0), F(1, 3))):
        assert co_landing(a, b) is False and co_landing(b, a) is False


def test_out_of_scope_addresses_are_refused_not_decided():
    assert co_landing(F(1, MAX_DENOMINATOR + 1), F(1, 3)) is None
    assert co_landing(F(1), F(1, 3)) is None


def test_co_landing_is_transitive_and_classes_are_unlinked():
    classes = landing_classes(cat(63))
    assert {frozenset(p) for p in cat(63)} == {frozenset(p) for c in classes for p in combinations(c, 2)}
    chords = [[tuple(sorted(p)) for p in combinations(c, 2)] for c in classes]
    assert not any(linked(x, y) for u, v in combinations(chords, 2) for x in u for y in v)


def test_a_pair_enters_exactly_at_its_height():
    full = cat(63)
    assert len(set(full)) == len(full) and all(code_order(a) < code_order(b) for a, b in full)
    for n in (1, 2, 3, 14, 15, 31):
        assert set(cat(n)) == {p for p in full if max(x.denominator for x in p) <= n}


def test_mojo_catalogue_is_the_reference_catalogue():
    run = subprocess.run(mojo_run(ENTRYPOINT), cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    ratio = lambda x: f"{x.numerator}/{x.denominator}"  # noqa: E731
    assert run.stdout.splitlines() == [f"{ratio(a)} {ratio(b)}" for a, b in cat(63)]


def test_scope_is_disclosed_and_the_block_is_not_promoted():
    src, doc = KERNEL.read_text(encoding="utf-8"), DOC.read_text(encoding="utf-8")
    for name in ("catalogue_covers_component_arc_separators", "absence_from_a_prefix_proves_same_fiber"):
        assert f"def {name}() -> Bool:\n    return False" in src
    assert "stays `SCAFFOLDED`" in doc and "C1 is not proved" in doc
    assert f"comptime MAX_DENOMINATOR = {MAX_DENOMINATOR}" in src
