# C1 second sources for the sketched fiber lemmas

Status: second sources for three lemmas that [F] only sketches, with the steps needed to apply them. No theorem tag or proof status changes. C1 is not proved.

## Sources

[F] is D. Schleicher, *On Fibers and Local Connectivity of Mandelbrot and Multibrot Sets*, and [M] is J. Milnor, *Periodic orbits, external rays and the Mandelbrot set*, both as pinned in [C1 fiber separator family](C1_fiber_separator_family.md) and [C1 two-ray separator catalogue](C1_two_ray_catalogue.md). Everything here is for degree two.

| | Source | File read | SHA-256 |
| --- | --- | --- | --- |
| [T] | Tan Lei, *Voisinages connexes des points de Misiurewicz*, Ann. Inst. Fourier 42(4), 1992, 707-735 | `doi:10.5802/aif.1307`, Numdam scan | `62814c83a69566bfcc8cb2e59eeda149b5a4506cfe68af5855a6814717535ec2` |
| [P] | Tan Lei, *Local properties of the Mandelbrot set at parabolic points*, LMS Lecture Note Series 274, 2000, 133-160 | author's preprint `root.pdf`, 27 pages | `b784c8639d105d6b2384362461c29cef192f47b510ac795c9739b043e2974d39` |

Numbers for [P] are those of the preprint. They were not compared with the printed chapter.

Both papers import results they do not prove. [T] uses Douady-Hubbard, Lavaurs (its Lemma 2.11 and Thm. 2.13) and Wittner's thesis (in Lemma 2.3). [P] uses Douady-Hubbard and Shishikura (its Thm. 2.1). These imports are not checked here.

## What replaces what

| Lemma of [F] | Second source | Written here |
| --- | --- | --- |
| 5.1, rational pairs, as stated | [P] Lemmas 3.5 and 3.6 | nothing |
| 5.1 with periodic pairs | proof of [P] Lemma 3.5, [M] Thm. 1.2 | Step D |
| 6.1 | [T] Lemmas 2.2-2.6 | Step A |
| 6.2, preperiodic pairs | [T] Lemmas 2.8 and 2.15 | the rate below |
| 6.2 with periodic pairs, as stated | the same, with [T] Lemmas 2.3 and 2.11 | Steps B and C |
| Thm. 6.4 itself | [T] Thm. 2.18 | the remark below |

Steps A to D are arguments of this repository, not of the sources. See the [independent audit](C1_fiber_bridge_audit.md) for corrections, conditional Lean proofs, and an alternative to Step D. The classical hypotheses remain external.

## Lemma 5.1

[P] excludes `c0 = 1/4`. Nothing is lost: the wake of the period-one component misses no point of `M` other than `1/4`, so [F] Lemma 5.2 has no case there.

Let `c0` be a primitive root with angles `t- < t+`, landing at the parabolic point `z0` in its own dynamic plane. [P] Lemma 3.5 gives preperiodic points `z_n -> z0` with two angles `e_n- -> t-` from below and `e_n+ -> t+` from above. By [P] Prop. 2.2 and Lemma 3.6 the curve `c_n` is continuous at `1/2` and ends there along both parameter rays `e_n-` and `e_n+`, so they co-land for large `n`. This is Lemma 5.1.

