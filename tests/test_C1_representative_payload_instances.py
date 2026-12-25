"""Theorem-tag payload instances on roots, centers and Misiurewicz points."""

from __future__ import annotations

import subprocess
import sys
from collections import Counter
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.c1.representative_separation_reference import (  # noqa: E402
    MAIN, components_at, ray_period, representatives, root_pairs, table,
)

KERNEL = ROOT / "kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo"
DOCS = ROOT / "docs"


def ray_type(x: Fraction) -> tuple[int, int]:
    """Preperiod is the 2-adic valuation of the denominator; period is the order of 2 modulo its odd part."""
    preperiod = next(l for l in range(64) if x.denominator % 2 ** (l + 1))
    odd = x.denominator >> preperiod
    return preperiod, next(k for k in range(1, odd + 1) if (2**k - 1) % odd == 0)


def cycles(p) -> int:
    """How many doubling cycles the rays of the portrait form: both rays on one orbit, or two orbits."""
    orbit = {p[0] * 2**i % 1 for i in range(ray_period(p))}
    return 1 if p == MAIN or p[1] in orbit else 2


def portrait_line(p) -> str:
    """Rays per point is ray period times cycles over orbit period; the orbit period is that of the parent."""
    n = ray_period(p)
    orbit_period = min(map(ray_period, components_at(p)))
    assert (orbit_period < n) == (cycles(p) == 1 and p != MAIN)
    den = 2**n - 1
    return f"portrait:{int(p[0] * den)},{int(p[1] * den)}/{den} {orbit_period} {n} {n * cycles(p) // orbit_period} paired"


def expected_lines() -> list[str]:
    listed = representatives(4, 14)
    lines = [portrait_line(p) for n in range(1, 5) for p in root_pairs(n)]
    for x in listed:
        if x.kind == "misiurewicz":
            name, (l, k) = str(x.name), ray_type(x.name)
        else:
            den = 2 ** ray_period(x.name) - 1
            name, (l, k) = f"{int(x.name[0] * den)},{int(x.name[1] * den)}/{den}", ray_type(x.name[0])
        lines.append(f"{x.kind}:{name} {l} {k} {'-' if x.kind == 'center' else 'landing'} trivial-fiber")
    for bound in (3, 7):
        verdicts = Counter(row[2] for row in table(listed, bound))
        lines.append(f"bound {bound} admitted {verdicts.total() - verdicts['UNRESOLVED']}")
    return lines


def test_admitted_payloads_are_the_expected_ones():
    run = subprocess.run(mojo_run("kernel/mojo/entrypoints/representative_payloads.mojo"),
                         cwd=ROOT, capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stderr
    assert run.stdout.splitlines() == expected_lines()


def test_the_pairs_of_each_period_are_as_many_as_the_source_counts():
    """Milnor, Cor. 5.3: half the number of angles of exact period n."""
    exact: dict[int, int] = {}
    for n in range(1, 10):
        exact[n] = 2**n - 1 - sum(exact[d] for d in range(1, n) if n % d == 0)
        assert n == 1 or 2 * len(root_pairs(n)) == exact[n]


def test_a_search_bound_too_small_leaves_pairs_without_a_payload():
    small, full = (int(line.split()[-1]) for line in expected_lines()[-2:])
    assert small < full == 990


def test_pinned_sources_are_the_ones_the_notes_read():
    src = KERNEL.read_text(encoding="utf-8")
    for name, note in (("PORTRAITS", "C1_two_ray_catalogue.md"), ("RAYS", "C1_two_ray_catalogue.md"), ("FIBERS", "C1_fiber_separator_family.md")):
        text = (DOCS / note).read_text(encoding="utf-8")
        for field in ("VERSION", "SHA256"):
            assert src.split(f"comptime {name}_{field} = \"")[1].split('"')[0] in text


def test_scope_is_disclosed_and_no_block_is_promoted():
    src = KERNEL.read_text(encoding="utf-8")
    doc = (DOCS / "C1_representative_payload_instances.md").read_text(encoding="utf-8")
    for name in ("instances_discharge_the_payload_block", "instances_bear_on_residual_closure"):
        assert f"def {name}() -> Bool:\n    return False" in src
    assert "stay `SCAFFOLDED`" in doc and "C1 is not proved" in doc
