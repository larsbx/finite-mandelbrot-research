# C1 square payload instances

Status: payload instances of two theorem-tag families for parameters given by squares. `SeparatorCatalogueSoundness`, `TheoremTagPayloadInstances`, `TheoremTagImportSoundness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`. C1 is not proved.

Kernel: `kernel/mojo/c1/theorem_tags/square_payload_instances.mojo`. The pinned sources [M] and [F] are those of [C1 representative payload instances](C1_representative_payload_instances.md).

## Domain

A *place* is either a square, standing for every parameter of the Mandelbrot set in it, or one root, center or Misiurewicz point named by ray data. The square needs no name and may lie in no hyperbolic component. Ray periods are 2 to 7.

## Relation to the box and nest payloads

[Common closure](C1_common_closure.md) and [periodic boxes](C1_periodic_boxes.md) treat boxes and nests, and they also certify membership in `M`. Between two squares the separation payload here is the weaker statement: it speaks only of the parameters of `M` in each square. The case that only this note covers is a square against a parameter named by ray data. Such a parameter can be irrational, so no box or specified tail denotes it exactly.

## The two payloads

| Payload | Tag | Asserts | Finite witness, recomputed on checking | Pinned statements |
| --- | --- | --- | --- | --- |
| `SquareFiberPayload` | `KnownTrivialFiberClass` | every parameter in the square has a trivial fiber | the named component certificate ([C1 box component certificates](C1_box_component_certificates.md)) | [F] Prop. 3.3; [M] Lemmas 6.1-6.3; [M] Thms. 1.1, 1.2, Lemmas 2.7, 2.9 |
| `SquareSeparationPayload` | `FiberDefinitionEquivalence` | any parameters of the two places are in different fibers | the sides of one periodic pair ([C1 box side certificates](C1_box_side_certificates.md)) | [F] Defs. 3.1, 3.2; [M] Thms. 1.1, 1.2, Lemmas 2.7, 2.9 |

Both pass the two existing gates `theorem_tag_admissible_for_final` and `theorem_tag_payload_admissible`. The component of the first needs its orbit-portrait payload. The pair of the second needs its landing payload, and a named place needs the portrait or landing payload that makes its name denote a parameter. A pair of two named places is refused: it belongs to the representative payloads.

The second statement is the definition of a separation line only. Neither the closure clause nor periodic replacement enters, so no sketched lemma is involved.

## Soundness

**Theorem.** Let a `SquareSeparationPayload` with pair `R` be admitted, and let `c`, `c'` be parameters of `M` in its first and second place. Then the two parameter rays of `R` land together, the line they form with their landing point avoids `c` and `c'`, and `c` and `c'` are in different components of its complement.

*Proof.* The rays of `R` land together at its root by the landing payload. For a square, soundness of the box side certificate puts all its parameters in the open wake or in the complement of its closure, according to the verdict. For a named place this is the side table of the [fiber separator family](C1_fiber_separator_family.md), and a parameter on the line gets the third value, which the check refuses. The verdicts are opposite. []

This is the implication of `SeparatorCatalogueSoundness`, from a finite certificate to a classical separation by rational rays, for this one class of certificates. The block asks for it over every certificate the final object admits, and it stays scaffolded.

**Theorem.** If a `SquareFiberPayload` is admitted, every parameter in its square is in the named component, so its fiber is trivial by [F] Prop. 3.3. In particular it is in a different fiber than every other parameter of `M`. []

So the closure clause needs no payload of its own for a square: when it holds, the first payload already separates the fibers.

## Which separations exist

**Theorem.** Let `c`, `c'` in `M` be in different fibers and in no common hyperbolic closure. Then some periodic pair `R` separates them. If neither is a root of the ray period of `R`, small enough squares around them have an admitted payload with `R`, provided precision and the period bound suffice.

*Proof.* The proposition of the fiber separator family gives `R`, and the extraction theorem of the box side note gives the sides. []

The hypothesis is that the fibers differ. Deciding that is the open problem, and an exhausted search yields no payload.

## Evidence

- For nine squares, around `-2`, `i`, the period-doubling limit, one parameter in each of four components, the root `-3/4` and one further parameter, the admitted payloads are those computed by the reference. The first three are in no certified component and are separated from each other.
- Refused: a wrong component, another statement, another file hash, a pair with both places on one side, a pair through a named root, an invalid pair, the pair `(0, 1)`, a square across the separator, two named places, and a name that denotes nothing.

## What this does not establish

1. No payload says that two parameters are in **one** fiber. A square never certifies equality.
2. There is no payload for a square that misses closed components ([C1 squares at the boundary of a component](C1_box_boundary_squares.md)). No tag family of the ledger has that conclusion, and the fiber relation does not need it.
3. The theorems of [M] and [F] are imported. The proofs here are written, not machine-checked.
4. Nothing here bears on `ResidualClosureNoMissingLinks`.