**Step D (periodic pairs).** The proof of [P] Lemma 3.5 takes `x` in the Hubbard tree near `z0`, with no branch point and with the basin exclusion discussed in the [audit](C1_fiber_bridge_audit.md#d-primitive-roots), and finds a repelling periodic `z1` in `[x, z0)` with exactly two rays. Let `w` be the point of the orbit of `z1` on `[z1, z0]` nearest `z0`, and `S` the side of the two rays at `w` that contains `c0`.

1. *`S` contains no point of the orbit of `w`.* The orbit lies in the tree. The tree meets `S` in `(w, z0]` and the part from `z0` into the Fatou component of `c0`, whose end is `c0`. The first has no orbit point by choice of `w`, and the second none because the orbit is repelling and is not `z0`.
2. *`S` is the critical value sector.* Let `S'` be that sector, at an orbit point `w'`. If `w' = w`, both are the sector at `w` containing `c0`. Otherwise `w'` is outside `S`, so the boundary of `S'` misses `S`. As `S` is connected and contains `c0`, it lies strictly inside `S'`. That contradicts that the arc of `S'` is the shortest ([M] Thm. 1.1 and the definition of the characteristic arc).
3. By [M] Thm. 1.2 the parameter rays at the two angles of `w` co-land.
4. As `x -> z0`, `w -> z0`. The Julia set is locally connected, so limits of the angles of `w` are angles of `z0`. A primitive `z0` has only `t-` and `t+` ([M] Lemma 2.7), and `S` contains the sector at `z0`, so the angles tend to `t-` from below and to `t+` from above. []

Step D uses neither [P] Lemma 3.6 nor parabolic implosion.

## Lemma 6.1

Let `c0` be a Misiurewicz point, `l` the preperiod of its critical value, `a = f^l(c0)` the first periodic point on the critical orbit, `p` its period and `k` its number of rays. [T] Lemmas 2.2-2.5 give nested domains `B_n` around `a`, each bounded by `k` rational ray pairs landing at points `y_{n,j}`, with `f^{kp}: B_n -> B_{n-1}` a homeomorphism. The closure of `B_n` meets the Hubbard tree in the segments `[y_{n,j}, a]`, which shrink to `a`. The critical orbit is a finite subset of the tree. So for large `n` the closure of `B_n` contains no critical orbit point but `a`.

The `y_{n,j}` are not on the grand orbit of the critical point: they are eventually mapped to the periodic point `x0` of [T] Lemma 2.3. If the cycle of `x0` were on that grand orbit it would be the cycle of `a`, but `x0` is in `U` and not `c0`, and `U` contains no critical orbit point but `c0` ([T] (5)).

This is Lemma 6.1 for `z = a`, the only case used in [F] Thm. 6.4.

**Step A (the other points of the cycle).** Write `a_i = f^i(a)` for `0 < i < p`, and take `n` as above. Pull `B_n` back along `a_i -> a_{i+1} -> ... -> a_p = a`. Suppose `W`, containing `a_{i+1}`, is already a homeomorphic pullback of `B_n` under `f^m`, `m = p - i - 1`, up to the boundary. The next pullback is one if `c0` is not in the closure of `W`. If it were, `f^m(c0)` would be a critical orbit point in the closure of `B_n`, so `f^m(c0) = a = f^m(a_{i+1})`, and injectivity would give `c0 = a_{i+1}`. But `c0` is not periodic. So `f^{p-i}` maps the closure of the pullback `W_i` at `a_i` injectively onto that of `B_n`. A critical orbit point in the closure of `W_i` is mapped to `a`, hence is `a_i`. The boundary of `W_i` consists of `k` rational ray pairs with landing points off the grand orbit of the critical point, as before. []

It is not enough that `c0` is outside the closure of `B_n`: every intermediate pullback has to miss it.

## Lemma 6.2

Let `Arg(c0)` denote the `k` dynamic angles at the critical value. These are exactly the **rational** parameter angles at `c0` ([T] Lemma 2.10). This suffices throughout. [T] Lemma 2.15 gives `k` co-landing parameter ray pairs `d_{j,n}-`, `d_{j,n}+` at points `c_{j,n}`, bounding a region that contains `c0`. The angles in the closed region form a set `Q_n` of `k` closed intervals, each with one element of `Arg(c0)` for sufficiently large `n` by the width bound below and the minimum spacing of distinct accesses (automatic for one access).

**Rate.** By [T] Lemma 2.8, doubling iterated `l + nkp` times is injective on `Q_n`. So each interval has length strictly less than `2^-(l+nkp)`. For sufficiently large `n` with `2^-(l+nkp) < eps` every angle at distance at least `eps` from `Arg(c0)` is outside `Q_n`, so its parameter ray is separated from `c0` by one of the `k` pairs. The points `c_{j,n}` are Misiurewicz points, except `c_{0,0}`, so these pairs are preperiodic.

**Step B (periodic pair on the side of angle zero).** The points of the tree other than `c0` are on one side of the rays at `c0`, since `c0` is an endpoint of the tree. This is also the side of angle zero. Otherwise `c0` would lie strictly between `0` and the landing point `b` of the ray at angle zero. As `f` folds `[-b, b]` at `0`, it would map `[0, b]` into itself onto `[c0, b]`, and the critical orbit and the tree would lie in `[c0, b]`, which does not contain `0`.

[T] Lemma 2.3 gives on this side a periodic `x0` as near `c0` as desired, with exactly two angles and no other point of its orbit on `[x0, c0]`. By [T] Lemma 2.11 the parameter rays at these angles co-land. As `x0 -> c0` the two angles tend to the least and the greatest element of `Arg(c0)`, from outside. So for every `eps` one periodic pair separates `c0` from all rays of the gap containing zero at distance at least `eps` from `Arg(c0)`.

**Step C (the other sides).** Let `I` be another component of the circle minus `Arg(c0)`; there are `k - 1`. By the rate, some `c_{j,n}` with `j >= 1` has two rays in `I` within `eps` of its two ends. It is a Misiurewicz point other than `c0`. Parameter rays do not cross, so its rational angles all lie in `I`. Their finite set has least element `u` and greatest `v`. Zero is not in `I`, so the gap of `Arg(c_{j,n})` containing zero is the complement of `[u, v]`. Step B at `c_{j,n}` gives a periodic pair with one angle in `I` below `u` and one in `I` above `v`. It separates `[u, v]`, hence every angle of `I` at distance at least `eps` from the ends of `I`, from `c0`. []

Steps B and C give one periodic pair for each of the `k` components, which is Lemma 6.2 as stated.

## Theorem 6.4 directly

[T] Thm. 2.18 says that the regions of Lemma 2.15, cut off by an equipotential, shrink to `c0`. Let `c != c0` be in `M`. For large `n` it is outside the closed region, so one of the `k` rational pairs separates it from `c0` and avoids both. So the fiber of `c0` in the sense of [F] Def. 3.2 is trivial. This uses neither Lemma 6.1 nor Lemma 6.2.

## Finite check

`tests/test_C1_fiber_second_sources.py` looks for the pairs of Steps B to D among all periodic pairs of ray period at most ten, by exact arithmetic: around three primitive roots, and in every gap of the angles at four Misiurewicz points with one, two and three rays. The best pair gets closer as the period bound grows. This illustrates the statements. It proves none of them.

## What stays open

1. The imports of [T] and [P] listed above are taken from those papers.
2. The independent audit verifies conditional implications. The analytic inputs and their realization in Lean remain open.
3. Every parameter concerned has a trivial fiber by the cited theorems. Nothing here bears on `ResidualClosureNoMissingLinks`.
