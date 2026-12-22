// Candidate design only. No Gate decision, adapter receipt, or promotion.
import fs from "node:fs";
import { pathToFileURL } from "node:url";
import path from "node:path";
import { renderWorkspace } from "./render-workspace.mjs";
import { canonicalJsonDigest, sha256Digest } from "../../src/content-digest.mjs";
import { validateArchitectureArtifact, validateArchitectureChangeSetAgainstState, validateArchitectureChangeSetAgainstBaseline } from "../../src/architecture-artifact-validator.mjs";
import { normativeRequirementIds } from "../../src/requirements-artifact-validator.mjs";

const directory = "dogfood/runtime-reconciliation-20260918";
const load = filename => JSON.parse(fs.readFileSync(filename));

export function buildArchitectureCandidate() {
  const inputs = load(`${directory}/prepared-inputs.json`);
  for (const [file, ref] of [["project/architecture-baseline.json", inputs.architecture],
    ["project/requirements-baseline.json", inputs.requirements],
    ["project/project-overview-baseline.json", inputs.overview],
    [`${directory}/project-context.json`, inputs.context]]) {
    if (sha256Digest(fs.readFileSync(file)) !== ref.digest) throw new Error(`Design input drift: ${file}`);
  }
  const baseline = load("project/architecture-baseline.json");
  const requirements = load("project/requirements-baseline.json").requirements;
  const delta = load(`${directory}/requirements-delta.json`);
  const added = [...delta.sections.userStories.added, ...delta.sections.nonFunctionalRequirements.added, ...delta.sections.constraints.added];
  const family = name => added.filter(id => id.startsWith(`NFR-${name}-`) || id.startsWith(`CON-${name}-`));
  const sections = structuredClone(baseline.sections);
  const elements = sections.architectureModel.content.elements;
  const changes = { elementChanges: [], relationshipChanges: [], viewChanges: [], interfaceChanges: [], constraintChanges: [], decisionChanges: [] };
  const add = (suffix, name, parentId, responsibilities, stories, shared) => {
    const sourceRequirementIds = [...new Set([...stories, ...shared])].sort();
    const type = parentId === "EL-DEVRELAY-SYSTEM" ? "container" : "component";
    const element = { id: `EL-RUNTIME-${suffix}`, name, type, parentId,
      description: responsibilities.join(" "), responsibilities, tags: [type], properties: {}, sourceRequirementIds, sourceRefs: [] };
    if (elements.some(value => value.id === element.id)) throw new Error(`Duplicate proposed element: ${element.id}`);
    elements.push(element);
    changes.elementChanges.push({ changeId: `CHG-RUNTIME-${suffix}`, entityKind: "element", entityId: element.id,
      operation: "add", targetDigest: canonicalJsonDigest(element), compatibilityImpact: "backward-compatible",
      rationale: `Make ${name} ownership explicit while preserving existing lifecycle and Gate authorities.`, sourceRequirementIds });
  };
  add("ORCHESTRATOR", "Desktop frontier coordinator", "EL-SIM-LOCAL-HOST", [
    "Consume only Core-derived ready work and enforce versioned concurrency; advance frontiers only from verified integration completion facts.",
    "Checkpoint exact dispatch intent before operator handoff; quarantine uncertain effects and reconcile receipts without blind retries.",
    "Separate startup-only bootstrap instructions from substantive work; bind own-worktree memory receipts before substantive work and require candidate conclusion or explicit quarantine.",
    "Resolve independent adversarial review before merge readiness; escalate ambiguous integration conflicts to the owner.",
  ], ["US-DEV-DESKTOP-ORCHESTRATE-001", "US-DEV-AUTOMATIC-MEMORY-001", "US-DEV-DESKTOP-REVIEW-001"], family("DO"));
  add("TASK-ADAPTER", "Bounded Desktop task adapter", "EL-SIM-LOCAL-HOST", [
    "Accept exact immutable task plans with project, work, revision, executor, configuration, grants, prompt and idempotency identity.",
    "Perform only explicitly granted create, inspect, wait, message or handoff operations on bound tasks; return receipts without verification, Gate or graph authority.",
  ], ["US-DEV-DESKTOP-TASK-HARNESS-001"], family("DO"));
  add("WORKTREES", "Durable worktree ownership", "EL-SIM-LOCAL-HOST", [
    "Lease one isolated Git worktree to one exact attempt and task; validate repository identity and starting revision before dispatch.",
    "Reject concurrent substitution and expired ownership; preserve dirty or uncertain work until explicit safe recovery or cleanup disposition.",
  ], ["US-DEV-WORKTREE-LEASES-001"], family("DO"));
  add("QUALITY", "QualityPolicy cross-cutting Module", "EL-DEVRELAY-SYSTEM", [
    "Resolve versioned quality and independent-review obligations from exact approved inputs and bind them to each execution and verification attempt.",
    "Return deterministic obligations; existing verification and integration authorities enforce them. No policy adapter can approve its own work.",
  ], ["US-QC-QUALITY-POLICY-001"], family("QC"));
  add("CONTINUITY", "WorkContinuity cross-cutting Module", "EL-DEVRELAY-SYSTEM", [
    "Derive exact work identity from approved intent, revision, policy, assignment and effect inputs; atomically claim attempts before dispatch.",
    "Permit join, resume or reuse only after exact checkpoint and evidence validation; retain lineage and route semantic similarity or conflicting evidence to review.",
  ], ["US-QC-WORK-CONTINUITY-001"], family("QC"));
  add("PROJECT-CONTROL", "ProjectControl cross-cutting Module", "EL-DEVRELAY-SYSTEM", [
    "Reconcile exact authoritative baselines, lifecycle checkpoints and current work state into a read-only current-state report.",
    "Expose drift and missing evidence without replacing Gate decisions, dependency order or integration authority.",
  ], ["US-QC-PROJECT-CONTROL-001"], family("QC"));
  add("HUMAN-CONTROL", "HumanOrchestration cross-cutting Module", "EL-DEVRELAY-SYSTEM", [
    "Project lifecycle, task hierarchy, queue, worktrees, memory, tests, reviews, blockers and evidence from exact durable observations.",
    "Validate acyclic task topology and create typed intervention requests bound to the view digest and run version; dispatch only to the existing owning authority.",
    "Reject stale controls and replay exact receipts without repeating effects; expose routine work through one concise operator interaction.",
  ], ["US-DEV-DESKTOP-OPERATOR-VIEW-001", "US-HO-VIEW-001", "US-HO-CONTROL-001"], family("HO"));

  const boundaries = [
    ["ORCHESTRATOR", ["Core-derived frontier", "Approved assignment and quality obligations", "Memory-bound task intent"],
      ["Checkpointed dispatch reservation", "Bound task receipt or explicit uncertainty", "Candidate session conclusion"],
      "Reject stale frontier, missing memory, lost ownership or substituted receipts; quarantine uncertainty without unlocking dependent work."],
    ["TASK-ADAPTER", ["Exact DesktopTaskPlan", "Scoped grants", "Operation-specific bound task request"],
      ["Immutable provider operation receipt"],
      "Deny undeclared operations or targets; an unknown creation outcome must be reconciled before any repeat."],
    ["WORKTREES", ["Repository identity and starting revision", "Attempt identity", "Requested lease disposition"],
      ["Durable worktree lease", "Observed worktree state", "Safe cleanup or quarantine receipt"],
      "Reject dirty initial dispatch, repository substitution and concurrent ownership; never force cleanup of uncertain work."],
    ["QUALITY", ["Gate-approved quality baseline", "Exact execution context", "Risk and module bindings"],
      ["Deterministic verification and independent-review obligations"],
      "Reject stale or forged policy and missing consumer bindings; no adapter may waive required obligations."],
    ["CONTINUITY", ["Exact work fingerprint", "Attempt index", "Checkpointed result and verification evidence"],
      ["Execute, join, resume, reuse or review-required disposition", "Exact attempt lineage"],
      "Reject unverified reuse, conflicting claims and identity drift; similarity is only a review candidate."],
    ["PROJECT-CONTROL", ["Exact authoritative baseline and checkpoint references", "Bounded work and memory observations"],
      ["Read-only reconciled project snapshot", "Drift diagnostics and owning-authority routes"],
      "Expose unavailable or inconsistent sources without inventing progress or applying projected corrections."],
    ["HUMAN-CONTROL", ["Exact durable run and bounded observations", "Typed intervention bound to view digest and state version"],
      ["Read-only operator view", "Owning-handler request receipt"],
      "Reject stale views, invalid topology and unavailable or substituted handlers; replay exact controls without repeated effects."],
  ];
  for (const [suffix, semanticInputs, semanticOutputs, failureBehavior] of boundaries) {
    const element = elements.find(value => value.id === `EL-RUNTIME-${suffix}`);
    const intent = { id: `IF-RUNTIME-${suffix}`, name: element.name, purpose: element.description,
      ownerBoundary: element.id, providerElementId: element.id, consumerElementIds: ["EL-SIM-LOCAL-HOST"],
      interactionStyle: "synchronous", semanticInputs, semanticOutputs,
      protocolConstraints: ["Exact versioned artifacts and digests", "Explicit scoped grants", "No hidden conversational context"],
      failureBehavior, compatibilityObligations: ["Preserve existing lifecycle and authority boundaries", "Version changed artifact contracts explicitly"],
      securityPrivacyIntent: ["Project-confined least privilege", "No adapter graph or approval authority"],
      deliveryConsistencyIntent: ["Checkpoint effects before acknowledging success", "Exact replay and explicit uncertainty; never infer exactly-once delivery from an unrecorded response"],
      contractGeneration: { required: true, suggestedKinds: ["json-schema"] },
      sourceRequirementIds: element.sourceRequirementIds, sourceRefs: [] };
    sections.interfaceIntent.content.interfaces.push(intent);
    changes.interfaceChanges.push({ changeId: `CHG-RUNTIME-IF-${suffix}`, entityKind: "interface", entityId: intent.id,
      operation: "add", targetDigest: canonicalJsonDigest(intent), compatibilityImpact: "backward-compatible",
      rationale: "Declare the provider-neutral boundary before reconciling detailed contracts.", sourceRequirementIds: intent.sourceRequirementIds });
  }

  const design = sections.technicalDesign.content;
  for (const decision of load(`${directory}/decisions.json`)) {
    if (decision.status !== "proposed") throw new Error("Reconciliation cannot manufacture an accepted decision");
    const nativePath = `${directory}/${decision.id.toLowerCase()}.md`;
    decision.nativeArtifact = { artifactId: `native-${decision.id.toLowerCase()}`, schema: "https://devrelay.dev/native/madr/v1",
      mediaType: "text/markdown", digest: sha256Digest(fs.readFileSync(nativePath)), uri: pathToFileURL(path.resolve(nativePath)).href };
    sections.decisionRecords.content.decisions.push(decision);
    changes.decisionChanges.push({ changeId: `CHG-${decision.id}`, decisionId: decision.id,
      operation: "add", rationale: decision.outcome.justification, sourceRequirementIds: decision.sourceRequirementIds });
  }
  design.interfaceIntentIds.push(...changes.interfaceChanges.map(change => change.entityId));
  design.objective = "Complete the existing deterministic Desktop-operated runtime with explicit orchestration, quality, continuity and human-control ownership.";
  design.solutionSummary += " Compose bounded host operations and independent cross-cutting Modules; retain the existing construction lifecycle and all owning Gates.";
  design.failureHandling.push("After loss of lease ownership, prohibit commits and external effects; reconstruct exact durable state and reconcile uncertain effects before acquiring new work.");
  design.verificationIntent.push("Demonstrate real installed Desktop parallel work, independent review, integration, fresh-task memory and interruption recovery; fixture-only provider evidence is insufficient.");
  design.performanceReliabilityOperability.push("Measure HumanOrchestration projection p95 at or below 500 ms for 1,000 work items and 1,000 observations, and quality/continuity preflight p95 at or below 500 ms for 1,000 work items and 10,000 attempts; pin host and sample boundaries, excluding external provider latency.");
  const runtimeContainers = elements.filter(value => value.id.startsWith("EL-RUNTIME-") && value.type === "container");
  const runtimeComponents = elements.filter(value => value.id.startsWith("EL-RUNTIME-") && value.type === "component");
  for (const target of [...runtimeContainers, ...runtimeComponents.filter(value => value.id !== "EL-RUNTIME-ORCHESTRATOR")]) {
    const relationship = { id: `REL-RUNTIME-${target.id.slice(11)}`, sourceElementId: target.type === "container" ? "EL-SIM-LOCAL-HOST" : "EL-RUNTIME-ORCHESTRATOR",
      targetElementId: target.id, description: `Uses the bounded ${target.name} interface.`, interactionStyle: "synchronous",
      tags: [], sourceRequirementIds: target.sourceRequirementIds, sourceRefs: [] };
    sections.architectureModel.content.relationships.push(relationship);
    changes.relationshipChanges.push({ changeId: `CHG-${relationship.id}`, entityKind: "relationship", entityId: relationship.id,
      operation: "add", targetDigest: canonicalJsonDigest(relationship), compatibilityImpact: "backward-compatible",
      rationale: "Make the declared runtime interaction visible without transferring authority.", sourceRequirementIds: relationship.sourceRequirementIds });
  }
  for (const [type, scopeElementId, group] of [["container", "EL-DEVRELAY-SYSTEM", [...runtimeContainers, elements.find(value => value.id === "EL-SIM-LOCAL-HOST")]],
    ["component", "EL-SIM-LOCAL-HOST", runtimeComponents]]) {
    const elementIds = group.map(value => value.id);
    sections.diagrams.content.views.push({ viewKey: `VIEW-RUNTIME-${type.toUpperCase()}`, type, title: `Runtime ${type} boundaries`,
      purpose: "Explain ownership and bounded interactions for runtime completion.", audience: ["maintainers", "operators"], scopeElementId, elementIds,
      relationshipIds: sections.architectureModel.content.relationships.filter(value => elementIds.includes(value.sourceElementId) && elementIds.includes(value.targetElementId)).map(value => value.id), renderings: [] });
  }
  const workspace = renderWorkspace(sections.architectureModel.content, sections.diagrams.content.views);
  const workspaceRef = { artifactId: "structurizr-runtime-reconciliation-20260918", schema: "https://devrelay.dev/native/structurizr-workspace/v1",
    mediaType: "text/vnd.structurizr.dsl", digest: sha256Digest(Buffer.from(workspace)), uri: pathToFileURL(path.resolve(`${directory}/workspace.dsl`)).href };
  for (const view of sections.diagrams.content.views) {
    view.renderings = [{ format: "structurizr", artifact: workspaceRef }];
    const prior = baseline.sections.diagrams.content.views.find(value => value.viewKey === view.viewKey);
    changes.viewChanges.push({ changeId: `CHG-${view.viewKey}`, entityKind: "view", entityId: view.viewKey,
      operation: prior ? "modify" : "add", ...(prior ? { expectedBaseDigest: canonicalJsonDigest(prior) } : {}), targetDigest: canonicalJsonDigest(view),
      compatibilityImpact: "backward-compatible", rationale: "Bind the view to the complete updated native workspace.", sourceRequirementIds: [] });
  }
  sections.diagrams.content.architectureModelDigest = canonicalJsonDigest(sections.architectureModel.content);

  const targets = new Map();
  const collect = (kind, value, id = value.id) => {
    for (const requirementId of value.sourceRequirementIds ?? []) {
      const list = targets.get(requirementId) ?? [];
      list.push({ kind, id }); targets.set(requirementId, list);
    }
  };
  collect("technical-design", design, design.technicalDesignId);
  for (const value of elements) collect("element", value);
  for (const value of sections.architectureModel.content.relationships) collect("relationship", value);
  for (const value of sections.interfaceIntent.content.interfaces) collect("interface", value);
  for (const value of sections.architectureConstraints.content.constraints) collect("constraint", value);
  for (const value of sections.decisionRecords.content.decisions) collect("decision", value);
  for (const values of Object.values(changes)) for (const value of values) collect("change", value, value.changeId);
  const traceability = [...normativeRequirementIds(requirements)].sort().map(requirementId => {
    if (!targets.has(requirementId)) throw new Error(`Unmapped normative requirement: ${requirementId}`);
    return { requirementId, disposition: "designed",
      targets: targets.get(requirementId), rationale: added.includes(requirementId)
        ? "Proposed ownership and failure responsibilities address this requirement; execution, native design material and Gate evidence remain outstanding."
        : "Retain the exact previously approved architecture targets; acceptance must still be revalidated against current implementation." };
  });
  return { apiVersion: "devrelay.dev/v1alpha1", kind: "ArchitectureChangeSetDraft",
    changeSetId: "architecture-change-runtime-reconciliation-20260918", operation: inputs.route.selection.operation,
    projectArchitectureState: inputs.state.ref, baseArchitectureBaseline: inputs.architecture,
    baseArchitectureDigest: inputs.architecture.digest, targetRequirementsBaseline: inputs.requirements,
    targetProjectOverviewBaseline: inputs.overview, projectContext: inputs.context, repositorySnapshot: inputs.repository.ref,
    changeDisposition: "architecture-change", scope: { level: "change", boundary: "Existing Windows Desktop runtime completion",
      in: ["Desktop orchestration", "Quality and work continuity", "Human orchestration", "Recovery and acceptance evidence"],
      out: ["Local visual workspace", "Cognee integration", "Hosted execution", "Autonomous CLI agent launch"] },
    sections, changes, traceability, assumptions: [], risks: [{ id: "RISK-RUNTIME-NATIVE-EVIDENCE",
      statement: "Retained native diagrams do not yet describe the proposed additions; new proposed decisions lack declared-chain execution evidence.",
      impact: "This candidate cannot be approved until updated interface, diagram and decision material passes the declared chain.",
      mitigation: "Complete interface intents and native design artifacts, validate source closure and obtain genuine Core execution and Gate evidence." }],
    requiredEvidence: ["architecture/updated-native-design", "architecture/exact-source-closure", "architecture/interface-intent-review", "runtime/lease-expiry-recovery", "desktop/installed-end-to-end"], sourceRefs: [] };
}

export function validateCandidateStructure() {
  const candidate = buildArchitectureCandidate();
  const inputs = load(`${directory}/prepared-inputs.json`);
  validateArchitectureArtifact(candidate);
  validateArchitectureChangeSetAgainstState({ projectArchitectureState: inputs.state.value,
    projectArchitectureStateRef: inputs.state.ref, requirementsBaseline: load("project/requirements-baseline.json"), architectureChangeSet: candidate });
  validateArchitectureChangeSetAgainstBaseline({ architectureBaseline: load("project/architecture-baseline.json"),
    architectureBaselineRef: inputs.architecture, architectureChangeSet: candidate });
  return { kind: candidate.kind, digest: canonicalJsonDigest(candidate), normativeRequirements: candidate.traceability.length,
    addedElements: candidate.changes.elementChanges.length, authority: "candidate-only" };
}
