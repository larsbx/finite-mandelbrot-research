"""Independent exact replay of the named rational Misiurewicz witness rows.

The Mojo checker validates supplied recurrence traces and their first return.
Here the reference constructs those traces afresh using Python's arbitrary
precision integers and Fraction. The schema binding is checked both ways;
a matching type or a periodic residue set is NOT evidence of ray landing.
"""

from __future__ import annotations

import json
import subprocess
import sys
import tomllib
from fractions import Fraction
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from mojo_include import mojo_run  # noqa: E402

SRC = "kernel/mojo/entrypoints/atlas_structure_certificates.mojo"
ATLAS = tomllib.loads((ROOT / "schemas/structure_names.toml").read_text())["entry"]
ANCHORS = {
    e["id"]: e
    for e in ATLAS
    if e["kind"] == "misiurewicz-parameter" and "parameter" in e
}
EXPECTED_IDS = {"tip", "c-i", "c-minus-i"}


def first_repeat(start, step):
    """Construct a trace independently; include the final repeat and type."""
    seen = {}
    path = []
    state = start
    for _ in range(32):
        if state in seen:
            return path + [state], [seen[state], len(path) - seen[state]]
        seen[state] = len(path)
        path.append(state)
        state = step(state)
    raise AssertionError("the named witness exceeded the finite replay horizon")


def reference(entry):
    cx, cy = (Fraction(q) for q in entry["parameter"])
    assert cx.denominator == cy.denominator == 1
    c = (cx.numerator, cy.numerator)
    orbit, orbit_type = first_repeat(
        c, lambda z: (z[0] ** 2 - z[1] ** 2 + c[0], 2 * z[0] * z[1] + c[1])
    )
    (angle,) = map(Fraction, entry["angles"])
    trace, ray_type = first_repeat(angle, lambda x: (x * 2) % 1)
    cycle = sorted(trace[ray_type[0] : -1])
    assert orbit_type == entry["critical_orbit_type"]
    assert ray_type == entry["angle_type"]
    assert cycle == sorted(map(Fraction, entry["landing_cycle"]))
    assert ray_type[0] == orbit_type[0] and ray_type[1] % orbit_type[1] == 0
    return {
        "id": entry["id"],
        "parameter_re_im": list(c),
        "critical_value_type": orbit_type,
        "critical_value_trace": [list(z) for z in orbit],
        "ray_angle": [angle.numerator, angle.denominator],
        "ray_type": ray_type,
        "doubling_denominator": angle.denominator,
        "doubling_trace_numerators": [
            (angle.denominator * t).numerator for t in trace
        ],
        "declared_landing_cycle_numerators": [
            (angle.denominator * t).numerator for t in cycle
        ],
        "finite_replay_accepted": True,
        "ray_landing_association_accepted": False,
        "theorem_import_accepted": False,
        "fiber_triviality_accepted": False,
    }


@pytest.fixture(scope="module")
def emitted():
    result = subprocess.run(
        mojo_run(SRC), cwd=ROOT, capture_output=True, text=True, check=False
    )
    assert result.returncode == 0, result.stdout + result.stderr
    data = json.loads(
        result.stdout,
        parse_float=lambda s: pytest.fail(f"unexpected non-exact number {s}"),
    )
    assert data["schema_version"] == 1
    return data["rational_misiurewicz_witnesses"]


def test_schema_rational_anchors_match_exact_first_repeats():
    assert set(ANCHORS) == EXPECTED_IDS
    for anchor in ANCHORS.values():
        reference(anchor)


def test_named_records_cover_rational_anchors_without_duplicates(emitted):
    assert len(emitted) == len(ANCHORS)
    assert {r["id"] for r in emitted} == set(ANCHORS)


def test_every_named_record_match_independent_trace_and_scope(emitted):
    for row in emitted:
        assert row == reference(ANCHORS[row["id"]])


def test_matching_types_do_not_distinguish_conjugate_parameters():
    upper = reference(ANCHORS["c-i"])
    lower = reference(ANCHORS["c-minus-i"])
    assert upper["parameter_re_im"] != lower["parameter_re_im"]
    assert upper["ray_angle"] != lower["ray_angle"]
    for key in (
        "critical_value_type",
            "ray_type",
        "declared_landing_cycle_numerators",
    ):
        assert upper[key] == lower[key]
    # Type and periodic-residue equality cannot certify the ray-to-root link.
    assert not upper["ray_landing_association_accepted"]
    assert not lower["ray_landing_association_accepted"]
