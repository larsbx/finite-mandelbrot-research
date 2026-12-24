"""Ray pairs against the classical fiber definition, on roots of hyperbolic components."""

from __future__ import annotations

import subprocess
import sys
from collections import Counter
from fractions import Fraction as F
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.root_separation_reference import (  # noqa: E402
    MAIN, components_at, root_pairs, root_separation, separating_pair, table,
)

KERNEL = ROOT / "kernel/mojo/c1/separator/root_separation.mojo"
DOC = ROOT / "docs/C1_fiber_separator_family.md"
RABBIT, BASILICA, DOUBLED = (F(1, 7), F(2, 7)), (F(1, 3), F(2, 3)), (F(2, 5), F(3, 5))


def words(pair, period: int) -> set[str]:
    """The repeating binary words of the two rays."""
    return {format(int(x * (2**period - 1)), f"0{period}b") for x in pair}


def test_every_two_roots_are_separated_or_share_a_closure_and_never_both():
    rows = table(6, 10)
    assert Counter(row[2] for row in rows) == {"SEPARATED": 1303, "COMMON_CLOSURE": 75}
    assert all(separating_pair(p, q, 10) is None for p, q, verdict, _ in rows if verdict == "COMMON_CLOSURE")


def test_ray_pair_non_separation_is_not_transitive():
    assert separating_pair(RABBIT, BASILICA, 10) is None and separating_pair(BASILICA, DOUBLED, 10) is None
    assert root_separation(RABBIT, 3, DOUBLED, 4, 10) == ("SEPARATED", BASILICA)


def test_the_other_component_at_a_satellite_root_is_its_tuning_parent():
    """Independent oracle: the rays of a satellite are spelled in the two ray words of its parent."""
    satellites = 0
    for n in range(2, 10):
        for p in root_pairs(n):
            for parent in components_at(p, n) - {p}:
                k = next(k for k in range(1, n) if parent in root_pairs(k))
                spelled = {w[i:i + k] for w in words(p, n) for i in range(0, n, k)}
                assert spelled == ({"0", "1"} if parent == MAIN else words(parent, k))
                satellites += 1
    assert satellites == 47


def test_mojo_verdicts_are_the_reference_verdicts():
    run = subprocess.run(mojo_run("kernel/mojo/entrypoints/root_separation.mojo"),
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    period = {p: n for n in range(1, 8) for p in root_pairs(n)}

    def shown(p):
        den = 2 ** period[p] - 1
        return f"{int(p[0] * den)},{int(p[1] * den)}/{den}"

    assert run.stdout.splitlines() == [
        " ".join([shown(p), shown(q), verdict] + ([shown(w)] if w else [])) for p, q, verdict, w in table(5, 7)]


def test_scope_is_disclosed_and_no_block_is_promoted():
    src, doc = KERNEL.read_text(encoding="utf-8"), DOC.read_text(encoding="utf-8")
    for name in ("ray_pair_non_separation_is_the_fiber_relation", "unresolved_means_same_fiber"):
        assert f"def {name}() -> Bool:\n    return False" in src
    assert "stay `SCAFFOLDED`" in doc and "C1 is not proved" in doc
