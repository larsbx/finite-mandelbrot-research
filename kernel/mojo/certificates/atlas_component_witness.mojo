# Finite witnesses for the eight named component entries in
# schemas/structure_names.toml. See docs/rational-interval-arithmetic-spec.md.
#
# Every integer operation below is bounded: n <= 4, denominator <= 15,
# and the only admitted center polynomials have degree <= 6 and
# coefficients of absolute value <= 3. Q_n has degree <= 8, coefficients
# at most 6, so integer division and the modulo-2 checks cannot overflow.
# These are computations about symbolic addresses and algebraic factors.
# Neither selects a root embedding, asserts landing, nor binds the two.
from c1.residual.residual_directive_carrier import checked_kneading_prefix, continuation_last_letter
from dynamics.angle_tuning import address, tuned_angle
from dynamics.r41_algebraic_root_certificate import (
    remainder_monic_over_integers,
    factor_is_squarefree_mod_prime,
    factor_excludes_all_unintended_collisions,
)
from entrypoints.json_text import arr, field, flag, ints, obj, pair, quoted
from polynomial.poly_z import PolyZ, critical_orbit_poly
from rational_dynamics.rational import fraction_equal
from substitution_dynamics.internal_address import internal_address


def same_ints(a: List[Int], b: List[Int]) -> Bool:
    if len(a) != len(b):
        return False
    for i in range(len(a)):
        if a[i] != b[i]:
            return False
    return True


def contains_residue(xs: List[Int], n: Int) -> Bool:
    for i in range(len(xs)):
        if xs[i] == n:
            return True
    return False


def residue_orbit(num: Int, den: Int, period: Int) -> List[Int]:
    # Return the complete minimal orbit, or an empty list on a malformed type
    # or an earlier/non-return. A fixed zero has its own period-one witness.
    var empty = List[Int]()
    if period < 1 or period > 4:
        return empty^
    if den != (1 << period) - 1 or num < 0 or num >= den:
        return empty^
    var orbit = List[Int]()
    var current = num
    for _ in range(period):
        if contains_residue(orbit, current):
            return empty^
        orbit.append(current)
        current = (2 * current) % den
    if current != num:
        return empty^
    return orbit^


def verify_residue_orbit(num: Int, den: Int, period: Int, claimed: List[Int]) -> Bool:
    var actual = residue_orbit(num, den, period)
    return len(actual) > 0 and same_ints(actual, claimed)


def sorted_residues(orbit: List[Int], den: Int) -> List[Int]:
    var ordered = List[Int]()
    for j in range(den):
        if contains_residue(orbit, j):
            ordered.append(j)
    return ordered^


def rotation_matches(cycle: List[Int], den: Int, p: Int, q: Int) -> Bool:
    if len(cycle) != q:
        return False
    for i in range(q):
        if (2 * cycle[i]) % den != cycle[(i + p) % q]:
            return False
    return True


def verify_rotation(lo: Int, hi: Int, den: Int, p: Int, q: Int, cycle: List[Int]) -> Bool:
    # A main-cardioid satellite address pair is the unique shortest cyclic
    # gap in one period-q orbit, whose sorted cyclic order advances by p.
    if q < 2 or q > 4 or p < 1 or p >= q or den != (1 << q) - 1:
        return False
    var orbit = residue_orbit(lo, den, q)
    if len(orbit) != q or not same_ints(sorted_residues(orbit, den), cycle):
        return False
    if lo >= hi or not contains_residue(cycle, hi) or not rotation_matches(cycle, den, p, q):
        return False
    # Exhaust the bounded residue domain: no second period-q sorted orbit
    # realizes the same rotation. This checks uniqueness of the orbit, not
    # only uniqueness of the gap inside the supplied orbit.
    for start in range(den):
        var other = residue_orbit(start, den, q)
        if len(other) != q:
            continue
        var ordered = sorted_residues(other, den)
        if rotation_matches(ordered, den, p, q) and not same_ints(ordered, cycle):
            return False
    var min_gap = den
    var gap_count = 0
    var pair_gap = False
    for i in range(q):
        var next = cycle[(i + 1) % q]
        var gap = (next + den - cycle[i]) % den
        if gap < min_gap:
            min_gap = gap
            gap_count = 1
        elif gap == min_gap:
            gap_count += 1
        if cycle[i] == lo and next == hi:
            pair_gap = True
    return pair_gap and gap_count == 1 and hi - lo == min_gap


