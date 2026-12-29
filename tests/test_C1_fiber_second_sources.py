"""Second sources for the lemmas of On Fibers that are only sketched there."""

from __future__ import annotations

import sys
from fractions import Fraction as Q
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from reference.python.c1.representative_separation_reference import root_pairs  # noqa: E402
from reference.python.c1.two_ray_catalogue_reference import co_landing  # noqa: E402

NOTE = (ROOT / "docs/C1_fiber_second_sources.md").read_text(encoding="utf-8")
KERNEL = (ROOT / "kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo").read_text(encoding="utf-8")

PRIMITIVE = [(Q(3, 7), Q(4, 7)), (Q(1, 5), Q(4, 15)), (Q(7, 15), Q(8, 15))]
MISIUREWICZ = [(Q(1, 2),), (Q(1, 6),), (Q(5, 12), Q(7, 12)), (Q(9, 56), Q(11, 56), Q(15, 56))]


def distance_around(lo: Q, hi: Q, bound: int) -> Q:
    """How closely a periodic pair of ray period at most `bound` encloses [lo, hi]."""
    return min(max(lo - a, b - hi) for n in range(2, bound + 1) for a, b in root_pairs(n) if a < lo and hi < b)


def distance_within(lo: Q, hi: Q, bound: int) -> Q:
    """How closely such a pair fills (lo, hi) from inside."""
    return min(max(a - lo, hi - b) for n in range(2, bound + 1) for a, b in root_pairs(n) if lo < a and b < hi)


def approaches(distance, lo: Q, hi: Q) -> bool:
    """A larger period bound gets strictly closer, and period ten is within 1/50."""
    return distance(lo, hi, 10) < min(distance(lo, hi, 6), Q(1, 50))


@pytest.mark.parametrize("pair", PRIMITIVE)
def test_periodic_pairs_approach_a_primitive_root_from_outside(pair):
    assert co_landing(*pair)
    assert approaches(distance_around, *pair)


@pytest.mark.parametrize("angles", MISIUREWICZ)
def test_periodic_pairs_approach_a_misiurewicz_point_in_every_gap(angles):
    gaps = list(zip(angles, angles[1:]))
    assert all(co_landing(*gap) for gap in gaps)
    assert approaches(distance_around, angles[0], angles[-1])
    assert all(approaches(distance_within, *gap) for gap in gaps)


def test_the_kernel_pins_the_files_the_note_read():
    for name in ("MISIUREWICZ_SOURCE", "PARABOLIC_SOURCE"):
        for field in ("VERSION", "SHA256"):
            assert KERNEL.split(f'comptime {name}_{field} = "')[1].split('"')[0] in NOTE


def test_every_step_the_kernel_names_is_written_and_none_is_attributed_to_a_source():
    for step in ("Step A", "Step B", "Step C", "Step D"):
        assert f"**{step} (" in NOTE
    assert "arguments of this repository, not of the sources" in NOTE and "C1 is not proved" in NOTE
