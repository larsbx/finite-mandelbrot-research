# Finite first-repeat records for three named atlas parameters.
#
# These are Gaussian-integer coordinate records and rational residues, not an
# association of a geometric ray with its landing parameter. Verify each
# recurrence, first-repeat minimality, and the declared periodic residue set.
# The ray/type compatibility check is a necessary condition only (it cannot
# distinguish different parameters of the same type).
#
# The critical VALUE is the initial dynamical state c = Q_1(c); the schema's
# preperiod counts from this state, not from Q_0(c) = 0.
#
# Bounds are deliberately small: all signed products, sums and index
# arithmetic below fit machine Int, even for malformed witness input. A
# larger valid witness must go through another checker rather than wrap.

from entrypoints.json_text import arr, field, flag, ints, obj, pair, quoted

comptime COORD_BOUND = 64
comptime DEN_BOUND = 1024
comptime TRACE_BOUND = 32


def bounded_coord(x: Int) -> Bool:
    return -COORD_BOUND <= x and x <= COORD_BOUND


def admissible_type(preperiod: Int, period: Int) -> Bool:
    # Check the individual operands before ever adding them.
    return (1 <= preperiod and preperiod < TRACE_BOUND and
            1 <= period and period < TRACE_BOUND and
            preperiod + period < TRACE_BOUND)


def critical_value_trace_valid(cx: Int, cy: Int,
                               re: List[Int], im: List[Int],
                               preperiod: Int, period: Int) -> Bool:
    if not bounded_coord(cx) or not bounded_coord(cy):
        return False
    if not admissible_type(preperiod, period):
        return False
    var end = preperiod + period
    if len(re) != end + 1 or len(im) != end + 1:
        return False
    if re[0] != cx or im[0] != cy:
        return False
    for i in range(end + 1):
        if not bounded_coord(re[i]) or not bounded_coord(im[i]):
            return False
    if re[end] != re[preperiod] or im[end] != im[preperiod]:
        return False
    # All preceding states are distinct; thus the final return is the first.
    for i in range(end):
        for j in range(i):
            if re[i] == re[j] and im[i] == im[j]:
                return False
        var x = re[i]
        var y = im[i]
        if re[i + 1] != x * x - y * y + cx or im[i + 1] != 2 * x * y + cy:
            return False
    return True


def reduced_address(num: Int, den: Int) -> Bool:
    if den <= 0 or den > DEN_BOUND or num < 0 or num >= den:
        return False
    var a = num
    var b = den
    while b != 0:
        var r = a % b
        a = b
        b = r
    return a == 1


def ray_trace_valid(num: Int, den: Int, trace: List[Int],
                    preperiod: Int, period: Int, cycle: List[Int]) -> Bool:
    if not reduced_address(num, den) or not admissible_type(preperiod, period):
        return False
    var end = preperiod + period
    if len(trace) != end + 1 or len(cycle) != period:
        return False
    if trace[0] != num or trace[end] != trace[preperiod]:
        return False
    for i in range(end + 1):
        if trace[i] < 0 or trace[i] >= den:
            return False
    for i in range(end):
        for j in range(i):
            if trace[i] == trace[j]:
                return False
        if trace[i + 1] != (2 * trace[i]) % den:
            return False
    # The declared cycle is a sorted set using this common denominator.
    # Require an exact match to the first-repeat cycle, with no duplicates,
    # missing residues, or extraneous residues.
    for i in range(period):
        if i > 0:
            if cycle[i - 1] >= cycle[i]:
                return False
        var found = False
        for j in range(preperiod, end):
            if cycle[i] == trace[j]:
                found = True
        if not found:
            return False
    return True


def finite_witness_valid(cx: Int, cy: Int, re: List[Int], im: List[Int],
                         value_preperiod: Int, value_period: Int,
                         num: Int, den: Int, trace: List[Int],
                         ray_preperiod: Int, ray_period: Int,
                         cycle: List[Int]) -> Bool:
    if not critical_value_trace_valid(cx, cy, re, im, value_preperiod, value_period):
        return False
    if not ray_trace_valid(num, den, trace, ray_preperiod, ray_period, cycle):
        return False
    return ray_preperiod == value_preperiod and ray_period % value_period == 0