def expected_factor(n: Int) -> List[Int]:
    # Coefficients in increasing degree order, as in the names atlas.
    if n == 1:
        return [0, 1]
    if n == 2:
        return [1, 1]
    if n == 3:
        return [1, 1, 2, 1]
    if n == 4:
        return [1, 0, 2, 3, 3, 3, 1]
    return List[Int]()


def center_factor(coefficients: List[Int]) -> PolyZ:
    var factor = PolyZ()
    if len(coefficients) == 0 or len(coefficients) > 7:
        return factor^
    for i in range(len(coefficients)):
        if coefficients[i] < -3 or coefficients[i] > 3:
            return PolyZ()
        factor.coeffs[i] = coefficients[i]
    factor.normalize()
    return factor^


def verify_center_factor(n: Int, coefficients: List[Int], prime: Int) -> Bool:
    if n < 1 or n > 4 or prime != 2 or not same_ints(coefficients, expected_factor(n)):
        return False
    var factor = center_factor(coefficients)
    return remainder_monic_over_integers(critical_orbit_poly(n), factor).is_zero() and factor_is_squarefree_mod_prime(factor, prime) and factor_excludes_all_unintended_collisions(factor, 0, n, prime)


def _component_row(
    structure_id: String, n: Int, roots: List[Int], expected_internal: List[Int],
    p: Int, q: Int, tuned: Bool
) raises -> String:
    # Internal only: all call sites are the explicit, bounded registry below.
    # n is capped before any shift, polynomial computation or doubling.
    if n < 1 or n > 4:
        raise Error("component period outside bounded witness scope")
    var den = (1 << n) - 1
    var prefix = List[Int]()
    var ia = List[Int]()
    var orbits = List[String]()
    var addresses_verified = False
    var order_valid = len(roots) == 2 and n > 1
    if order_valid:
        order_valid = roots[0] >= 0 and roots[0] < roots[1] and roots[1] < den
    if n == 1 and len(roots) == 1 and roots[0] == 0:
        orbits.append(ints(residue_orbit(0, 1, 1)))
        ia.append(1)
        addresses_verified = same_ints(ia, expected_internal)
    elif order_valid:
        var first = residue_orbit(roots[0], den, n)
        var second = residue_orbit(roots[1], den, n)
        orbits.append(ints(first))
        orbits.append(ints(second))
        var left = checked_kneading_prefix(Int64(roots[0]), Int64(den))
        var right = checked_kneading_prefix(Int64(roots[1]), Int64(den))
        if len(first) == n and len(second) == n and left.accepted() and right.accepted() and left.period == n and right.period == n and same_ints(left.prefix, right.prefix):
            prefix = left.prefix.copy()
            var continuation = continuation_last_letter(prefix)
            if not continuation.rejected:
                var continued = prefix.copy()
                continued.append(continuation.last_letter)
                try:
                    ia = internal_address(continued)
                    addresses_verified = same_ints(ia, expected_internal)
                except:
                    pass
    var rotation_value = String("null")
    var rotation_verdict = String("null")
    var shortest_gap = String("null")
    var cycle = List[Int]()
    var rotation_ok = q == 0
    if q > 0 and order_valid:
        cycle = sorted_residues(residue_orbit(roots[0], den, n), den)
        rotation_ok = q == n and verify_rotation(roots[0], roots[1], den, p, q, cycle)
        rotation_value = pair(p, q)
        rotation_verdict = flag(rotation_ok)
        shortest_gap = String(roots[1] - roots[0])
    var tuning_ok = not tuned
    var tuned_parent = String("null")
    var tuning_verdict = String("null")
    if tuned and order_valid:
        tuned_parent = quoted("bulb-1/2")
        tuning_ok = n == 4 and fraction_equal(tuned_angle(1, 3, 2, 3, 1, 3), address(Int64(roots[0]), Int64(den))) and fraction_equal(tuned_angle(1, 3, 2, 3, 2, 3), address(Int64(roots[1]), Int64(den)))
        tuning_verdict = flag(tuning_ok)
    var coefficients = expected_factor(n)
    var factor = center_factor(coefficients)
    var divides = remainder_monic_over_integers(critical_orbit_poly(n), factor).is_zero()
    var squarefree = factor_is_squarefree_mod_prime(factor, 2)
    var exact_period = divides and factor_excludes_all_unintended_collisions(factor, 0, n, 2)
    var finite = addresses_verified and rotation_ok and tuning_ok and divides and squarefree and exact_period
    if not finite:
        raise Error("finite component witness rejected: " + structure_id)
    var row = List[String]()
    row.append(field("structure_id", quoted(structure_id)))
    row.append(field("period", String(n)))
    row.append(field("denominator", String(den)))
    row.append(field("root_numerators", ints(roots)))
    row.append(field("doubling_orbits", arr(orbits)))
    row.append(field("kneading_prefix", ints(prefix)))
    row.append(field("internal_address", ints(ia)))
    row.append(field("rotation", rotation_value))
    row.append(field("sorted_rotation_cycle", ints(cycle)))
    row.append(field("shortest_gap", shortest_gap))
    row.append(field("tuned_parent", tuned_parent))
    row.append(field("center_polynomial", ints(coefficients)))
    row.append(field("witness_prime", "2"))
    row.append(field("center_factor_divides", flag(divides)))
    row.append(field("center_squarefree", flag(squarefree)))
    row.append(field("center_exact_period", flag(exact_period)))
    row.append(field("addresses_verified", flag(addresses_verified)))
    row.append(field("rotation_verified", rotation_verdict))
    row.append(field("tuning_verified", tuning_verdict))
    row.append(field("finite_verified", flag(finite)))
    row.append(field("localization_supplied", "false"))
    row.append(field("landing_association_accepted", "false"))
    row.append(field("proves_c1", "false"))
    return obj(row)


