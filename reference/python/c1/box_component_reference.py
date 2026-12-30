#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/return_records.mojo
and its adapter kernel/mojo/c1/bridge/box_component_adapter.mojo.

The hyperbolic component that contains a whole square of parameters, named by
the ray pair at its root. Statement and proof: docs/C1_box_component_certificates.md.
Usage: box_component_reference.py
"""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3]))

from reference.python.c1.box_side_reference import (  # noqa: E402
    CYCLE_RADII, MAX_RAY_PERIOD, UNIT, Bound, apart, box_side, ceil_sqrt, covering, refines,
)
from reference.python.c1.representative_separation_reference import MAIN, encloses, root_pairs  # noqa: E402
from reference.python.c1.two_ray_catalogue_reference import Pair  # noqa: E402

SETTLING_STEPS = 4096


def square_step(d: Bound, c: Bound) -> Bound:
    """A record holding z^2 + q for z in d and q in c."""
    length = ceil_sqrt(d.x * d.x + d.y * d.y)
    return Bound((d.x * d.x - d.y * d.y) // UNIT + c.x, 2 * d.x * d.y // UNIT + c.y,
                 (d.r * (2 * length + d.r) + UNIT - 1) // UNIT + c.r + 2)


def settled(c: Bound) -> Bound | None:
    """The rounded critical orbit of the center of c after SETTLING_STEPS steps; None if it leaves |x|, |y| <= 3."""
    z = Bound(0, 0, 0)
    for _ in range(SETTLING_STEPS):
        z = square_step(z, c)._replace(r=0)
        if max(abs(z.x), abs(z.y)) > 3 * UNIT:
            return None
    return z


def returns(first: Bound, c: Bound, period: int) -> bool:
    """`first` returns refined after `period` steps and is apart from every record in between."""
    d = first
    for k in range(1, period + 1):
        d = square_step(d, c)
        if d.r > UNIT or (k < period and not apart(d, first)):
            return False
    return refines(d, first)


def return_period(c: Bound) -> int:
    """The number of steps after which some record returns refined; 0 when none is found."""
    if ceil_sqrt(c.x**2 + c.y**2) + c.r > 9 * UNIT // 4:
        return 0
    z = settled(c)
    return next((p for p in range(1, MAX_RAY_PERIOD + 1) for r in CYCLE_RADII if returns(Bound(z.x, z.y, r), c, p)), 0) if z else 0


def box_component(c: Bound) -> Pair | None:
    """The root pair of the component containing every parameter in c; None is no verdict."""
    period = return_period(c)
    if period < 2:
        return MAIN if period else None
    den = 2**period - 1
    sides = {p: box_side(int(p[0] * den), int(p[1] * den), period, c)[0] for p in root_pairs(period)}
    around = [p for p, side in sides.items() if side == "INSIDE"]
    return min(around, key=lambda p: p[1] - p[0]) if around and "UNRESOLVED" not in sides.values() else None


def component_separator(p: Pair, q: Pair) -> Pair:
    """For two components, the pair at one of their roots that separates them."""
    return q if encloses(p, q) else p


def main() -> int:
    half = UNIT >> 12
    assert box_component(covering(0, 0, half)) == MAIN
    assert box_component(covering(-UNIT, 0, half)) == root_pairs(2)[0]
    assert box_component(covering(-2 * UNIT, 0, half)) is None
    print("OK: squares around 0 and -1 lie in the components of ray period one and two; one around -2 is undecided")
    return 0


if __name__ == "__main__":
    sys.exit(main())
