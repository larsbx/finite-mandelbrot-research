"""Ray pairs against the classical fiber definition, on roots, centers and Misiurewicz points."""

from __future__ import annotations

import subprocess
import sys
from collections import Counter
from fractions import Fraction as F
from functools import cache
from itertools import combinations
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.representative_separation_reference import (  # noqa: E402
    MAIN, Representative, components_at, inside, kneading, ray_period, representatives, root_pairs, separating_pair,
    separation, table,
)

KERNEL = ROOT / "kernel/mojo/c1/separator/representative_separation.mojo"
DOC = ROOT / "docs/C1_fiber_separator_family.md"
RABBIT, BASILICA, DOUBLED = (Representative("root", (F(a, d), F(b, d))) for a, b, d in ((1, 2, 7), (1, 2, 3), (2, 3, 5)))


@cache
def misiurewicz(max_den: int) -> tuple:
    return tuple(x for x in representatives(1, max_den) if x.kind == "misiurewicz")


def words(pair, period: int) -> set[str]:
    """The repeating binary words of the two rays."""
    return {format(int(x * (2**period - 1)), f"0{period}b") for x in pair}


def test_every_two_roots_are_separated_or_share_a_closure_and_never_both():
    rows = table([x for x in representatives(6, 1) if x.kind == "root"], 10)
    assert Counter(row[2] for row in rows) == {"SEPARATED": 1303, "COMMON_CLOSURE": 75}
    assert all(separating_pair(x, y, 10) is None for x, y, verdict, _ in rows if verdict == "COMMON_CLOSURE")


def test_every_two_representatives_are_decided_and_no_verdict_conflicts():
    rows = table(representatives(5, 30), 10)
    verdicts = Counter(row[2] for row in rows)
    assert len(rows) == 10731 and set(verdicts) == {"SEPARATED", "COMMON_CLOSURE", "SAME_POINT"}
    assert all(separating_pair(x, y, 10) is None for x, y, verdict, _ in rows if verdict != "SEPARATED")


def test_ray_pair_non_separation_is_not_transitive():
    assert separating_pair(RABBIT, BASILICA, 10) is None and separating_pair(BASILICA, DOUBLED, 10) is None
    assert separation(RABBIT, DOUBLED, 10) == ("SEPARATED", BASILICA.name)


def test_the_other_component_at_a_satellite_root_is_its_tuning_parent():
    """Independent oracle: the rays of a satellite are spelled in the two ray words of its parent."""
    satellites = [(p, parent) for n in range(2, 10) for p in root_pairs(n) for parent in components_at(p) - {p}]
    assert len(satellites) == 47
    for p, parent in satellites:
        n, k = ray_period(p), ray_period(parent)
        spelled = {w[i:i + k] for w in words(p, n) for i in range(0, n, k)}
        assert spelled == ({"0", "1"} if parent == MAIN else words(parent, k))


def test_misiurewicz_sides_are_the_dynamical_ones():
    """Independent oracle: x is in the wake of r iff the dynamic rays of r land together at x."""
    def itinerary(t: F, x: F, length: int) -> list[bool]:
        return [x < 2 * (t * 2**i % 1) < x + 1 for i in range(length)]

    for x in misiurewicz(40):
        for n in range(2, 8):
            for r in root_pairs(n):
                assert inside(r, x) == (itinerary(r[0], x.name, n) == itinerary(r[1], x.name, n))


def test_kneading_difference_bounds_the_separating_period():
    bound, checked = 10, 0
    sequences = {x: kneading(x.name, bound) for x in misiurewicz(40)}
    for x, y in combinations(sequences, 2):
        for n in (n for n in range(1, bound + 1) if sequences[x][n - 1] != sequences[y][n - 1]):
            assert any(inside(r, x) != inside(r, y) for m in range(2, n + 1) if n % m == 0 for r in root_pairs(m))
            checked += 1
            break
    assert checked > 10000


def test_mojo_verdicts_are_the_reference_verdicts():
    run = subprocess.run(mojo_run("kernel/mojo/entrypoints/representative_separation.mojo"),
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr

    def pair(p) -> str:
        den = 2 ** ray_period(p) - 1
        return f"{int(p[0] * den)},{int(p[1] * den)}/{den}"

    def shown(x: Representative) -> str:
        return f"{x.kind}:{x.name if x.kind == 'misiurewicz' else pair(x.name)}"

    assert run.stdout.splitlines() == [
        " ".join([shown(x), shown(y), verdict] + ([pair(w)] if w else []))
        for x, y, verdict, w in table(representatives(4, 14), 7)]


def test_scope_is_disclosed_and_no_block_is_promoted():
    src, doc = KERNEL.read_text(encoding="utf-8"), DOC.read_text(encoding="utf-8")
    for name in ("ray_pair_non_separation_is_the_fiber_relation", "unresolved_means_same_fiber", "covers_every_parameter"):
        assert f"def {name}() -> Bool:\n    return False" in src
    assert "stay `SCAFFOLDED`" in doc and "C1 is not proved" in doc
