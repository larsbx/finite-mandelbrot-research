"""Independent replay of the finite period-doubling prefix, not its limit."""
from fractions import Fraction
import json
from pathlib import Path
import subprocess
import sys
import tomllib

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from mojo_include import mojo_run  # noqa: E402


def periodic_word(address):
    current = address
    bits = []
    while True:
        current *= 2
        bits.append(int(current))
        current %= 1
        if current == address:
            return bits


def tune(address, blocks):
    word = [bit for digit in periodic_word(address) for bit in blocks[digit]]
    numerator = 0
    for digit in word:
        numerator = 2 * numerator + digit
    return Fraction(numerator, (1 << len(word)) - 1)


def test_cascade_witness_replays_catalogue():
    result = subprocess.run(
        mojo_run("kernel/mojo/entrypoints/atlas_structure_certificates.mojo"),
        cwd=ROOT, capture_output=True, text=True, check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    data = json.loads(result.stdout)
    assert data["schema_version"] == 1
    assert set(data) == {
        "schema_version", "component_witnesses", "rational_misiurewicz_witnesses",
        "cascade_witnesses",
    }
    (row,) = data["cascade_witnesses"]
    with (ROOT / "schemas/structure_names.toml").open("rb") as source:
        entries = {e["id"]: e for e in tomllib.load(source)["entry"]}
    declared = entries["feigenbaum-cascade"]
    assert row["id"] == declared["id"]
    assert row["generator"] == declared["generator"]
    pairs = [(Fraction(*level["lo"]), Fraction(*level["hi"])) for level in row["levels"]]
    assert pairs == [tuple(map(Fraction, pair)) for pair in declared["levels"]]
    blocks = [periodic_word(Fraction(s)) for s in entries[row["generator"]]["root_angles"]]
    for index, pair in enumerate(pairs):
        n = 2 ** (index + 1)
        assert row["levels"][index]["period"] == n
        assert all(len(periodic_word(a)) == n for a in pair)
        if index:
            assert tuple(tune(a, blocks) for a in pairs[index - 1]) == pair
    assert row["finite_prefix_valid"] is True
    assert row["limit_parameter_certified"] is False
    assert row["landing_association_certified"] is False
