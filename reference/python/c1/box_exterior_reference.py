#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/expanding_records.mojo
and its adapter kernel/mojo/c1/bridge/box_exterior_adapter.mojo.

Certificates that a whole square of parameters misses closed hyperbolic
components. Statement and proof: docs/C1_box_boundary_squares.md.
Usage: box_exterior_reference.py
"""

from __future__ import annotations

import cmath
import sys
from itertools import combinations
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3]))

from reference.python.c1.box_component_reference import square_step  # noqa: E402
from reference.python.c1.box_side_reference import (  # noqa: E402
    MAX_RAY_PERIOD, UNIT, Bound, apart, box_side, ceil_sqrt, covering, pull_back, refines,
)
from reference.python.c1.representative_separation_reference import (  # noqa: E402
    Representative, inside, ray_period, root_pairs,
)
from reference.python.c1.two_ray_catalogue_reference import Pair  # noqa: E402

EXPANSION_RADII = tuple(UNIT >> e for e in range(18, 1, -1))


def expanding_record(hint: Bound, c: Bound, period: int) -> Bound | None:
    """A record around the hint that returns refined after `period` square roots along the orbit of the hint."""
    orbit = [hint._replace(r=0)]
    for _ in range(period - 1):
        orbit.append(square_step(orbit[-1], c)._replace(r=0))
        if max(abs(orbit[-1].x), abs(orbit[-1].y)) > 3 * UNIT:
            return None
    for radius in EXPANSION_RADII:
        first = d = hint._replace(r=radius)
        for near in reversed(orbit):
            d = d and pull_back(d, c, near)
        if d and refines(d, first):
            return first
    return None


def all_expand(hints: list[Bound], c: Bound, period: int) -> bool:
    """2^period records, pairwise apart, that all return refined."""
    if not 1 <= period <= MAX_RAY_PERIOD or len(hints) != 2**period or ceil_sqrt(c.x**2 + c.y**2) + c.r > 9 * UNIT // 4:
        return False
    if any(max(abs(h.x), abs(h.y)) > 3 * UNIT for h in hints):
        return False
    found = [expanding_record(h, c, period) for h in hints]
    return all(found) and all(apart(d, e) for d, e in combinations(found, 2))


def hints(c: Bound, period: int) -> list[Bound]:
    """Untrusted producer: approximate solutions of f^period(z) = z at the center of c. all_expand checks them."""
    q, n = complex(c.x, c.y) / UNIT, 2**period

    def newton(z: complex) -> complex:
        w, d = z, 1 + 0j
        for _ in range(period):
            w, d = w * w + q, 2 * w * d
        return (w - z) / (d - 1) if d != 1 else 1e-3

    w = [1.9 * cmath.exp(2j * cmath.pi * (k + 0.3) / n) for k in range(n)]
    for _ in range(60 + n):
        for i in range(n):
            a = newton(w[i])
            w[i] -= a / (1 - a * sum(1 / (w[i] - v or 1e-9) for j, v in enumerate(w) if j != i) or 1e-9)
    return [Bound(round(z.real * UNIT), round(z.imag * UNIT), 0) for z in w]


def excluding_pair(c: Bound, p: Pair, bound: int) -> Pair | None:
    """The first pair of ray period 2 to `bound` with c certified on the side opposite to the component of p."""
    for n in range(2, bound + 1):
        for r in root_pairs(n):
            found = box_side(int(r[0] * (2**n - 1)), int(r[1] * (2**n - 1)), n, c)[0]
            if found != "UNRESOLVED" and (found == "INSIDE") != inside(r, Representative("center", p)):
                return r
    return None


def main() -> int:
    near = covering(-3 * UNIT // 4, UNIT // 8, UNIT >> 16)
    assert all(all_expand(hints(near, p), near, p) for p in (1, 2, 3))
    assert not all_expand(hints(covering(0, 0, UNIT >> 16), 1), covering(0, 0, UNIT >> 16), 1)
    print("OK: a square 1/8 above -3/4 misses every closed component of period one to three; one around 0 does not")
    return 0


if __name__ == "__main__":
    sys.exit(main())
