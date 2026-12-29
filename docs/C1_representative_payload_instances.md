# C1 representative payload instances

Status: payload instances for four theorem-tag families on a restricted domain. `TheoremTagPayloadInstances`, `TheoremTagImportSoundness` and `FiberDefinitionAdapter` stay `SCAFFOLDED`. C1 is not proved.

Kernel: `kernel/mojo/c1/theorem_tags/representative_payload_instances.mojo`.

## Domain

Component roots, component centers and Misiurewicz points, named by finite ray data as in [C1 fiber separator family](C1_fiber_separator_family.md). Component ray periods are at most 7 and Misiurewicz denominators at most 512. Anything else is refused.

Here the finite data *names* the parameter: a Misiurewicz point is by definition the landing point of its ray. No box or floating coordinate has to be associated with it, unlike in the `c = -2` instances.

## Statements imported

[M] is J. Milnor, *Periodic orbits, external rays and the Mandelbrot set*, arXiv:math/9905169v1. [R] is D. Schleicher, *Rational Parameter Rays of the Mandelbrot Set*, arXiv:math/9711213v2. [F] is D. Schleicher, *On Fibers and Local Connectivity of Mandelbrot and Multibrot Sets*, arXiv:math/9902155v1. [T] and [P] are the two papers of Tan Lei named in [C1 second sources for the sketched fiber lemmas](C1_fiber_second_sources.md). The kernel pins all five by version and by SHA-256 of the PDF read.

| Tag | Representative | Statement | Sketched in [F] | Second source | Rests on a sketch |
| --- | --- | --- | --- | --- | --- |
| `OrbitPortraitRayPairing` | root, center | [M] Thms. 1.2, 1.5, 2.4, Lemmas 2.6, 2.7, 6.1-6.3, Cors. 5.4, 5.5 | - | - | no |
| `RationalParameterRayLanding` | root | [R] Thm. 1.1 (1), (2) | - | - | no |
| `RationalParameterRayLanding` | Misiurewicz | [R] Thm. 1.1 (3), (4), proof of Lemma 4.1 | - | - | no |
| `KnownTrivialFiberClass` | center | [F] Prop. 3.3 | - | - | no |
| `KnownTrivialFiberClass` | root | [F] Cor. 5.3 | Lemma 5.1 | [P] Lemmas 3.5, 3.6 | no |
| `KnownTrivialFiberClass` | Misiurewicz | [F] Thm. 6.4 | Lemmas 6.1, 6.2 | [T] Thm. 2.18, for the theorem itself | no |
| `FiberDefinitionEquivalence` | two of them | [F] Defs. 3.1, 3.2, Cor. 5.3, Prop. 7.6 | Lemmas 5.1, 6.1, 6.2 | [P] Lemmas 3.5, 3.6; [T] Lemmas 2.2-2.6 with Step A; [T] Lemmas 2.3, 2.8, 2.11, 2.15 with Steps B, C | no |

"Rests on a sketch" means the source proves the statement through a lemma for which it gives only a sketch, and no second source is pinned for that lemma or for the statement. The flag is computed from the lists in the record, not declared. A payload whose statement lacks a listed second source is rejected. Steps A to C are arguments of this repository, written in the second-sources note, so the last row depends on them; the two trivial-fiber rows do not. A center has no landing payload, because no ray lands there.

## What is checked

An instance is admitted when both existing gates accept it, `theorem_tag_admissible_for_final` and `theorem_tag_payload_admissible`. The fields that say an assumption is met come from one check that recomputes the witness:

- **Orbit portrait.** The pair generates a family of sets satisfying the four conditions of [M] Lemma 2.3 and bounds its shortest arc. The stored orbit period, ray period and valence are those of that portrait, and they fall under one of the two cases of [M] Lemma 2.7, or are the zero portrait.
- **Landing, trivial fiber.** The representative is valid, the pinned statement is the one for its class, and the stored preperiod and period are those of the ray under doubling. A root or center also needs its own orbit-portrait payload, since that is what makes its name denote a component.
- **Fiber definition.** The claimed relation replays from its witness without a search: the two names are one point, or the two lie in one component closure, or the given periodic pair avoids both and has them on opposite sides. Both names need their naming import: the orbit portrait of a component, the landing of a Misiurewicz ray. A separating pair needs its own landing payload, hence its portrait.

`UNRESOLVED` never yields a payload: a search that stopped at its bound sets `uses_bounded_search_only`, which the payload gate rejects.

The fields that exclude a generic boundary claim and a residual-closure claim are constant. They hold by construction, since an instance concerns one or two named representatives.

## Required fields

| Field of the import ledger | Where it is met |
| --- | --- |
| `ray_pair`, `formal_portrait_conditions_replayed`, `characteristic_arc_replayed` | validity of the pair |
| `orbit_period_ray_period_valence` | the recomputed portrait type |
| `rational_address`, `period_preperiod_data` | the representative and its recomputed ray type |
| `landing_theorem_source`, `family_identifier` | the pinned statement; the quadratic family |
| `on_separator_convention_matches_adapter` | a pair through a representative never separates it |
| `separator_family_matches_fiber_definition` | the proposition of the fiber separator family note, with its closure clause |
| `representatives_are_in_adapter_domain` | validity of both representatives |
| `all_separator_imports_checked` | the landing payload of the separating pair |
| `finite_membership_certificate`, `hypotheses_checked` | validity and the ray type |

The proposition cited for `separator_family_matches_fiber_definition` is a written proof, not a machine-checked one.

## What this does not establish

1. No payload exists for a parameter given by a box or a nest.
2. The second sources import results of Douady-Hubbard, Lavaurs, Wittner and Shishikura, which are not pinned. The [bridge audit](C1_fiber_bridge_audit.md) checks conditional steps and proposes a shorter dependency route. The tables above describe the unchanged kernel.
3. All these fibers are trivial by the cited theorems. Nothing here bears on `ResidualClosureNoMissingLinks`.