def component_witnesses_section() raises -> String:
    var rows = List[String]()
    rows.append(_component_row("main-cardioid", 1, [0], [1], 0, 0, False))
    rows.append(_component_row("bulb-1/2", 2, [1, 2], [1, 2], 1, 2, False))
    rows.append(_component_row("bulb-1/3", 3, [1, 2], [1, 3], 1, 3, False))
    rows.append(_component_row("bulb-2/3", 3, [5, 6], [1, 3], 2, 3, False))
    rows.append(_component_row("bulb-1/4", 4, [1, 2], [1, 4], 1, 4, False))
    rows.append(_component_row("bulb-1/2.1/2", 4, [6, 9], [1, 2, 4], 0, 0, True))
    rows.append(_component_row("airplane-component", 3, [3, 4], [1, 2, 3], 0, 0, False))
    rows.append(_component_row("kokopelli-component", 4, [3, 4], [1, 3, 4], 0, 0, False))
    return arr(rows)


def component_witnesses_smoke() -> Bool:
    # Earlier return, missing/duplicated/transposed residues and a false
    # same-period pair/rotation must not pass the corresponding predicate.
    if not verify_residue_orbit(1, 7, 3, [1, 2, 4]) or not verify_residue_orbit(0, 1, 1, [0]):
        return False
    if verify_residue_orbit(1, 7, 3, [1, 2]) or verify_residue_orbit(1, 7, 3, [1, 2, 2]) or verify_residue_orbit(1, 7, 3, [1, 4, 2]):
        return False
    if len(residue_orbit(5, 15, 4)) != 0 or len(residue_orbit(1, 0, 3)) != 0 or len(residue_orbit(1, 7, 100)) != 0:
        return False
    if not verify_rotation(1, 2, 7, 1, 3, [1, 2, 4]) or not verify_rotation(5, 6, 7, 2, 3, [3, 5, 6]):
        return False
    if verify_rotation(1, 4, 7, 1, 3, [1, 2, 4]) or verify_rotation(1, 2, 7, 2, 3, [1, 2, 4]) or verify_rotation(1, 2, 7, 1, 3, [1, 4, 2]):
        return False
    for n in range(1, 5):
        if not verify_center_factor(n, expected_factor(n), 2):
            return False
    if verify_center_factor(3, [1, 1, 1, 1], 2) or verify_center_factor(3, expected_factor(3), 4) or verify_center_factor(3, expected_factor(2), 2):
        return False
    return True
