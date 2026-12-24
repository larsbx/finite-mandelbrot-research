#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/representative_separation.mojo.

Component roots, component centers and Misiurewicz points: the side of a
periodic ray pair each lies on, and the fiber relation between two of them.
Statements, proofs and sources: docs/C1_fiber_separator_family.md.
Usage: representative_separation_reference.py
"""

from __future__ import annotations

import sys
from collections import Counter
from fractions import Fraction
from functools import cache
from itertools import combinations
from math import gcd
from pathlib import Path
from typing import NamedTuple

sys.path.insert(0, str(Path(__file__).resolve().parents[3]))

from reference.python.c1.two_ray_catalogue_reference import (  # noqa: E402
    Pair, co_landing, lavaurs_pairs, portrait_classes,
)

MAIN: Pair = (Fraction(0), Fraction(1))


class Representative(NamedTuple):
    kind: str  # "root" | "center" | "misiurewicz"
    name: Pair | Fraction  # the root pair of the component, or one ray of the Misiurewicz point


@cache
def root_pairs(period: int) -> tuple[Pair, ...]:
    """The periodic ray pairs of exact ray period `period`, ascending; (0, 1) for period one."""
    if period == 1:
        return (MAIN,)
    return tuple(sorted(lavaurs_pairs(period) - lavaurs_pairs(period - 1)))


@cache
def ray_period(p: Pair) -> int:
    return 1 if p == MAIN else next(n for n in range(2, 64) if (2**n - 1) % p[0].denominator == 0)


def encloses(r: Pair, p: Pair) -> bool:
    return r != p and r[0] <= p[0] and p[1] <= r[1]


@cache
def components_at(p: Pair) -> frozenset[Pair]:
    """Components, named by their root pairs, whose closure contains the root of p."""
    period = ray_period(p)
    den = 2**period - 1
    orbit_period = 1 if p == MAIN else len(portrait_classes(int(p[0] * den), int(p[1] * den), den))
    if orbit_period == period:
        return frozenset({p})
    parent = min((r for r in root_pairs(orbit_period) if encloses(r, p)), key=lambda r: r[1] - r[0])
    return frozenset({p, parent})


def closures_containing(x: Representative) -> frozenset[Pair]:
    return {"root": components_at, "center": lambda p: frozenset({p}), "misiurewicz": lambda _: frozenset()}[x.kind](x.name)


def inside(r: Pair, x: Representative) -> bool | None:
    """Is x in the wake of r? None when x is on the separator."""
    if x.kind == "misiurewicz":
        return r[0] < x.name < r[1]
    if r == x.name:
        return None if x.kind == "root" else True
    return encloses(r, x.name)


def same_point(x: Representative, y: Representative) -> bool:
    return x == y or (x.kind == y.kind == "misiurewicz" and bool(co_landing(x.name, y.name)))


def separating_pair(x: Representative, y: Representative, bound: int) -> Pair | None:
    """The first periodic ray pair of period at most `bound`, avoiding both points, that separates them."""
    return next((r for n in range(1, bound + 1) for r in root_pairs(n)
                 if {inside(r, x), inside(r, y)} == {True, False}), None)


def separation(x: Representative, y: Representative, bound: int) -> tuple[str, Pair | None]:
    """UNRESOLVED reports the bound, never a fiber relation."""
    if same_point(x, y):
        return "SAME_POINT", None
    if closures_containing(x) & closures_containing(y):
        return "COMMON_CLOSURE", None
    witness = separating_pair(x, y, bound)
    return ("SEPARATED" if witness else "UNRESOLVED"), witness


def representatives(max_period: int, max_den: int) -> list[Representative]:
    components = [Representative(kind, p) for n in range(1, max_period + 1) for p in root_pairs(n)
                  for kind in ("root", "center")]
    return components + [Representative("misiurewicz", Fraction(p, q)) for q in range(2, max_den + 1, 2)
                         for p in range(1, q) if gcd(p, q) == 1]


def table(listed: list[Representative], bound: int) -> list[tuple[Representative, Representative, str, Pair | None]]:
    return [(x, y, *separation(x, y, bound)) for x, y in combinations(listed, 2)]


def kneading(x: Fraction, length: int) -> str:
    """Kneading sequence of a strictly preperiodic ray; no entry falls on the partition."""
    return "".join("1" if x < 2 * (x * 2**i % 1) < x + 1 else "0" for i in range(length))


def main() -> int:
    verdicts = Counter(row[2] for row in table(representatives(3, 14), 8))
    assert not verdicts["UNRESOLVED"]
    print(f"OK: roots and centers of ray period at most three, Misiurewicz rays of denominator at most 14: "
          f"{dict(verdicts)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
