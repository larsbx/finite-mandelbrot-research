#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/root_separation.mojo.

Which roots of hyperbolic components are separated by a periodic ray pair, and
which lie in the closure of one component. Statement, proof and sources:
docs/C1_fiber_separator_family.md. Usage: root_separation_reference.py
"""

from __future__ import annotations

import sys
from collections import Counter
from fractions import Fraction
from functools import cache
from itertools import combinations
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3]))

from reference.python.c1.two_ray_catalogue_reference import Pair, lavaurs_pairs, portrait_classes  # noqa: E402

MAIN: Pair = (Fraction(0), Fraction(1))


@cache
def root_pairs(period: int) -> tuple[Pair, ...]:
    """The periodic ray pairs of exact ray period `period`, ascending; (0, 1) for period one."""
    if period == 1:
        return (MAIN,)
    return tuple(sorted(lavaurs_pairs(period) - lavaurs_pairs(period - 1)))


def encloses(r: Pair, p: Pair) -> bool:
    return r != p and r[0] <= p[0] and p[1] <= r[1]


def components_at(p: Pair, period: int) -> set[Pair]:
    """Components, named by their root pairs, whose closure contains the root of p."""
    den = 2**period - 1
    orbit_period = 1 if p == MAIN else len(portrait_classes(int(p[0] * den), int(p[1] * den), den))
    if orbit_period == period:
        return {p}
    return {p, min((r for r in root_pairs(orbit_period) if encloses(r, p)), key=lambda r: r[1] - r[0])}


def separating_pair(p: Pair, q: Pair, bound: int) -> Pair | None:
    """The first periodic ray pair of period at most `bound`, avoiding both roots, that separates them."""
    return next((r for n in range(1, bound + 1) for r in root_pairs(n)
                 if r not in (p, q) and encloses(r, p) != encloses(r, q)), None)


def root_separation(p: Pair, m: int, q: Pair, n: int, bound: int) -> tuple[str, Pair | None]:
    """p, q of ray periods m, n. UNRESOLVED reports the bound, never a fiber relation."""
    if p == q:
        return "SAME_ROOT", None
    if components_at(p, m) & components_at(q, n):
        return "COMMON_CLOSURE", None
    witness = separating_pair(p, q, bound)
    return ("SEPARATED" if witness else "UNRESOLVED"), witness


def table(max_period: int, bound: int) -> list[tuple[Pair, Pair, str, Pair | None]]:
    roots = [(p, n) for n in range(1, max_period + 1) for p in root_pairs(n)]
    return [(p, q, *root_separation(p, m, q, n, bound)) for (p, m), (q, n) in combinations(roots, 2)]


def main() -> int:
    verdicts = Counter(row[2] for row in table(4, 6))
    assert not verdicts["UNRESOLVED"]
    print(f"OK: roots of ray period at most four: {dict(verdicts)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
