"""Independent replay of the native finite atlas structure witnesses.

The producer lives in the Mojo kernel. This suite reads its emitted JSON and
recomputes the exact finite predicates using Python's arbitrary-precision
integers, Fraction arithmetic and independent reference routines. It tests a
finite combinatorial/algebraic record, not a landing theorem or C1.
"""

from __future__ import annotations

import copy
import json
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))

from mojo_include import mojo_run  # noqa: E402
from reference.python.atlas import structure_names_reference as sn  # noqa: E402
from reference.python.c1 import kneading_reference as kr  # noqa: E402

SRC = "kernel/mojo/entrypoints/atlas_structure_certificates.mojo"
ATLAS = {row["id"]: row for row in sn.load()}
COMPONENTS = {key: entry for key, entry in ATLAS.items() if entry["kind"] == "hyperbolic-component"}


def _unique_object(items: list[tuple[str, object]]) -> dict:
    out = {}
    for key, value in items:
        assert key not in out, f"duplicate key in certificate JSON: {key}"
        out[key] = value
    return out


def _reject_inexact(token: str) -> None:
    pytest.fail(f"non-exact JSON token in atlas certificate: {token}")


@pytest.fixture(scope="module")
def certificate_data() -> dict:
    result = subprocess.run(mojo_run(SRC), cwd=ROOT, capture_output=True, text=True, check=False)
    assert result.returncode == 0, result.stdout + result.stderr
    return json.loads(result.stdout, object_pairs_hook=_unique_object,
                      parse_float=_reject_inexact, parse_constant=_reject_inexact)


@pytest.fixture(scope="module")
def component_witnesses(certificate_data: dict) -> dict[str, dict]:
    assert type(certificate_data["schema_version"]) is int and certificate_data["schema_version"] == 1
    rows = certificate_data["component_witnesses"]
    assert isinstance(rows, list)
    by_id = {row["structure_id"]: row for row in rows}
    # Dict construction is not a completeness check by itself: a duplicate row
    # could hide in a mapping that otherwise has the expected keys.
    assert len(by_id) == len(rows)
    assert set(by_id) == set(COMPONENTS)
    return by_id


def _residue_orbit(start: int, denominator: int) -> list[int]:
    out: list[int] = []
    residue = start
    while residue not in out:
        out.append(residue)
        residue = 2 * residue % denominator
    assert residue == start, "expected a purely periodic address"
    return out


def _mod2_polynomial(coeffs) -> int:
    # Encode a polynomial in F_2[X] as an integer bitset; reduction is XOR,
    # independently of the producer's polynomial kernel.
    return sum((int(coefficient) & 1) << index for index, coefficient in enumerate(coeffs))


def _mod2_remainder(a: int, b: int) -> int:
    assert b
    while a and a.bit_length() >= b.bit_length():
        a ^= b << (a.bit_length() - b.bit_length())
    return a


def _mod2_gcd(a: int, b: int) -> int:
    while b:
        a, b = b, _mod2_remainder(a, b)
    return a


