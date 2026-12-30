# Direct Misiurewicz separation and periodic replacement

For a Misiurewicz parameter m, two results of Tan Lei give the rational separation needed in the fiber argument. **One further cut suffices for periodic replacement** if the first cut is preperiodic. The target x may have no specified ray.

The new [Lean proofs](../proof/c1/lean/TanDirect.lean) are conditional. The [Mojo adapter](../kernel/mojo/c1/separator/tan_cuts.mojo) checks finite data on the existing representative domain. C1 and `ResidualClosureNoMissingLinks` remain open.

## Why a closed side matters

Take the cut with addresses 9/56 and 11/56. The parameter named by 15/56 is also on this cut. Comparing the third address with the open interval alone would put this parameter outside. The landing test has to run first. A parameter on the cut belongs to its retained closed side and the cut cannot separate it.

Tan Lei's [1992 paper](https://www.numdam.org/item/AIF_1992__42_4_707_0.pdf) supplies two different inputs. Lemma 2.15, equation (20) and the following definition on p. 728 describe rational pairs bounding a common region and its equipotential truncation. Theorem 2.18 on pp. 733–734 supplies a neighborhood basis for those same pieces on M. The PDF pin and qualifications are recorded in the [source audit](C1_fiber_bridge_audit.md).

In Lean, X ranges over M. Before orientation, `home` is the inside of the address interval that omits zero. After orientation, it means the side containing m. A valid family has m strictly off every line. Each wall meets M only at its landing. The other walls keep that landing strictly on the m-side.

1. `activeOfLandings` derives the incidence condition from uniqueness of the landing and the pairwise side checks.
2. `closedAdapter` shows that the capped open cell together with its walls agrees on M with the intersection of the closed sides. The cap contains every point of M. A retained point off all walls must lie on every strict home side. A point on a wall is retained by incidence.
3. `scan_none` and `scan_sound` identify the two outcomes of a scan on valid data. Given x ≠ m, choose a neighborhood of m omitting x. The basis gives a piece inside it. Thus the scan finds a rational cut strictly separating m and x. This proves `locate` and `singleton_iff`. Every rational pair is an allowed separation line under Schleicher's definitions, so adding component lines cannot enlarge that singleton fiber.

The identification of the actual open cell with the common strict sides uses the planar separation of disjoint proper lines. The classical realization of the walls, the zero potential on M, the basis and the separating neighborhoods enter as hypotheses. Local connectivity by itself does not identify any cuts.

## Why one more cut works

Suppose a rational pair separates two distinct Misiurewicz parameters m and q. One is on the inside. Its finite rational accesses lie strictly between the cut endpoints. Apply [Step B](C1_fiber_bridge_audit.md#b-the-gap-containing-zero) there, with these endpoints as the outer bounds. The new periodic pair brackets all accesses of that parameter and is strictly inside the old pair. Nesting keeps the other parameter outside. The nesting law requires at least one periodic pair. Two preperiodic pairs may have strictly nested endpoints and still share their landing. This proves `periodicBetween` using `inward` and the earlier `stepB`.

Now take an arbitrary x ≠ m. Use `locate` at m to obtain a cut separating m from x. Retain a periodic cut. Otherwise its landing q is Misiurewicz and q ≠ m. Use `locate` again at m, this time against q. The preceding argument gives a periodic pair separating m and q. It also separates m and x.

Here is the transfer argument. The old line through q and the new periodic line are disjoint. For disjoint proper lines one open side of the old line and one open side of the new line cover the plane. Indeed take each side containing the other line. Their opposite closed sides are disjoint. In particular q must lie on the chosen new side, so m lies on the chosen old side. Since x is strictly opposite m on the old line, x must lie on the chosen new side with q. This also rules out x lying on the new line. The proof `transfer` uses only this open cover on M, called `Unlinked`.

This gives `periodicAt`. Finally if an old preperiodic line at m separates arbitrary x and y, apply `periodicAt` to m and x, then use `transfer` again. The result `replacePair` gives equivalence of rational and periodic pair separation. The construction uses neither a uniform approximation rate nor a gap location hypothesis for every Tan cut. It bypasses the applications of Schleicher 6.1 and 6.2 in this route. It does not establish their full statements.

The remaining inputs include the rational landing classification, Step B's nearby dynamic pairs, transfer and compact avoidance, the access-side correspondence, strict nesting and planar unlinking. The theorem `fiberDefinition` separately assumes triviality on common hyperbolic closures and reduction of component lines off such closures. It preserves the [common-closure clause](C1_fiber_separator_family.md). No step asserts that all fibers are trivial.

## What the kernel checks

The [payload](../kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo) pins both Tan locators together for the singleton result. The pair payload also requires the Step B and periodic replacement record and the existing primitive-root import. The native step identifiers and the source versions, hashes and locators must match. Dropping a dependency, keeping only one Tan locator or substituting a different adapter invalidates admission.

- Ordinary payloads replay the original claim and naming imports. Each Misiurewicz name also needs its direct trivial-fiber import. For separation involving such a name, a supplied periodic pair replays as a one-cut strict witness. A period-one name cannot serve as two distinct rays.
- `closed_side_scan` checks every supplied cut before looking for a hit. It rejects invalid, coincident or inactive walls and any wall through m. It returns −2 for invalid input, −1 for retention and otherwise the first strict exclusion index. Retention grants no equality or fiber verdict.
- `admits_replacement` requires the Misiurewicz name first. It accepts the identical periodic cut or a strictly nested periodic replacement with the correct orientation. It rechecks the final pair on both names. The direct enlargement case is an additional finite option.
- `admits_via_landing` recomputes the first preperiodic cut's landing and checks the auxiliary cut against that landing and m. The same periodic witness must validate the intermediate and final claims. This allows a periodic witness disjoint from the original interval.
- Both derivation methods require the underlying payload to pass both import gates. An exhausted prefix, an on-line witness, equality or a common-closure exit cannot be relabeled as a separation. Denominators remain bounded by 512 and root periods by seven.

No finite list is certified to appear at an actual Tan level. The executable checks replay supplied witnesses. They do not construct the analytic family, guarantee a successful bounded search or provide an extraction algorithm for boxes or nests. The Lean arguments verify the abstract implications under explicit assumptions. Compilation of the Mojo implementation is tested separately.

## Replay

From the repository root with Lean 4.36.0 and the locked pixi environment, run

```sh
set -e
out=$(mktemp -d)
export LEAN_PATH="$out"
lean -o "$out/FiberBridges.olean" proof/c1/lean/FiberBridges.lean
lean proof/c1/lean/Audit.lean
lean -o "$out/TanDirect.olean" proof/c1/lean/TanDirect.lean
lean proof/c1/lean/TanAudit.lean
pixi run --locked mojo-smoke
pixi run --locked python -m pytest -q tests/test_C1_tan_direct.py tests/test_C1_representative_payload_instances.py
```

The [independent rational table](../tests/test_C1_tan_direct.py) compares the [compiled fixture](../kernel/mojo/entrypoints/tan_replacement.mojo) with seven lists of cuts, eight Misiurewicz names and 28 target names. Each of 1,568 rows includes a scan result and three ten-bit masks for direct replacement and two auxiliary choices. Each bit corresponds to one candidate of period two through four. Separate smoke controls include period seven, a third access, malformed later walls, missing sources and stale bindings.
