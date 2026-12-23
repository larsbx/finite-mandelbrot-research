# External claim of MLC: status record (2026-12-23)

Status: external claim, unverified. This note accepts no theorem tag, closes no
residual exit and changes no proof state. C1 is not proved.
[C1 proof criteria](C1_proof_definition_and_priority.md) and
[proof/c1/records.toml](../proof/c1/records.toml) remain authoritative.

## Claim

Manvir Jaswal, *The Mandelbrot set is locally connected*, preprint v4,
2026-12-22. It claims that `M` is locally connected, that hyperbolic parameters
are dense in the quadratic family, and that the boundary of `M` has zero area.

| Pinned source | Role | PDF SHA-256 |
| --- | --- | --- |
| [10.5281/zenodo.25542974](https://doi.org/10.5281/zenodo.25542974), v4 | Assembly, area, consequences | `12d02aa5ee42c1efedd674b607b85478c30e9a55747775992f35498eca539093` |
| [10.5281/zenodo.25506930](https://doi.org/10.5281/zenodo.25506930), v3 | Primitive copies | `bd0e4e19d6e090c20fd3b9c3c45fadbc60858caa55b6a278464444f721a61805` |
| Same record, constants supplement | Primitive copies | `2b2a40b1e7e9834dd9997f8b304b1baf9a8b7f45b68e773bf0a49dbaf244d41d` |
| [10.5281/zenodo.25506943](https://doi.org/10.5281/zenodo.25506943), v2 | Satellite nests, unbounded denominators | `972244c47e4bc2a0ff60d0c53d8823016ce5ac875d9b1c671456da36c5ece6c5` |
| [10.5281/zenodo.25506946](https://doi.org/10.5281/zenodo.25506946), v2 | Nearly neutral cycles, used by the satellite paper | `d80c08f5ba1cc8e94706097a4b2f2e6f2f335d9d211502fcf41127d84e6b3bc0` |

The proof splits `c in M` into four cases:

| Case | Source given | Status here |
| --- | --- | --- |
| Not infinitely renormalizable | Yoccoz | Class-specific import family already in the tag ledger |
| Infinitely many primitive levels | Primitive-copies preprint | Unverified |
| Eventually satellite, bounded relative periods | Dudko–Lyubich | Candidate restricted import, pending statement-level review |
| Eventually satellite, unbounded relative periods | Unbounded-denominators preprint | Unverified |

## Review boundary

- Read: the case assembly and the stated consequences of the main paper.
- Not checked: the estimates in the companion papers, on which both new cases rest.
- The main paper states that AI models were used throughout. It mentions no
  formal proof.
- An AI-assisted [audit](https://github.com/elliotglazer/mlc-audit) exists. It was
  not read here. A [video summary](https://youtube.com/shorts/mrTZn4qeFyI) says it
  reports no unresolved gap after repairs and no independent human endorsement.

## Consequences if the claim is confirmed

| Item | Consequence |
| --- | --- |
| `ResidualClosureNoMissingLinks` | Its mathematical content would follow from triviality of all fibers |
| Remaining C1 blocks | Still required: catalogue adequacy, fiber adapter, exit closure, final proof object |
| OQ3, interior completeness | Expected positive for boxes compactly inside `M`; needs a written proof |
| OQ4 and ROADMAP Phase 3 | Total `UNKNOWN` area expected to tend to zero under complete refinement; no rate follows |

Parameter local connectivity does not give local connectivity of every Julia
set, so the Julia programme's regimes stay separate.

The tag ledger forbids `MLC_STRENGTH_GLOBAL` as a premise for C1. That rule
stands. If the claim is confirmed, "C1 proved natively" and "C1 follows from
external MLC" must be recorded as different results, and admitting the second
needs an explicit policy decision.

## Working order

Logical priority is unchanged: `ResidualClosureNoMissingLinks` is still the
highest-priority open block. Effort goes first to work that C1 needs whether or
not the claim holds:

1. `SeparatorCatalogueAdequacyProofObjects`;
2. `FiberDefinitionAdapterProofObject`;
3. statement-level review of Dudko–Lyubich as a bounded-type restricted import.
   The preprint cites it as Publ. Math. IHES 143 (2026), 97–141; confirm the
   published statement first;
4. new unconditional work on the generic residual case.

## Review triggers

Revisit this record when specialists publicly endorse or refute either new
case, when a formal proof appears, or when a pinned version is superseded or
withdrawn. Until then, cite this only as an unverified external claim.
