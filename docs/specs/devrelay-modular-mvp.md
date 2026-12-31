# DevRelay modular MVP, developed using Superpowers

Date: 2026-09-28. Status: corrected candidate product direction for discussion; not an approved baseline or implementation claim.

## November 30 proposal for everyday coding work

The modular preview shipped after the September proposal. The [installed workflow audit](../../CURRENT_STATUS.md) found that its coding command could verify a greeting change while the requested language was still unresolved. The smallest useful next release would connect the existing interview and completion checks to that command. The operator would describe the change once and resume the same work item after any questions.

| Everyday behavior | Minimal implementation |
| --- | --- |
| Remember how the owner works | Use the existing personal Codex instructions for standing preferences and ProjectMemory for project decisions. At closeout, save an explicit lasting instruction in its intended scope. Offer an inferred lesson for confirmation when there is concrete feedback. A correction replaces the active rule and preserves its source. A routine success needs no new memory entry. |
| Require the applicable work | Reuse Questions, the inspect/edit/test coding workflow, and the existing verification policy. Bind the interview outcome and required evidence to the exact work item. An unresolved blocking question pauses editing. Missing required test or review evidence keeps the work open. Resume from the existing checkpoint. |
| Learn when another agent helps | Start with one implementer carrying a goal and acceptance criteria. Assign an independent reviewer whenever policy requires one. Use existing run records to compare eligible role configurations on similar held-out tasks. Change the default only when time through acceptance improves without losing quality or increasing rework beyond the agreed limit. |

The first trial spans two small repositories. In the first, resolve a deliberately ambiguous request and capture one reusable preference. In the second, verify that a fresh chat applies the preference while the first repository's answer stays local. Attempt to complete a change with missing required evidence, then resume and supply it. These cases also provide a baseline for later role comparisons.

File-based memory and end-of-task reflection have small, inspectable precedents. The following are design references reviewed from upstream documentation. Windows Desktop interoperability with DevRelay remains untested.

