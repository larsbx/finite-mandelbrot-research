# C1 representative payload instances

Status: payload instances for three theorem-tag families on a restricted domain. `TheoremTagPayloadInstances`, `TheoremTagImportSoundness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`. C1 is not proved.

Kernel: `kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo`.

## Domain

Component roots, component centers and Misiurewicz points, named by finite ray data as in [C1 fiber separator family](C1_fiber_separator_family.md). Component ray periods are at most 7 and Misiurewicz denominators at most 512. Anything else is refused.

Here the finite data *names* the parameter: a Misiurewicz point is by definition the landing point of its ray. No box or floating coordinate has to be associated with it, unlike in the `c = -2` instances.

## Statements imported

[R] is D. Schleicher, *Rational Parameter Rays of the Mandelbrot Set*, arXiv:math/9711213v2. [F] is D. Schleicher, *On Fibers and Local Connectivity of Mandelbrot and Multibrot Sets*, arXiv:math/9902155v1. The kernel pins both by version and by SHA-256 of the PDF read.

| Tag | Representative | Statement | Rests on a sketch |
| --- | --- | --- | --- |
| `RationalParameterRayLanding` | root | [R] Thm. 1.1 (1), (2) | no |
| `RationalParameterRayLanding` | Misiurewicz | [R] Thm. 1.1 (3), (4) | no |
| `KnownTrivialFiberClass` | center | [F] Prop. 3.3 | no |
| `KnownTrivialFiberClass` | root | [F] Cor. 5.3 | yes, Lemma 5.1 |
| `KnownTrivialFiberClass` | Misiurewicz | [F] Thm. 6.4 | yes, Lemmas 6.1 and 6.2 |
| `FiberDefinitionEquivalence` | two of them | [F] Defs. 3.1, 3.2, Cor. 5.3, Prop. 7.6 | yes, Lemmas 5.1, 6.1 and 6.2 |

"Rests on a sketch" means the source itself proves the statement through a lemma for which it gives only a sketch and refers elsewhere. The flag is carried in the record. It does not block admission, and it marks where a second source should be pinned. A center has no landing payload, because no ray lands there.

## What is checked

An instance is admitted when both existing gates accept it, `theorem_tag_admissible_for_final` and `theorem_tag_payload_admissible`. The fields that say an assumption is met come from one check that recomputes the witness:

- **Landing, trivial fiber.** The representative is valid, the pinned statement is the one for its class, and the stored preperiod and period are those of the ray under doubling.
- **Fiber definition.** The claimed relation replays from its witness without a search: the two names are one point, or the two lie in one component closure, or the given periodic pair avoids both and has them on opposite sides. A separating pair also needs its own landing payload.

`UNRESOLVED` never yields a payload: a search that stopped at its bound sets `uses_bounded_search_only`, which the payload gate rejects.

The fields that exclude a generic boundary claim and a residual-closure claim are constant. They hold by construction, since an instance concerns one or two named representatives.

## Required fields

| Field of the import ledger | Where it is met |
| --- | --- |
| `rational_address`, `period_preperiod_data` | the representative and its recomputed ray type |
| `landing_theorem_source`, `family_identifier` | the pinned statement; the quadratic family |
| `on_separator_convention_matches_adapter` | a pair through a representative never separates it |
| `separator_family_matches_fiber_definition` | the proposition of the fiber separator family note, with its closure clause |
| `representatives_are_in_adapter_domain` | validity of both representatives |
| `all_separator_imports_checked` | the landing payload of the separating pair |
| `finite_membership_certificate`, `hypotheses_checked` | validity and the ray type |

The proposition in the fourth row is a written proof, not a machine-checked one.

## What this does not establish

1. No payload exists for a parameter given by a box or a nest.
2. The orbit-portrait theorems of Milnor used by the co-landing criterion have no tag family in the import ledger. Validity of a component root rests on them, so they are a dependency these instances do not record as a tag.
3. All these fibers are trivial by the cited theorems. Nothing here bears on `ResidualClosureNoMissingLinks`.
