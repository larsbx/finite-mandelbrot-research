#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/ray_traps.mojo
and its adapter kernel/mojo/c1/bridge/box_side_adapter.mojo.

The side of a periodic parameter ray pair on which a whole disc of parameters
lies, decided by enclosing both dynamic rays until they are caught by repelling
cycles. Statement and proof: docs/C1_box_side_certificates.md.
Usage: box_side_reference.py
"""

from __future__ import annotations

import sys
from itertools import pairwise
from math import isqrt
from typing import NamedTuple

UNIT = 2**22  # every coordinate and radius is an integer multiple of 1/UNIT
UNIT_SLACK = 32  # radius, in units, of the bounds around roots of unity
MAX_LEVELS = 240
MAX_RAY_PERIOD = 7
CYCLE_RADII = tuple(UNIT >> e for e in range(2, 16))


class Bound(NamedTuple):
    """Integer center and bound; read as a closed disc only through the adapter."""

    x: int
    y: int
    r: int


ORIGIN = Bound(0, 0, 0)
Ray = list[list[Bound]]  # for each angle of the cycle, the bounds covering one level, outermost last


def ceil_sqrt(n: int) -> int:
    return isqrt(n - 1) + 1 if n > 0 else 0


def neg(d: Bound) -> Bound:
    return Bound(-d.x, -d.y, d.r)


def apart(d: Bound, e: Bound) -> bool:
    return (d.x - e.x) ** 2 + (d.y - e.y) ** 2 > (d.r + e.r) ** 2


def refines(d: Bound, e: Bound) -> bool:
    """d lies in the interior of e."""
    return e.r > d.r and (d.x - e.x) ** 2 + (d.y - e.y) ** 2 < (e.r - d.r) ** 2


def covering(x: int, y: int, half: int) -> Bound:
    """A disc containing the square of half-width `half` around (x, y)."""
    return Bound(x, y, (3 * half + 1) // 2)


def root_bound(d: Bound, c: Bound) -> Bound | None:
    """A disc s without 0 such that, for z in d and q in c, z - q has one square root in s and one in -s."""
    mx, my = d.x - c.x, d.y - c.y
    h = isqrt(mx * mx + my * my)
    large = isqrt((h + abs(mx)) * UNIT // 2)
    if large == 0:
        return None
    small = my * UNIT // (2 * large)
    x, y = (large, small) if mx >= 0 else (small, large)
    residual = ceil_sqrt((x * x - y * y - mx * UNIT) ** 2 + (2 * x * y - my * UNIT) ** 2)
    low = isqrt(x * x + y * y)
    rest = low * low - (d.r + c.r) * UNIT - residual
    return Bound(x, y, low - isqrt(rest)) if rest > 0 else None


def pull_back(d: Bound, c: Bound, near: Bound) -> Bound | None:
    """The branch of the square root that can meet `near`; None unless the other one cannot."""
    s = root_bound(d, c)
    return s and next((t for t in (s, neg(s)) if apart(neg(t), near)), None)


def roots_of_unity(num: int, period: int) -> list[Bound] | None:
    """Discs around exp(2 pi i 2^k num / (2^period - 1)), identified by squaring and by half-planes."""
    upper = [not num >> (period - 1 - k) & 1 for k in range(period)]
    out = [ORIGIN] * period
    z = Bound(0, UNIT, 0)
    for k in reversed(range(40 * period)):
        s = root_bound(z, ORIGIN)
        if s is None:
            return None
        z = Bound(*(s if (s.y >= 0) == upper[k % period] else neg(s))[:2], 0)
        out[k % period] = Bound(z.x, z.y, UNIT_SLACK)
    for k, d in enumerate(out):
        s = root_bound(out[(k + 1) % period], ORIGIN)
        if s is None or not (refines(s, d) or refines(neg(s), d)):
            return None
        if abs(d.y) <= d.r or (d.y > 0) != upper[k]:
            return None
    return out


def level_radii() -> list[int]:
    """Increasing from 16 to 256 = 16^2."""
    steps = [UNIT]
    root = 2 * UNIT
    for _ in range(3):
        root = isqrt(root * UNIT)
        steps = [v for w in steps for v in (w, w * root // UNIT)]
    return [16 * w << k for k in range(4) for w in steps] + [256 * UNIT]


def outer_level(num: int, period: int) -> Ray | None:
    zetas = roots_of_unity(num, period)
    return zetas and [[Bound((lo + hi) // 2 * z.x // UNIT, (lo + hi) // 2 * z.y // UNIT,
                            (hi - lo) // 2 + hi // 40 + hi * UNIT_SLACK // UNIT + 4)
                       for lo, hi in pairwise(level_radii())] for z in zetas]


def next_level(ray: Ray, c: Bound) -> Ray | None:
    out = []
    for k, level in enumerate(ray):
        near, row = level[0], []
        for d in reversed(ray[(k + 1) % len(ray)]):
            near = pull_back(d, c, near)
            if near is None:
                return None
            row.append(near)
        out.append(row[::-1])
    return out


def trap(ray: Ray, c: Bound, radius: int) -> list[Bound] | None:
    """Discs around the angles' landing points, each pulled back into the one before, that hold the level."""
    first = Bound(ray[0][0].x, ray[0][0].y, radius)
    out, d = [first] * len(ray), first
    for k in reversed(range(len(ray))):
        d = pull_back(d, c, ray[k][0])
        if d is None:
            return None
        if k:
            out[k] = d
    return out if refines(d, first) and apart(neg(d), first) and holds(out, ray) else None


def holds(bounds: list[Bound], ray: Ray) -> bool:
    return all(refines(e, d) for d, level in zip(bounds, ray) for e in level)


def traps(ray: Ray, c: Bound) -> list[list[Bound]]:
    return [t for radius in CYCLE_RADII if (t := trap(ray, c, radius))]


def box_side(lo: int, hi: int, period: int, c: Bound) -> tuple[str, int]:
    """INSIDE or OUTSIDE the wake of (lo, hi)/(2^period - 1) for every parameter in c, with the level reached."""
    if ceil_sqrt(c.x**2 + c.y**2) + c.r > 9 * UNIT // 4 or not 2 <= period <= MAX_RAY_PERIOD:
        return "UNRESOLVED", 0
    a, b = outer_level(lo, period), outer_level(hi, period)
    for level in range(1, MAX_LEVELS + 1):
        a, b = a and next_level(a, c), b and next_level(b, c)
        if not (a and b):
            return "UNRESOLVED", level
        at_a = traps(a, c)
        if any(holds(t, b) for t in at_a):
            return "INSIDE", level
        if at_a and any(apart(s[0], t[0]) for t in traps(b, c) for s in at_a):
            return "OUTSIDE", level
    return "UNRESOLVED", MAX_LEVELS


def main() -> int:
    tip = covering(-2 * UNIT, 0, UNIT >> 12)
    assert box_side(1, 2, 2, tip)[0] == "INSIDE" and box_side(1, 2, 3, tip)[0] == "OUTSIDE"
    print("OK: a square around -2 is inside the wake of (1/3, 2/3) and outside that of (1/7, 2/7)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