def witness_row(id: String, cx: Int, cy: Int, re: List[Int], im: List[Int],
                value_preperiod: Int, value_period: Int, num: Int, den: Int,
                trace: List[Int], ray_preperiod: Int, ray_period: Int,
                cycle: List[Int]) raises -> String:
    # The emitter fails closed if a named record does not replay.
    if not finite_witness_valid(cx, cy, re, im, value_preperiod, value_period,
                                num, den, trace, ray_preperiod, ray_period, cycle):
        raise Error("invalid named rational Misiurewicz witness: " + id)
    var orbit = List[String]()
    for i in range(len(re)):
        orbit.append(pair(re[i], im[i]))
    var row = List[String]()
    row.append(field("id", quoted(id)))
    row.append(field("parameter_re_im", pair(cx, cy)))
    row.append(field("critical_value_type", pair(value_preperiod, value_period)))
    row.append(field("critical_value_trace", arr(orbit)))
    row.append(field("ray_angle", pair(num, den)))
    row.append(field("ray_type", pair(ray_preperiod, ray_period)))
    row.append(field("doubling_denominator", String(den)))
    row.append(field("doubling_trace_numerators", ints(trace)))
    row.append(field("declared_landing_cycle_numerators", ints(cycle)))
    row.append(field("finite_replay_accepted", flag(True)))
    row.append(field("ray_landing_association_accepted", flag(False)))
    row.append(field("theorem_import_accepted", flag(False)))
    row.append(field("fiber_triviality_accepted", flag(False)))
    return obj(row)


def rational_misiurewicz_witnesses_section() raises -> String:
    var rows = List[String]()
    rows.append(witness_row("tip", -2, 0, [-2, 2, 2], [0, 0, 0],
                            1, 1, 1, 2, [1, 0, 0], 1, 1, [0]))
    rows.append(witness_row("c-i", 0, 1, [0, -1, 0, -1], [1, 1, -1, 1],
                            1, 2, 1, 6, [1, 2, 4, 2], 1, 2, [2, 4]))
    rows.append(witness_row("c-minus-i", 0, -1, [0, -1, 0, -1], [-1, -1, 1, -1],
                            1, 2, 5, 6, [5, 4, 2, 4], 1, 2, [2, 4]))
    return arr(rows)


def rational_misiurewicz_witnesses_smoke() -> Bool:
    var re: List[Int] = [0, -1, 0, -1]
    var im: List[Int] = [1, 1, -1, 1]
    var trace: List[Int] = [1, 2, 4, 2]
    var cycle: List[Int] = [2, 4]
    if not finite_witness_valid(0, 1, re, im, 1, 2, 1, 6, trace, 1, 2, cycle):
        return False
    if not finite_witness_valid(-2, 0, [-2, 2, 2], [0, 0, 0],
                                1, 1, 1, 2, [1, 0, 0], 1, 1, [0]):
        return False
    if not finite_witness_valid(0, -1, [0, -1, 0, -1], [-1, -1, 1, -1],
                                1, 2, 5, 6, [5, 4, 2, 4], 1, 2, cycle):
        return False
    # Refuse malformed examples even where a final equality remains true.
    if critical_value_trace_valid(0, 1, re, [1, -1, 1, -1], 1, 2):
        return False
    if critical_value_trace_valid(-2, 0, [-2, 2, 2, 2], [0, 0, 0, 0], 1, 2):
        return False
    if critical_value_trace_valid(0, 1, [0, 0, -1, 0, -1], [0, 1, 1, -1, 1], 2, 2):
        # This trace starts at zero, not the critical value.
        return False
    if critical_value_trace_valid(1000000, 0, [1000000, 2, 2], [0, 0, 0], 1, 1):
        return False
    if critical_value_trace_valid(0, 1, re, im, 1000000, 2):
        return False
    if ray_trace_valid(2, 12, [2, 4, 8, 4], 1, 2, [4, 8]):
        return False
    if ray_trace_valid(1, 0, trace, 1, 2, cycle):
        return False
    if ray_trace_valid(1, 6, [1, 2, 3, 2], 1, 2, [2, 3]):
        return False
    if ray_trace_valid(1, 6, trace, 1, 2, [2, 2]):
        return False
    if ray_trace_valid(1, 6, trace, 1, 2, [2]):
        return False
    if ray_trace_valid(1, 6, trace, 1, 2, [2, 3]):
        return False
    if ray_trace_valid(1, 2, [1, 0, 0, 0], 1, 2, [0, 1]):
        return False
    # Individually valid traces but incompatible period or preperiod.
    if finite_witness_valid(0, 1, re, im, 1, 2, 1, 2, [1, 0, 0], 1, 1, [0]):
        return False
    if finite_witness_valid(-2, 0, [-2, 2, 2], [0, 0, 0],
                            1, 1, 1, 4, [1, 2, 0, 0], 2, 1, [0]):
        return False
    # Conversely, even matching types do NOT establish landing identity.
    # Swapping the two conjugate rays still passes this necessary-condition
    # checker. The separate association flag must remain false.
    return finite_witness_valid(0, 1, re, im, 1, 2, 5, 6, [5, 4, 2, 4], 1, 2, cycle)