def replay_component(row: dict, entry: dict) -> None:
    """Require both catalogue identity and the mathematical content of each witness."""
    assert row["structure_id"] == entry["id"]
    n = row["period"]
    assert type(n) is int and n == entry["period"] and n >= 1
    den = row["denominator"]
    assert type(den) is int and den == 2**n - 1

    raw_roots = row["root_numerators"]
    assert isinstance(raw_roots, list)
    assert len(raw_roots) == (1 if n == 1 else 2)
    assert all(type(a) is int and 0 <= a < den for a in raw_roots)
    assert raw_roots == sorted(set(raw_roots))
    roots = [Fraction(a, den) for a in raw_roots]
    assert roots == [Fraction(a) for a in entry["root_angles"]]
    orbits = [_residue_orbit(a, den) for a in raw_roots]
    assert all(len(orbit) == n for orbit in orbits)
    assert row["doubling_orbits"] == orbits

    # In the cusp case, theta=0 is the sole root address. The reference
    # kneading period function deliberately excludes zero.
    expected_prefix = [] if n == 1 else kr.kneading_prefix(roots[0])
    assert row["kneading_prefix"] == expected_prefix
    if n > 1:
        assert all(kr.kneading_prefix(a) == expected_prefix for a in roots)
    assert row["internal_address"] == sn.internal_address(roots[0]) == entry["internal_address"]

    if entry.get("parent") == "main-cardioid":
        rotation = Fraction(entry["rotation"])
        p, q = rotation.numerator, rotation.denominator
        assert row["rotation"] == [p, q]
        rotation_cycle = sorted(orbits[0])
        assert len(rotation_cycle) == q == n
        assert raw_roots[1] in rotation_cycle
        assert row["sorted_rotation_cycle"] == rotation_cycle
        # The cyclic permutation is actually rotation by p places, rather
        # than merely a q-cycle, and the two rays bound its unique shortest gap.
        assert all(2 * a % den == rotation_cycle[(i + p) % q] for i, a in enumerate(rotation_cycle))
        gaps = sorted(((rotation_cycle[(i + 1) % q] - a) % den, a,
                       rotation_cycle[(i + 1) % q]) for i, a in enumerate(rotation_cycle))
        gap, left, right = gaps[0]
        assert gap > 0 and gap < gaps[1][0]
        assert [left, right] == raw_roots
        assert row["shortest_gap"] == gap
        assert row["rotation_verified"] is True
        assert row["tuned_parent"] is None and row["tuning_verified"] is None
    elif entry.get("parent") is not None:
        parent = ATLAS[entry["parent"]]
        assert row["tuned_parent"] == parent["id"]
        assert row["tuning_verified"] is True
        assert roots == list(sn.limb_angles(parent, Fraction(entry["rotation"])))
        assert row["rotation"] is None and row["rotation_verified"] is None
        assert row["sorted_rotation_cycle"] == [] and row["shortest_gap"] is None
    else:
        assert row["rotation"] is None and row["rotation_verified"] is None
        assert row["sorted_rotation_cycle"] == [] and row["shortest_gap"] is None
        assert row["tuned_parent"] is None and row["tuning_verified"] is None

    coeffs = row["center_polynomial"]
    assert isinstance(coeffs, list) and len(coeffs) >= 2
    assert all(type(a) is int for a in coeffs)
    assert coeffs == entry["center_polynomial"]
    # Exact integer divisibility + exclusions against every proper divisor.
    assert sn.exact_center_factor(coeffs, n)
    p = sn.poly(*coeffs)
    assert sn.squarefree(p)
    assert row["center_factor_divides"] is True
    assert row["center_exact_period"] is True
    assert row["center_squarefree"] is True

    # Replay the declared finite-field witness as well as the characteristic-
    # zero predicate; a different prime is not this version of the witness.
    assert row["witness_prime"] == 2
    assert coeffs[-1] % 2 == 1, "reduction must preserve degree"
    mod2 = _mod2_polynomial(coeffs)
    mod2_deriv = _mod2_polynomial([i * coeffs[i] for i in range(1, len(coeffs))])
    assert _mod2_gcd(mod2, mod2_deriv) == 1
    # Every collision Q_j-Q_i through the minimal horizon except
    # (i,j)=(0,n) is forbidden, not just earlier returns to zero.
    # Subtraction in F_2[X] is XOR in this independent encoding.
    orbit_polys = [_mod2_polynomial(sn.gleason(j)) for j in range(n + 1)]
    assert _mod2_remainder(orbit_polys[n], mod2) == 0
    for i in range(n):
        for j in range(i + 1, n + 1):
            if (i, j) != (0, n):
                assert _mod2_gcd(mod2, orbit_polys[j] ^ orbit_polys[i]) == 1

    assert row["addresses_verified"] is True and row["finite_verified"] is True
    assert row["localization_supplied"] is False
    assert row["landing_association_accepted"] is False
    assert row["proves_c1"] is False


@pytest.mark.parametrize("structure_id", sorted(COMPONENTS))
def test_native_component_witness_replays(component_witnesses: dict[str, dict], structure_id: str) -> None:
    replay_component(component_witnesses[structure_id], COMPONENTS[structure_id])


@pytest.mark.parametrize("structure_id, key, invalid", [
    ("bulb-1/3", "root_numerators", [1, 3]),  # same exact period, wrong partner
    ("bulb-1/3", "doubling_orbits", [[1, 2], [2, 4, 1]]),  # missing residue
    ("bulb-1/3", "doubling_orbits", [[1, 2, 4, 1], [2, 4, 1]]),  # forged closing duplicate
    ("bulb-1/3", "rotation", [2, 3]),  # a q-cycle alone is insufficient
    ("bulb-1/3", "shortest_gap", 2),  # non-characteristic gap
    ("bulb-1/2.1/2", "tuned_parent", "bulb-1/3"),
    ("airplane-component", "center_polynomial", [1, 1]),  # lower-cycle factor
    ("bulb-1/4", "witness_prime", 3),
    ("bulb-1/3", "localization_supplied", True),
    ("airplane-component", "landing_association_accepted", True),
    ("main-cardioid", "proves_c1", True),
])
def test_independent_component_replay_rejects_forged_witnesses(
    component_witnesses: dict[str, dict], structure_id: str, key: str, invalid: object,
) -> None:
    # This is an adversarial control of the external replay, not a claim that
    # the producer accepts arbitrary JSON as a native input format.
    forged = copy.deepcopy(component_witnesses[structure_id])
    forged[key] = invalid
    with pytest.raises(AssertionError):
        replay_component(forged, COMPONENTS[structure_id])


def test_component_native_adversarial_controls(mojo_smoke) -> None:
    # The kernel's own verifier rejects missing or duplicated orbit entries,
    # incorrect minimal periods, false rotations/pairs, false center factors,
    # and invalid witness primes. The independent replay above is additional
    # evidence, not a substitute for executing these native controls.
    assert mojo_smoke.case_passed("atlas component witnesses"), mojo_smoke.output


def test_version_one_section_contract(certificate_data: dict) -> None:
    assert set(certificate_data) == {
        "schema_version", "component_witnesses", "rational_misiurewicz_witnesses", "cascade_witnesses",
    }