- [Agent Memory Harness](https://github.com/rosenlo/agent-memory-harness) uses repo-local notes and an index discovered through agent instructions. Its Codex CLI support is described as partially verified.
- [Compound Engineering](https://github.com/EveryInc/compound-engineering-plugin) saves reusable lessons from completed work for the next planning session.
- [Meta-Harness](https://github.com/stanford-iris-lab/meta-harness) searches over harness code with a fixed model. Its experiment pattern becomes useful once representative tasks and a stable acceptance check exist.

This proposal adds no runtime dependency. Keep the larger lifecycle available to workflows that require it. Semantic search, automated harness search, and additional agent roles can be introduced individually when a measured failure justifies them.

## Owner intent

Use Superpowers as the development methodology/tooling to build DevRelay. The immediate task is not to wrap Superpowers as a DevRelay plug-in.

DevRelay's first release should concentrate on a small modular framework with standardized plug-in boundaries and a catalog of supported implementations. The larger engineering lifecycle already developed can become a reference workflow composed using the framework, rather than the prerequisite for shipping the framework itself.

Operation remains inside ChatGPT Desktop on Windows. Both existing repositories and new projects remain intended use cases. Neither requires a separate orchestration engine; they are inputs and eventual workflows that the modular framework should accommodate.

This corrects the earlier, unapproved proposal to prioritize a Superpowers executor/reviewer adapter. No such adapter was installed or implemented.

## Recommended first-release promise

Select a supported capability and compatible plug-in, supply its declared inputs, run it from Desktop, and receive a validated result with explicit evidence and recoverable execution state. Substitute a compatible implementation through configuration without changing Generic Core.

DevRelay standardizes the boundary and execution rules. The plug-in provides the capability. A workflow composes capabilities and supplies its own policy obligations.

## What ships

1. The smallest supported contract subset from existing `ModuleDefinition`, `ModulePlugin`, invocation and result contracts: identity/version, semantic inputs/outputs, configuration, capabilities, outcomes and evidence.
2. A generic loader/dispatcher that validates compatibility and explicit grants before invocation, validates results, and retains existing effect-checkpoint and recovery protections. Reuse the existing Core where it fits; do not write another engine.
3. A small checked catalog identifying supported versions, entry points, configuration and maturity. A catalog entry distinguishes contract-defined, fixture-conformant and live-conformant support.
4. A conformance harness so an adapter author can prove valid behavior, invalid-input rejection, permission boundaries, failures and applicable replay behavior.
5. A minimal Desktop entry skill for listing compatible plug-ins, invoking one and inspecting its result, backed by supported host tools.
6. Two live implementations of at least one shared capability, plus a small composition example. This demonstrates actual substitution rather than only a common manifest shape.

Exact initial plug-ins should be chosen by inspecting which existing bindings are already live and cheapest to qualify. Do not advertise external repositories as supported simply because a fixture or manifest exists. A Markdown/JSON catalog is sufficient initially; no marketplace service or graphical block editor is needed.

## What is outside the MVP acceptance boundary

- Completing the entire requirements-to-business-acceptance lifecycle as the default experience.
- A universal workflow builder, full preset catalog, large template library or arbitrary third-party compatibility.
- Meta-Harness optimization, agent strategy experiments and automatic policy tuning.
- Advanced parallel scheduling, multi-provider/model management and hosted operation.
- A full operator dashboard, graph explorer, marketplace, or cross-platform release.
- Making Superpowers a runtime dependency of shipped DevRelay or building its adapter now.

Existing code and evidence for these capabilities remain preserved. Moving a feature outside the MVP does not mark it accepted or remove safeguards from an existing active run.

## Relationship to the existing lifecycle

The framework provides the generic mechanisms. The current full engineering lifecycle becomes a proposed reference workflow/policy pack that uses those mechanisms. Requirements, architecture, specialized Gates and rich SDLC policies remain meaningful within that pack; the framework should not force every unrelated plug-in invocation through that entire process.

This is an actual release-scope and policy-boundary change, not just a simpler UI. It must be reflected in versioned requirements and architecture before changing runtime semantics. Generic Core must remain neutral. Existing validation, authorization, durable checkpoints, traceability obligations and required verification cannot be silently removed from already governed work.

A first small example can show test execution and result handling on an existing repository and a minimal new project. The current large lifecycle is a follow-on reference example whose maturity is reported honestly, not an MVP shipping prerequisite.

## How Superpowers is used

Use its design, planning, TDD, debugging and review practices while implementing the agreed MVP in this repository, inside Desktop. Treat it as development tooling, similar to a test or review tool. Its use during development does not determine DevRelay's runtime API or force a Superpowers dependency on users.

The upstream repository advertises Codex app support and MIT licensing. This scope review did not install it or prove its Windows helper compatibility. Installation/source qualification and use of its actual skills belong to the development setup, separate from the product plug-in catalog.

## First implementation sequence

1. Freeze the smaller product promise and map existing code to framework, adapter and reference-workflow responsibilities. Select exact already-implemented contracts/bindings to reuse.
2. Define the supported contract subset and qualification criteria; avoid extracting/reorganizing the entire repository before proving the boundary.
3. Package the minimal framework and small catalog with two live interchangeable implementations. Add only the missing glue and meaningful conformance tests.
4. Exercise valid invocation, substitution, composition, failure, denied permission, malformed results and applicable restart/replay paths inside Desktop.
5. Deliver a documented developer preview with measured evidence. Port/finish the broader lifecycle as a separate example after that preview works.

A four-hour session should target this first vertical slice. An exact completion estimate depends on the audit of reusable runtime paths and their current integration gaps; it is not established by this scope proposal.

## Session evidence

Bootstrap passed for `superpowers-modular-scope-20260928`, receipt `DPMBR-55650F4C11843D4B`. ProjectMemory baseline `PMB-MUC-7A172C974C0158E7`; baseline digest `sha256:47eddea9836521b0b1557782740121feab15d5fbc9ad6556654172b0334a57e4`; synopsis digest `sha256:4d1ec4b933d0736cb2d7ad568816788d50bcbc5dd018e7a95cce51fd83e6caab`; graph digest `sha256:1207f84ad9e7ea077f59f4a4d8731c31feb0b9e0ee8c22a75a02600e7d8dccee`. Inspected prior ProjectMemory session status: concluded.

Only a candidate scope document was changed. No product source, baseline, policy, installed plug-in, managed task, or Gate was changed. Candidate conclusion: preserve the owner's correction that Superpowers builds DevRelay; the modular framework/catalog is the proposed MVP and the larger lifecycle is a proposed reference workflow. No memory promotion is claimed.

## References

- [Existing Module and plug-in contracts](../module-contract.md)
- [Current broader product direction](modular-execution-product-direction.md)
- [Superpowers](https://github.com/obra/superpowers)
