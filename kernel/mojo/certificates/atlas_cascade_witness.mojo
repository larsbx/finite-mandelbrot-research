# A finite certificate for the named Feigenbaum cascade prefix.
# The existing tuning kernel checks substitutions on rational addresses.
# The witness records the ordered pair and exact period of every level;
# it neither asserts convergence nor identifies an analytic limit parameter.

from dynamics.angle_tuning import angle_period, tunes_to
from entrypoints.json_text import arr, field, flag, obj, pair, quoted


def cascade_witness_valid(
    lows: List[Int64], highs: List[Int64], dens: List[Int64]
) -> Bool:
    # Four declared levels (periods 2,4,8,16); bounded input, no extrapolation.
    if len(lows) != 4 or len(highs) != 4 or len(dens) != 4:
        return False
    if lows[0] != 1 or highs[0] != 2 or dens[0] != 3:
        return False
    var period = 2
    for i in range(4):
        if dens[i] <= 0 or lows[i] <= 0 or lows[i] >= highs[i] or highs[i] >= dens[i]:
            return False
        if angle_period(lows[i], dens[i]) != period or angle_period(highs[i], dens[i]) != period:
            return False
        if i > 0:
            if not tunes_to(1, 3, 2, 3, lows[i-1], dens[i-1], lows[i], dens[i]):
                return False
            if not tunes_to(1, 3, 2, 3, highs[i-1], dens[i-1], highs[i], dens[i]):
                return False
        period *= 2
    return True


def cascade_witnesses_section() raises -> String:
    var lows: List[Int64] = [1, 2, 7, 106]
    var highs: List[Int64] = [2, 3, 10, 151]
    var dens: List[Int64] = [3, 5, 17, 257]
    if not cascade_witness_valid(lows, highs, dens):
        raise Error("invalid named cascade witness")
    var levels = List[String]()
    for i in range(4):
        var level = List[String]()
        level.append(field("lo", pair(Int(lows[i]), Int(dens[i]))))
        level.append(field("hi", pair(Int(highs[i]), Int(dens[i]))))
        level.append(field("period", String(angle_period(lows[i], dens[i]))))
        levels.append(obj(level))
    var row = List[String]()
    row.append(field("id", quoted("feigenbaum-cascade")))
    row.append(field("generator", quoted("bulb-1/2")))
    row.append(field("levels", arr(levels)))
    row.append(field("finite_prefix_valid", flag(True)))
    row.append(field("limit_parameter_certified", flag(False)))
    row.append(field("landing_association_certified", flag(False)))
    return arr([obj(row)])


def cascade_witnesses_smoke() -> Bool:
    var lows: List[Int64] = [1, 2, 7, 106]
    var highs: List[Int64] = [2, 3, 10, 151]
    var dens: List[Int64] = [3, 5, 17, 257]
    if not cascade_witness_valid(lows, highs, dens):
        return False
    var forged = lows.copy()
    # This is still a period-16 address; period alone is insufficient.
    forged[3] = 107
    if cascade_witness_valid(forged, highs, dens):
        return False
    var missing: List[Int64] = [3, 5, 17]
    if cascade_witness_valid(lows, highs, missing):
        return False
    var swapped = highs.copy()
    swapped[2] = 7
    return not cascade_witness_valid(lows, swapped, dens)
