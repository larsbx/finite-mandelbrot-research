#!/usr/bin/env python3
"""Python reference for kernel/mojo/c1/separator/box_side.mojo.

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
CIRCLE_SLACK = 32  # radius, in units, of the discs around roots of unity
MAX_LEVELS = 80
MAX_RAY_PERIOD = 7
CYCLE_RADII = tuple(UNIT >> e for e in range(2, 16))


class Disc(NamedTuple):
    x: int
    y: int
    r: int


ORIGIN = Disc(0, 0, 0)
Ray = list[list[Disc]]  # for each angle of the cycle, the discs covering one level, outermost last


def ceil_sqrt(n: int) -> int:
    return isqrt(n - 1) + 1 if n > 0 else 0


def neg(d: Disc) -> Disc:
    return Disc(-d.x, -d.y, d.r)


def disjoint(d: Disc, e: Disc) -> bool:
    return (d.x - e.x) ** 2 + (d.y - e.y) ** 2 > (d.r + e.r) ** 2


def inside(d: Disc, e: Disc) -> bool:
    """d lies in the interior of e."""
    return e.r > d.r and (d.x - e.x) ** 2 + (d.y - e.y) ** 2 < (e.r - d.r) ** 2


def covering(x: int, y: int, half: int) -> Disc:
    """A disc containing the square of half-width `half` around (x, y)."""
    return Disc(x, y, (3 * half + 1) // 2)


def root_disc(d: Disc, c: Disc) -> Disc | None:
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
    return Disc(x, y, low - isqrt(rest)) if rest > 0 else None


def pull_back(d: Disc, c: Disc, near: Disc) -> Disc | None:
    """The branch of the square root that can meet `near`; None unless the other one cannot."""
    s = root_disc(d, c)
    return s and next((t for t in (s, neg(s)) if disjoint(neg(t), near)), None)


def roots_of_unity(num: int, period: int) -> list[Disc] | None:
    """Discs around exp(2 pi i 2^k num / (2^period - 1)), identified by squaring and by half-planes."""
    upper = [not num >> (period - 1 - k) & 1 for k in range(period)]
    out = [ORIGIN] * period
    z = Disc(0, UNIT, 0)
    for k in reversed(range(40 * period)):
        s = root_disc(z, ORIGIN)
        if s is None:
            return None
        z = Disc(*(s if (s.y >= 0) == upper[k % period] else neg(s))[:2], 0)
        out[k % period] = Disc(z.x, z.y, CIRCLE_SLACK)
    for k, d in enumerate(out):
        s = root_disc(out[(k + 1) % period], ORIGIN)
        if s is None or not (inside(s, d) or inside(neg(s), d)):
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
    return zetas and [[Disc((lo + hi) // 2 * z.x // UNIT, (lo + hi) // 2 * z.y // UNIT,
                            (hi - lo) // 2 + hi // 40 + hi * CIRCLE_SLACK // UNIT + 4)
                       for lo, hi in pairwise(level_radii())] for z in zetas]


def next_level(ray: Ray, c: Disc) -> Ray | None:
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


def trap(ray: Ray, c: Disc, radius: int) -> list[Disc] | None:
    """Discs around the angles' landing points, each pulled back into the one before, that hold the level."""
    first = Disc(ray[0][0].x, ray[0][0].y, radius)
    out, d = [first] * len(ray), first
    for k in reversed(range(len(ray))):
        d = pull_back(d, c, ray[k][0])
        if d is None:
            return None
        if k:
            out[k] = d
    return out if inside(d, first) and disjoint(neg(d), first) and holds(out, ray) else None


def holds(discs: list[Disc], ray: Ray) -> bool:
    return all(inside(e, d) for d, level in zip(discs, ray) for e in level)


def traps(ray: Ray, c: Disc) -> list[list[Disc]]:
    return [t for radius in CYCLE_RADII if (t := trap(ray, c, radius))]


def box_side(lo: int, hi: int, period: int, c: Disc) -> tuple[str, int]:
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
        if at_a and any(disjoint(s[0], t[0]) for t in traps(b, c) for s in at_a):
            return "OUTSIDE", level
    return "UNRESOLVED", MAX_LEVELS


def main() -> int:
    tip = covering(-2 * UNIT, 0, UNIT >> 12)
    assert box_side(1, 2, 2, tip)[0] == "INSIDE" and box_side(1, 2, 3, tip)[0] == "OUTSIDE"
    print("OK: a square around -2 is inside the wake of (1/3, 2/3) and outside that of (1/7, 2/7)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
