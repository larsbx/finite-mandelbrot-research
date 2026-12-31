"""Theorem-tag payload instances for parameters given by squares."""

from __future__ import annotations

import subprocess
import sys
from itertools import combinations
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.box_component_reference import box_component, component_separator  # noqa: E402
from reference.python.c1.box_side_reference import UNIT, box_side, covering  # noqa: E402
from reference.python.c1.representative_separation_reference import MAIN, ray_period, root_pairs  # noqa: E402

KERNEL = ROOT / "kernel/mojo/c1/theorem_tags/square_payload_instances.mojo"
DOC = ROOT / "docs/C1_square_payload_instances.md"
BOUND = 4
# Tip, i, period-doubling limit, components of period 1, 2, 3, 4, a root, and an unnamed point.
SQUARES = ((14, -2 * UNIT, 0), (14, 0, UNIT), (16, -5876868, 0), (14, UNIT // 8, 0), (14, -UNIT, 0), (14, -7360490, 0),
           (16, -5497485, 0), (14, -3 * UNIT // 4, 0), (14, -3048840, 792304))


def numbers(p) -> str:
    n = 1 if p is None else ray_period(p)
    return "none" if p is None else f"{int(p[0] * (2**n - 1))} {int(p[1] * (2**n - 1))} {n}"


def expected() -> list[str]:
    discs = [covering(x, y, UNIT >> e) for e, x, y in SQUARES]
    pairs = [r for n in range(2, BOUND + 1) for r in root_pairs(n)]
    sides = [{r: box_side(*(int(v * (2 ** ray_period(r) - 1)) for v in r), ray_period(r), c)[0] for r in pairs} for c in discs]
    lines = [f"fiber {i} {numbers(box_component(c))}" for i, c in enumerate(discs)]
    return lines + [
        f"apart {i} {j} " + numbers(next((r for r in pairs if {sides[i][r], sides[j][r]} == {'INSIDE', 'OUTSIDE'}), None))
        for i, j in combinations(range(len(discs)), 2)]


def admitted() -> list[str]:
    run = subprocess.run([*mojo_run("kernel/mojo/entrypoints/square_payloads.mojo"), *(str(v) for s in SQUARES for v in s)],
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    return run.stdout.splitlines()


def test_admitted_payloads_are_the_ones_the_reference_expects():
    lines = admitted()
    assert lines == expected()
    named = {int(row.split()[1]) for row in lines if row.startswith("fiber") and not row.endswith("none")}
    assert named == {3, 4, 5, 6}
    # Squares in no named component are separated from each other as well.
    assert not [row for row in lines if row.startswith(("apart 0 1 ", "apart 0 2 ", "apart 1 2 ")) and row.endswith("none")]


def test_different_named_components_are_separated_at_one_of_their_roots():
    discs = {box_component(covering(x, y, UNIT >> e)): covering(x, y, UNIT >> e) for e, x, y in SQUARES[3:7]}
    assert MAIN in discs and len(discs) == 4
    for (p, c), (q, d) in combinations(discs.items(), 2):
        r = component_separator(p, q)
        n = ray_period(r)
        lo, hi = (int(v * (2**n - 1)) for v in r)
        assert {box_side(lo, hi, n, c)[0], box_side(lo, hi, n, d)[0]} == {"INSIDE", "OUTSIDE"}


def test_scope_is_disclosed_and_no_block_is_promoted():
    src, doc = KERNEL.read_text(encoding="utf-8"), DOC.read_text(encoding="utf-8")
    for name in ("square_payloads_certify_one_fiber_for_two_parameters", "square_payloads_discharge_the_payload_block",
                 "square_payloads_bear_on_residual_closure"):
        assert f"def {name}() -> Bool:\n    return False" in src
    assert "stay `SCAFFOLDED`" in doc and "C1 is not proved" in doc
