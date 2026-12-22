# Existing-project runtime reconciliation

Status: candidate inputs and diagnostic evidence only. No Module execution,
Gate promotion, approved architecture change, or runnable frontier is claimed.

## Scope reconciliation

The owner's retained decisions are runtime release first, Desktop as agent
operator, dependency-safe parallel agents, reliable memory, clear operator
visibility, and simple readable code. The visual workspace and optional Cognee
integration follow the runtime release. No new product choice is inferred here.

`project-context.json` validates through the owning
`validateRequirementsArtifact` API. Raw digest:
`sha256:ed22bb8c095871571cafb63eeeda7baeead123b34dd9557edee931ec451d158e`.
It is an input candidate, not a replacement approved ProjectOverview.

## Exact requirements delta

`requirements-delta.json` compares the current requirements against the exact
historical requirements bytes referenced by the current architecture baseline.
It records both input identities and raw digests, including the architecture
digest. Named-ID collections are compared by ID and canonical object content;
non-ID sections are not covered by this diagnostic comparison.

The current pair adds 37 acceptance criteria, 13 NFRs, and 9 constraints relative
to that architecture's requirements input. None of the old entries in those
three collections changed or disappeared. These additions concern Desktop
orchestration, quality/work continuity, and human orchestration. This identifies
required reconciliation coverage; it does not prove the implementation is absent
or that the historical implementation already satisfies it.

## Next authority-bearing artifacts

### Architecture candidate source

`architecture-candidate.mjs` builds one typed `ArchitectureChangeSetDraft` in
memory from exact digest-checked inputs. It preserves the existing target design
and adds seven components and seven provider-neutral interface intents:
frontier coordination, task adapter, worktree ownership, QualityPolicy,
WorkContinuity, ProjectControl and HumanOrchestration. The complete proposed
target has reciprocal references for all 192 normative requirements.

The owning structural validator, change-against-state validator and
change-against-baseline validator pass. Candidate canonical digest:
`sha256:ec73562fd9139b3307e46b25ae85885e043461727d5fa74383f5c6435db61717`.
This validates the proposed structure and change consistency, not implementation
coverage, native rendering correctness, adapter execution or Gate approval.

Updated native diagram evidence is now available as described below; the
candidate's conservative risk text predates that verification and does not
constitute a Gate disposition. Quality and human-orchestration
scale obligations retain their specified 500ms p95 thresholds, measured on a
pinned benchmark host/workload separately from provider latency.

Two new proposed MADR decisions are embedded in the candidate and bound to their
readable Markdown records by raw-byte digests. They address explicit authority
ownership and checkpoint-based uncertainty recovery; neither is accepted.
The 110 distinct retained native artifact references under prior architecture
sections were checked against their local repository paths: all 110 matched
their exact raw digests. This is bounded native-source closure, not proof of
all historical approval evidence or conformance of the newly extended model.

### Native workspace verification

`render-workspace.mjs` renders the complete canonical model without claiming
adapter execution. `materialize-native.mjs` creates the candidate JSON and DSL
and refuses to overwrite unequal files. The proposed cross-cutting modules are
system-level containers; the three host internals are components under the host.
Six new relationships and two new views describe their bounded interactions.

The repository's actual pinned Structurizr 2026.06.28 / Java 21 verifier passed
against `workspace.dsl` and `architecture-change-set-draft.json`:
182 elements, 171 relationships, hierarchy and 55 views match the canonical
candidate. `structurizr-conformance-proof.json` retains that exact result.
Normalized comparison files are under
`.devrelay/conformance/runtime-reconciliation-20260918/`.
This proves native model conformance, not execution of the full declared design
adapter chain or ArchitectureGate approval. Those remain the next boundaries.

`prepare-inputs.mjs` is a read-only input preparation utility. Run from the
repository root with the bundled Node runtime. It inventories 1,131 current
source/configuration files, including non-ignored untracked candidates and
tracked deletions; validates the candidate state; and calls Core's
`selectOperation` without registering or invoking any adapter. It repeats the
inventory and HEAD check to reject drift during capture. This is a bounded code
snapshot, not a complete repository backup or frozen release source archive.

The retained `prepared-inputs.json` records Core's `design-change` decision,
reason `BASELINE_REQUIRES_CHANGE_DESIGN`, and exact candidate state digest
`sha256:da02631ec31662f8a0a42398e2006362e5c4629260315c77c1320e557d76a944`.
Snapshot tree digest:
`sha256:418316202374bb3eb0e478e77d0e9a2f82e8db25583a71e1933a62f1d1cffa56`.
Rerun and compare before use: source edits invalidate this snapshot. Embedded
candidate values use canonical JSON bytes for their references, not the pretty
printed enclosing report. No project state file was replaced.

1. Capture current repository evidence including uncommitted candidate bytes.
2. Resolve historical architecture source references and reconcile all current
   normative requirements, not just the delta's newly added IDs.
3. Produce an ArchitectureChangeSetDraft with explicit components, ownership,
   recovery behavior, interface intents and reciprocal requirements coverage.
4. Execute the declared adapter chain through Core and present the actual Gate
   result. Provider fixtures or hand-authored approval labels are insufficient.
5. Continue through existing-contract changes, work planning, dependencies and
   assignment before managed implementation dispatch.

The expired-lease recovery scenario in
`docs/specs/runtime-dogfood-reconciliation.md` must enter this planning coverage.
Requirements themselves remain unchanged until the owning workflow establishes
that a change is necessary. User approval to proceed is retained; it is not a
substitute for missing validation or execution receipts.
