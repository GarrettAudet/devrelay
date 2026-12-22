workspace "DevRelay runtime reconciliation" "Proposed architecture; not Gate approved" {
  !identifiers flat
  !impliedRelationships false
  model {
    e0 = softwareSystem "DevRelay" "Deterministic orchestration runtime for composable software-engineering modules." {
      properties {
        "devrelay.id" "EL-DEVRELAY-SYSTEM"
      }
      e1 = container "Generic Core" "Owns generic registration, state-derived routing, exact adapter resolution, checkpoints, replay, and progression." "Node.js" {
        properties {
          "devrelay.id" "EL-DEVRELAY-CORE"
        }
        e6 = component "Registered WorkBreakdown Preflight" "Generic guard registered on the loaded ProjectWorkBreakdownState artifact contract with its own persisted producer identity." "Registered artifact-contract guard" {
          properties {
            "devrelay.id" "EL-WB-PREFLIGHT"
          }
        }
        e12 = component "Snapshot Builder" "Builds one immutable full WorkBreakdown snapshot and verifies declared context slices." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-SNAPSHOT"
          }
        }
        e13 = component "Graph Mechanics" "Owns canonical DAG mechanics while using pinned Graphology and Graphology-DAG internally." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-GRAPH-MECHANICS"
          }
        }
        e14 = component "OPA Policy Evaluator" "Evaluates a pinned policy bundle over one canonical JSON input and normalizes the decision set." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-OPA"
          }
        }
        e15 = component "WorkDependency Gate" "Owns semantic completeness review, exact approval, and dependency-baseline promotion." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-GATE"
          }
        }
        e16 = component "Traceability Contributor" "Derives forward candidate dependency relationships after candidate validation." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-CONTRIBUTOR"
          }
        }
        e22 = component "Workflow Fact Recorder" "Derives standardized immutable run records from trusted Core transitions and Gate results." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-FACT-RECORDER"
          }
        }
        e23 = component "Integrated Completion Registry" "Stores separately approved verified integration facts without mutating the static dependency DAG." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-COMPLETION-REGISTRY"
          }
        }
        e24 = component "Ready Frontier Resolver" "Derives the current runnable work frontier from the immutable WorkDependencyBaseline and integrated completion facts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-FRONTIER-RESOLVER"
          }
        }
        e37 = component "Contract State Route Guard" "Selects the ContractGeneration operation from exact approved contract state and architecture intent." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-ROUTE-GUARD"
          }
        }
        e38 = component "Pinned Contract Validator Registry" "Runs version-pinned kind-specific format validators independently of generators." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-VALIDATOR-REGISTRY"
          }
        }
        e39 = component "Canonical Contract Differ" "Computes additions, modifications, removals, prior and target digests, and compatibility facts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-CANONICAL-DIFFER"
          }
        }
        e40 = component "Contract Gate" "Owns semantic completeness, compatibility policy, approval, and exact baseline or not-applicable promotion." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-GATE"
          }
        }
        e47 = component "Assignment Input Guard" "Validates exact approved work, dependency, catalog, policy, project, and repository inputs before extension entry." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-INPUT-GUARD"
          }
        }
        e48 = component "Core Eligibility Evaluator" "Computes the exact eligible specialist profiles for each work item from capabilities, tools, grants, and assignment policy before ranking." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-ELIGIBILITY-EVALUATOR"
          }
        }
        e49 = component "Candidate Assembler" "Validates ranker selections against the eligible sets and assembles one complete canonical assignment candidate." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-CANDIDATE-ASSEMBLER"
          }
        }
        e50 = component "Specialist Assignment Gate" "Owns semantic completeness, assignment-policy policy, approval, and exact baseline promotion." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-GATE"
          }
        }
        e57 = component "Execution Input Guard" "Validates exact work, dependency, assignment, repository, project, policy, and retry lineage before effects." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-INPUT-GUARD"
          }
        }
        e58 = component "Runnable Frontier Validator" "Derives the current runnable frontier from the static DAG and approved integrated completion facts." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-FRONTIER-VALIDATOR"
          }
        }
        e59 = component "Execution Binding Validator" "Validates the version-pinned SpecialistProfile-to-executor mapping and exact declared permission demand." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-BINDING-VALIDATOR"
          }
        }
        e60 = component "Execution Result Assembler" "Builds canonical immutable attempt, ChangeSetDraft, and ExecutionEvidenceBundle artifacts from validated executor bytes." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-RESULT-ASSEMBLER"
          }
        }
        e61 = component "Execution Checkpoint Controller" "Persists effect results before progression and replays exact attempts without reinvoking executors." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-CHECKPOINT"
          }
        }
        e67 = component "Verification Input Guard" "Binds one exact WorkItem, ExecutionAttempt, ChangeSetDraft, evidence bundle, policy, baselines, repository base, and candidate workspace." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-INPUT-GUARD"
          }
        }
        e68 = component "Verification Obligation Expander" "Deterministically expands every approved verification-plan check and required-evidence obligation." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-OBLIGATION-EXPANDER"
          }
        }
        e69 = component "Verifier Binding Validator" "Selects and validates configured verifier adapters from approved evidence kinds and policy." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-BINDING-VALIDATOR"
          }
        }
        e70 = component "Evidence Normalizer" "Normalizes checkpointed verifier bytes into canonical subject-bound evidence and explicit obligation dispositions." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-EVIDENCE-NORMALIZER"
          }
        }
        e71 = component "Verification Policy Evaluator" "Evaluates complete normalized evidence against the exact version-pinned VerificationPolicy." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-POLICY-EVALUATOR"
          }
        }
        e72 = component "WorkItemVerification Gate" "Independently validates the exact checkpointed candidate, policy result, evidence closure, and approval bytes." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-GATE"
          }
        }
        e73 = component "Verification Checkpoint Controller" "Persists raw verifier results before canonical evaluation and replays exact inputs without reinvoking adapters." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-CHECKPOINT"
          }
        }
        e79 = component "Integration Input Guard" "Binds one approved WorkItemVerification result, verified change, target snapshot, target ref, expected commit, policy, baselines, and grants." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-INPUT-GUARD"
          }
        }
        e80 = component "Integration Plan Builder" "Builds a deterministic immutable plan for one verified change and one target transition." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-PLAN-BUILDER"
          }
        }
        e81 = component "Target Ref Compare-and-Swap Coordinator" "Owns target-state authority and requires an atomic conditional ref update through the host boundary." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-CAS-COORDINATOR"
          }
        }
        e82 = component "Integration Checkpoint Controller" "Persists prepared plans and native effect receipts and recovers uncertain effects without duplicate mutation." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-CHECKPOINT"
          }
        }
        e83 = component "Integration Result Validator" "Normalizes adapter observations into closed canonical integration outcomes." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-RESULT-VALIDATOR"
          }
        }
        e89 = component "Discovery Route Guard" "Selects discovery only from exact existing-undiscovered project state." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-ROUTER"
          }
        }
        e90 = component "Discovery Input and Privacy Guard" "Binds exact project, repository, policy, adapter-chain, options, and grant inputs." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-INPUT-GUARD"
          }
        }
        e91 = component "Discovery Observation Normalizer" "Normalizes inventory and analyzer observations into provider-neutral current-state findings." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-NORMALIZER"
          }
        }
        e92 = component "Discovery Confidence and Gap Gate" "Evaluates material gaps separately from explicit non-blocking uncertainty." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-GAP-GATE"
          }
        }
        e93 = component "Discovery Checkpoint Controller" "Persists exact inventory and analyzer results before canonical projection." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-CHECKPOINT"
          }
        }
        e101 = component "Adaptive Interview Orchestrator" "Orders typed explore, challenge, clarify, and validate strategies while Core owns breadth-first waves, coverage, contradiction detection, and mandatory closure." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-INTERVIEW"
          }
        }
        e102 = component "Provider Toolchain Manager" "Resolves project-local checksum-pinned provider tools after explicit acquisition approval and never silently upgrades or substitutes them." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-PROVIDER-MANAGER"
          }
        }
        e103 = component "Execution Receipt Recorder" "Canonicalizes immutable local raw execution receipts and digest-bound redacted Git views for bounded provider effects." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-RECEIPT-RECORDER"
          }
        }
        e104 = component "Local Performance Metrics Recorder" "Attaches host-observed cycle, retry, test, cache, change, receipt, token, and tool metrics to ModuleExecutionRecord without inventing unavailable values." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-METRICS"
          }
        }
        e116 = component "DevRelay Public Facade" "Presents eight ordinary lifecycle operations while delegating every authority-bearing decision to existing Core services." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-FACADE"
          }
        }
        e117 = component "Workflow Profile Resolver" "Resolves quick, standard, assurance, or inspect into one immutable explicit policy without bypassing Core validation or applicable Gates." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-PROFILES"
          }
        }
        e118 = component "API Tier Boundary" "Enforces root facade, advanced subpath, compat/v1, and optional-pack import boundaries before any physical package split." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-API-BOUNDARY"
          }
        }
        e119 = component "Prerelease Compatibility Adapter" "Maps displaced prerelease APIs through compat/v1 for one release cycle with explicit deprecation and migration metadata." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-COMPAT"
          }
        }
        e133 = component "Roadmap Gate" "Validates exact candidate bytes, coverage, recommendation, replay, owner approval, and baseline drift before atomic promotion." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-ROADMAP-GATE"
          }
        }
        e134 = component "Roadmap Baseline and Projection Service" "Persists the authoritative structured RoadmapBaseline and deterministically projects concise Roadmap.md bytes." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-BASELINE-PROJECTOR"
          }
        }
        e135 = component "DevRelay Session Bootstrap" "Loads mandatory current orientation context at the start of each fresh DevRelay task in a configured workspace." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-SESSION-BOOTSTRAP"
          }
        }
        e136 = component "Session Context Validator" "Validates required context, digest bindings, task/workspace identity, current baselines, Gate, frontier, blockers, and refresh state." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-CONTEXT-VALIDATOR"
          }
        }
        e137 = component "Roadmap Traceability Contributor" "Derives approved upstream-to-downstream roadmap and session provenance facts from validated canonical artifacts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-TRACE-CONTRIBUTOR"
          }
        }
        e144 = component "ProjectMemory Gate" "Validates exact candidate bytes, conflicts, closure, owner disposition, and baseline drift before promotion." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-GATE"
          }
        }
        e145 = component "Conclusion Coordinator" "Implements the idempotent /conclude transition for main and worker tasks." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-CONCLUDE"
          }
        }
        e146 = component "Current Synopsis Projector" "Renders CurrentSynopsis.md as a concise deterministic full-coverage projection of ProjectMemoryBaseline." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-SYNOPSIS"
          }
        }
        e147 = component "Traceability Context Projector" "Builds a bounded read-only memory context from the approved TraceabilityGraph checkpoint." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-TRACE-PROJECTOR"
          }
        }
        e148 = component "Memory Traceability Contributor" "Derives approved memory lineage and supersession relationships from promoted canonical artifacts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-TRACE-CONTRIBUTOR"
          }
        }
        e156 = component "Environment Operation Router" "Selects establish-environment, prepare-frontier, revalidate-frontier, or remediate-drift from exact project state." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-ROUTER"
          }
        }
        e157 = component "Environment Fingerprint Service" "Derives profile-scoped redacted fingerprints from validated current facts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-FINGERPRINT"
          }
        }
        e158 = component "Environment Effect Checkpoint Controller" "Durably checkpoints preparation effects and replays exact results without repeated mutations." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-CHECKPOINT"
          }
        }
        e159 = component "Environment Verification Gate" "Evaluates exact current evidence and policy and alone authorizes the bound WorkExecution attempt." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-GATE"
          }
        }
        e160 = component "Execution Readiness Binder" "Binds an approved readiness receipt to one ready frontier and execution attempt." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-READINESS-BINDER"
          }
        }
        e161 = component "Environment Traceability Contributor" "Projects approved forward profile, work, readiness, and execution relationships." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-TRACE-CONTRIBUTOR"
          }
        }
        e163 = component "SystemVerification Contract Boundary" "Represents the exact passing SystemVerification result consumed by RP-001 without claiming that the SystemVerification implementation is delivered by this change." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-SYSTEM-VERIFICATION-BOUNDARY"
          }
        }
        e164 = component "BusinessAcceptance Contract Boundary" "Represents the downstream BusinessAcceptance input boundary without claiming that BusinessAcceptance implementation is delivered by this change." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-BUSINESS-ACCEPTANCE-BOUNDARY"
          }
        }
        e169 = component "Release Operation Router" "Selects prepare-candidate, verify-candidate, resume-candidate, or approved-not-applicable from exact state after SystemVerification." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-ROUTER"
          }
        }
        e170 = component "Release Effect Checkpoint Controller" "Durably checkpoints exact prepared candidate outputs before merge or external effect and replays without repeated work." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-CHECKPOINT"
          }
        }
        e171 = component "Stored Candidate Byte Verifier" "Reloads content-addressed candidate bytes and expands the versioned release verification obligations." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-STORED-BYTE-VERIFIER"
          }
        }
        e172 = component "Release Verification Gate" "Evaluates exact candidate, policy, evidence, maturity, and owner intent and alone activates release readiness before BusinessAcceptance." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-GATE"
          }
        }
        e173 = component "Release Readiness Summary Projector" "Projects one compact Desktop summary of candidate identity, artifacts, coverage, blockers, warnings, effects, and evidence links." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-SUMMARY"
          }
        }
        e174 = component "Release Traceability Contributor" "Projects candidate and approved forward release relationships from already validated canonical artifacts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-TRACE-CONTRIBUTOR"
          }
        }
      }
      e2 = container "TraceabilityGraph" "Core-owned sidecar for trusted lifecycle traceability contributions and atomic merge proofs." "Provider-neutral graph contract" {
        properties {
          "devrelay.id" "EL-DEVRELAY-GRAPH"
        }
        e8 = component "WorkBreakdown Traceability Contributor" "Trusted projector of validated candidate work items into limited planning relationships." "Trusted versioned contributor" {
          properties {
            "devrelay.id" "EL-WB-CONTRIBUTOR"
          }
        }
        e9 = component "Approved Baseline Observers" "Replays approved RequirementsBaseline, ArchitectureBaseline, and applicable ContractBaseline graph contributions before WorkBreakdown candidate edges." "Trusted observer contracts" {
          properties {
            "devrelay.id" "EL-WB-OBSERVERS"
          }
        }
        e41 = component "Contract Candidate Traceability Contributor" "Projects validated candidate contract relationships without making them authoritative." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-CANDIDATE-CONTRIBUTOR"
          }
        }
        e42 = component "Approved Contract Baseline Observer" "Projects active contract facts only from an exact ContractGate promotion proof." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-APPROVED-OBSERVER"
          }
        }
        e51 = component "Assignment Candidate Traceability Contributor" "Projects validated candidate assignment relationships without making them authoritative." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-CANDIDATE-CONTRIBUTOR"
          }
        }
        e52 = component "Approved Assignment Baseline Observer" "Projects active assignment facts only from an exact SpecialistAssignmentGate promotion proof." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-APPROVED-CONTRIBUTOR"
          }
        }
        e62 = component "Execution Attempt Traceability Contributor" "Projects attempted-by and produces relationships from validated execution artifacts only." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-TRACEABILITY-CONTRIBUTOR"
          }
        }
        e74 = component "Verification Candidate Traceability Contributor" "Projects candidate verification-attempt relationships from validated canonical artifacts only." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-CANDIDATE-TRACE"
          }
        }
        e75 = component "Approved Verification Traceability Contributor" "Projects approved evidence relationships only after exact Gate approval." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-APPROVED-TRACE"
          }
        }
        e84 = component "Integrated Change Traceability Contributor" "Projects factual integration relationships only from a validated IntegratedChangeRecord." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-TRACEABILITY"
          }
        }
        e94 = component "Current Architecture Traceability Contributor" "Projects validated observational current-state lineage without approved-design claims." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-TRACEABILITY"
          }
        }
        e105 = component "Read-only Trace Query Service" "Answers provenance, coverage, evidence, impact, and orphan questions from approved graph state using compact deterministic paths." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-TRACE-QUERY"
          }
        }
      }
      e3 = container "WorkBreakdown Module" "Converts exact approved scope into bounded, traceable, independently executable and verifiable work-item candidates." "JSON Schema and JavaScript" {
        properties {
          "devrelay.id" "EL-WB-MODULE"
        }
        e4 = component "Context-neutral Upstream Validators" "Composes schema and semantic validators for requirements, project overview, architecture, contract, repository, and capability inputs without reusing ArchitectureDesign operation-specific runtime contracts." "JavaScript validation contracts" {
          properties {
            "devrelay.id" "EL-WB-VALIDATORS"
          }
        }
        e5 = component "Configured Planning Adapter Port" "Provider-neutral port for one bounded work-decomposition capability selected by configuration." "Agent-command bridge" {
          properties {
            "devrelay.id" "EL-WB-ADAPTER-PORT"
          }
        }
        e7 = component "WorkBreakdown Gate" "Derives the authoritative coverage universe, resolves evidence, owns no-work approval, and promotes approved planned work." "Deterministic gate policy" {
          properties {
            "devrelay.id" "EL-WB-GATE"
          }
        }
      }
      e10 = container "Downstream Work Modules" "WorkDependencyAnalysis, SpecialistAssignment, WorkExecution, and Verification own ordering, assignment, execution, and proof." "Future provider-neutral modules" {
        properties {
          "devrelay.id" "EL-WB-DOWNSTREAM"
        }
      }
      e11 = container "WorkDependencyAnalysis" "Coordinates one complete static dependency-analysis candidate without assigning or executing work." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-WDA-MODULE"
        }
        e17 = component "Dependency Proposal Port" "Admits the native structured proposer or an optional configured proposal adapter through one contract." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-PROPOSER-PORT"
          }
        }
        e18 = component "Native Structured Proposer" "Default provider-neutral proposer over the complete snapshot and declared context slices." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-NATIVE-PROPOSER"
          }
        }
        e19 = component "Optional Adapter Bridge" "Task Master and OpenSpec bindings that may propose only the canonical DependencyProposal." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-OPTIONAL-PROPOSERS"
          }
        }
        e20 = component "Spec Kit Consistency Reviewer" "Advisory consistency and coverage reviewer over the normalized proposal." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-WDA-SPECKIT-REVIEWER"
          }
        }
      }
      e21 = container "Lifecycle Reporting" "Cross-cutting operational history and human-readable projection without workflow authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-RUN-REPORTING"
        }
        e25 = component "Run Ledger Store" "Append-only content-addressed store for trusted workflow records and explicitly non-authoritative observations." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-LEDGER"
          }
        }
        e26 = component "Host Observation Ingress" "Admits sourced timing, wait, call, token, cost, retry, and replay observations without workflow authority." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-OBSERVATION-INGRESS"
          }
        }
        e27 = component "Adapter Maturity Resolver" "Resolves evidence-backed adapter binding maturity separately from Core-owned implementations." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-MATURITY-RESOLVER"
          }
        }
        e28 = component "Run Comparability Evaluator" "Allows relative performance claims only for explicitly comparable executions." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-COMPARABILITY"
          }
        }
        e29 = component "Lifecycle Snapshot Projector" "Purely projects the run ledger, graph checkpoint, maturity evidence, and policy results into one canonical snapshot." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-SNAPSHOT-PROJECTOR"
          }
        }
        e30 = component "Report Content Policy" "Applies deterministic allow, omit, and redact dispositions before human-readable projection." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-CONTENT-POLICY"
          }
        }
        e31 = component "Lifecycle Markdown Renderer" "Renders byte-deterministic LifecycleRunReport.md from one validated canonical snapshot." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-MARKDOWN-RENDERER"
          }
        }
        e32 = component "Report Access Port" "Exposes the exact structured snapshot, Markdown report, and linked evidence to IDE and host consumers." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RUN-REPORT-PORT"
          }
        }
      }
      e33 = container "ContractGeneration" "Generates typed machine-readable contract candidates through configured replaceable adapters without owning approval." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-CG-MODULE"
        }
        e34 = component "Contract Generator Port" "Provider-neutral adapter boundary for generating typed contract candidates from exact interface intent." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-GENERATOR-PORT"
          }
        }
        e35 = component "JSON Schema Generator Binding" "V1 live-conformant binding for JSON Schema draft 2020-12 generation." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-JSON-SCHEMA-ADAPTER"
          }
        }
        e36 = component "Optional Contract Adapter Bridge" "Shared bounded port for OpenAPI, AsyncAPI, Protobuf, and future contract generators." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-CG-OPTIONAL-ADAPTERS"
          }
        }
      }
      e43 = container "SpecialistAssignment" "Produces one complete typed assignment candidate by combining Core-approved eligibility sets with configured replaceable ranking, without owning approval." "Provider-neutral DevRelay assignment" {
        properties {
          "devrelay.id" "EL-SA-MODULE"
        }
        e44 = component "Specialist Ranker Port" "Provider-neutral ranker boundary that accepts only Core-computed eligible profile sets for exact work items." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-RANKER-PORT"
          }
        }
        e45 = component "Native Structured Ranker" "V1 deterministic default ranker over Core-supplied eligible profile sets." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-NATIVE-RANKER"
          }
        }
        e46 = component "Optional Ranker Adapter Bridge" "Shared bounded port for optional policy-aware or future ranking implementations." "Provider-neutral DevRelay assignment" {
          properties {
            "devrelay.id" "EL-SA-OPTIONAL-ADAPTERS"
          }
        }
      }
      e53 = container "WorkExecution" "Executes one Core-selected runnable work item per immutable attempt through a provider-neutral executor port." "Provider-neutral DevRelay execution" {
        properties {
          "devrelay.id" "EL-WE-MODULE"
        }
        e54 = component "Executor Port" "Provider-neutral boundary for one exact execution attempt." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-EXECUTOR-PORT"
          }
        }
        e55 = component "Codex Task Executor Adapter" "First dogfood binding that maps one attempt to one user-visible Codex task and preserves its structured handoff." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-CODEX-TASK-ADAPTER"
          }
        }
        e56 = component "A2A Executor Adapter" "Optional binding that performs the same attempt contract through a version-pinned A2A agent endpoint." "Provider-neutral DevRelay execution" {
          properties {
            "devrelay.id" "EL-WE-A2A-EXECUTOR-ADAPTER"
          }
        }
      }
      e63 = container "WorkItemVerification" "Verifies one exact immutable WorkExecution result against approved obligations and prepares a Gate candidate without integration authority." "Provider-neutral DevRelay verification" {
        properties {
          "devrelay.id" "EL-WIV-MODULE"
        }
        e64 = component "Verifier Port" "Provider-neutral boundary for evidence-producing verifier adapters." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-VERIFIER-PORT"
          }
        }
        e65 = component "Test Verifier Adapter" "Runs configured test capabilities and returns subject-bound raw evidence." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-TEST-ADAPTER"
          }
        }
        e66 = component "Review Verifier Adapter" "Runs configured static, security, documentation, or human-review capabilities through the same evidence contract." "Provider-neutral DevRelay verification" {
          properties {
            "devrelay.id" "EL-WIV-REVIEW-ADAPTER"
          }
        }
      }
      e76 = container "ChangeIntegration" "Incorporates one exactly verified work-item change into one configured local Git target without system-verification or business-acceptance authority." "Provider-neutral DevRelay integration" {
        properties {
          "devrelay.id" "EL-CI-MODULE"
        }
        e77 = component "Integration Adapter Port" "Provider-neutral boundary for one bounded repository integration effect." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-INTEGRATION-PORT"
          }
        }
        e78 = component "Local Git Integration Adapter" "V1 adapter that applies one verified change and conditionally updates one configured local Git ref." "Provider-neutral DevRelay integration" {
          properties {
            "devrelay.id" "EL-CI-LOCAL-GIT-ADAPTER"
          }
        }
        e106 = component "Two-phase Evidence Seal Coordinator" "Separates the implementation commit from a later evidence-sealing commit so neither commit embeds its own identity." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-EVIDENCE-SEAL"
          }
        }
      }
      e85 = container "ArchitectureDiscovery" "Conditionally discovers implemented architecture for an existing repository lacking an approved baseline or valid current snapshot." "Provider-neutral DevRelay discovery" {
        properties {
          "devrelay.id" "EL-AD-MODULE"
        }
        e86 = component "Repository Inventory Port" "Provider-neutral boundary for the mandatory deterministic local repository inventory." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-INVENTORY-PORT"
          }
        }
        e87 = component "Native Repository Inventory Adapter" "Live V1 local adapter that inventories tracked or explicitly declared repository inputs deterministically." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-NATIVE-INVENTORY"
          }
        }
        e88 = component "Optional Architecture Analyzer Port" "Bounded contributor port for tools such as dependency-cruiser, SCIP, or future analyzers." "Provider-neutral DevRelay discovery" {
          properties {
            "devrelay.id" "EL-AD-ANALYZER-PORT"
          }
        }
      }
      e95 = container "Release Tooling" "Deterministically materializes and verifies the GitHub source/library release candidate without becoming lifecycle authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-REL-TOOLING"
        }
        e96 = component "Package Export Projector" "Derives the complete fixed and wildcard public-subpath inventory directly from package.json exports." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-REL-EXPORT-PROJECTOR"
          }
        }
        e97 = component "Tarball Materializer" "Builds the exact installable GitHub release tarball from the approved source candidate." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-REL-TARBALL-MATERIALIZER"
          }
        }
        e98 = component "Installed Package Verifier" "Installs the tarball into a clean consumer and exercises every declared public subpath." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-REL-INSTALLED-VERIFIER"
          }
        }
        e99 = component "Release Evidence Assembler" "Assembles exact catalog, checksums, test results, installed-consumer evidence, governance evidence, and dogfood receipts." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-REL-EVIDENCE-ASSEMBLER"
          }
        }
        e100 = component "GitHub Promotion Adapter" "Projects an approved release candidate into GitHub source, protected-main, and release-asset operations enforced by the host." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-REL-GITHUB-PROMOTION"
          }
        }
        e120 = component "Release Evidence Asset Publisher" "Publishes full immutable evidence as checksum-bound GitHub Release assets while Git retains compact summaries, fixtures, manifests, and checksums." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-EVIDENCE-ASSET"
          }
        }
      }
      e107 = container "Live Provider Adapters" "Hosts bounded live specification, architecture-modeling, and decision-recording adapters without owning workflow progression." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-MQ-LIVE-PROVIDERS"
        }
        e108 = component "Specification Provider Adapters" "Executes bounded OpenSpec and Spec Kit operations and evaluates BMAD, GSD, and Superpowers only as typed requirements strategies." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-SPEC-PROVIDERS"
          }
        }
        e109 = component "Architecture Provider Adapters" "Runs current Structurizr validation, inspection, and export plus template-pinned MADR rendering and validation." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-ARCH-PROVIDERS"
          }
        }
      }
      e110 = container "ChatGPT Desktop Skills" "Provides repository-scoped DevRelay operator guidance for Windows Desktop without acquiring Module, Gate, or graph authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-MQ-DESKTOP-SKILLS"
        }
        e111 = component "Repository Skill Bridge" "Maps devrelay-cycle, devrelay-godot-release, devrelay-plugin-conformance, and devrelay-trace-query guidance to released library operations." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-SKILL-BRIDGE"
          }
        }
      }
      e112 = container "Optional Godot Engineering Pack" "Adds Godot-specific inspection, execution, testing, export, screenshots, and receipts without adding a Godot dependency to Generic Core." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-MQ-GODOT-PACK"
        }
        e113 = component "Godot AI MCP Adapter" "Provides capability-granted scene inspection, input simulation, screenshots, execution, and log observations through a bounded MCP adapter." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-GODOT-MCP"
          }
        }
        e114 = component "GdUnit4 Verification Adapter" "Collects structured focused, full, scene, fuzz, flake, soak, JUnit, export, and exported-build smoke evidence." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-GDUNIT4"
          }
        }
        e115 = component "Godot Compatibility Registry" "Publishes only version combinations backed by pinned live conformance and end-to-end evidence." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-MQ-GODOT-COMPAT"
          }
        }
      }
      e121 = container "Windows Local Reference Host" "Provides the durable operator and executor boundary beneath ChatGPT Desktop on Windows." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-SIM-LOCAL-HOST"
        }
        e122 = component "SQLite State Store" "Persists runs, transitions, approvals, checkpoints, graph references, leases, and schema migrations transactionally." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-STATE"
          }
        }
        e123 = component "Content-addressed Artifact Store" "Stores exact immutable artifact bytes by digest and verifies media type, size, provenance, and retrieval identity." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-ARTIFACTS"
          }
        }
        e124 = component "Isolated Worktree Manager" "Creates exact Git worktrees for bounded work items and reconciles their base, candidate, and cleanup state." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-WORKSPACES"
          }
        }
        e125 = component "Capability Grant Enforcer" "Enforces declared filesystem, process, network, and secret grants at the host effect boundary." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-GRANTS"
          }
        }
        e126 = component "Desktop Executor Binding" "Binds one exact ChatGPT Desktop/Codex executor identity and its declared capabilities to an authorized work item." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-EXECUTOR"
          }
        }
        e127 = component "Run Recovery Coordinator" "Reconciles state, artifact, graph, worktree, effect, and Git commit boundaries after interruption without duplicating completed effects." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-RECOVERY"
          }
        }
        e128 = component "Deterministic Operator CLI" "Exposes init, run, resume, status, verify, inspect, and evidence commands with stable machine-readable output and exit codes." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-SIM-HOST-CLI"
          }
        }
        e175 = component "Desktop frontier coordinator" "Consume only Core-derived ready work and enforce versioned concurrency; advance frontiers only from verified integration completion facts. Checkpoint exact dispatch intent before operator handoff; quarantine uncertain effects and reconcile receipts without blind retries. Separate startup-only bootstrap instructions from substantive work; bind own-worktree memory receipts before substantive work and require candidate conclusion or explicit quarantine. Resolve independent adversarial review before merge readiness; escalate ambiguous integration conflicts to the owner." "" {
          properties {
            "devrelay.id" "EL-RUNTIME-ORCHESTRATOR"
          }
        }
        e176 = component "Bounded Desktop task adapter" "Accept exact immutable task plans with project, work, revision, executor, configuration, grants, prompt and idempotency identity. Perform only explicitly granted create, inspect, wait, message or handoff operations on bound tasks; return receipts without verification, Gate or graph authority." "" {
          properties {
            "devrelay.id" "EL-RUNTIME-TASK-ADAPTER"
          }
        }
        e177 = component "Durable worktree ownership" "Lease one isolated Git worktree to one exact attempt and task; validate repository identity and starting revision before dispatch. Reject concurrent substitution and expired ownership; preserve dirty or uncertain work until explicit safe recovery or cleanup disposition." "" {
          properties {
            "devrelay.id" "EL-RUNTIME-WORKTREES"
          }
        }
      }
      e129 = container "RoadmapManagement" "Cross-cutting semantic module for deterministic roadmap review, candidate triage, and reprioritization without construction-stage or scheduling authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-RM-ROADMAP-MANAGEMENT"
        }
        e130 = component "Roadmap Operation Router" "Selects triage-candidate, review-roadmap, or reprioritize from the explicit invocation and current roadmap disposition." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-ROUTER"
          }
        }
        e131 = component "Native Structured Roadmap Proposer" "Produces provider-neutral roadmap proposals, deterministic priority facts, and exactly one disposition recommendation." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-NATIVE-PROPOSER"
          }
        }
        e132 = component "Optional Planning Adapter Bridge" "Normalizes proposals from optional external planning systems without granting them roadmap or workflow authority." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RM-OPTIONAL-ADAPTERS"
          }
        }
      }
      e138 = container "ProjectMemory" "Cross-cutting semantic module for exact project context retrieval and candidate memory updates." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-PM-PROJECT-MEMORY"
        }
        e139 = component "Memory Operation Router" "Selects load-context, propose-update, refresh-context, or conclude-session from explicit state and invocation." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-ROUTER"
          }
        }
        e140 = component "Native Memory Baseline Engine" "Reads exact local baselines and creates canonical candidate deltas." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-NATIVE-ENGINE"
          }
        }
        e141 = component "Memory Provider Port" "Defines bounded retrieval and indexing capabilities for replaceable providers." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-PROVIDER-PORT"
          }
        }
        e142 = component "Mem0 Adapter" "Uses Mem0 for derived local session and module-scoped retrieval/indexing without authoritative storage or graph access." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-MEM0-ADAPTER"
          }
        }
        e143 = component "Memory Context Assembler" "Combines authoritative project memory, recent session context, provider retrieval, and trace projection into one bounded handoff." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-PM-CONTEXT-ASSEMBLER"
          }
        }
      }
      e149 = container "EnvironmentPreparation" "Semantic module that resolves profiles, inventories state, and proposes or performs capability-gated preparation without readiness authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-EP-MODULE"
        }
        e150 = component "Environment Profile Resolver" "Resolves approved host and named project profiles against work and assignment context." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-PROFILE-RESOLVER"
          }
        }
        e151 = component "Environment Inventory Port" "Defines bounded provider-neutral environment observation capabilities." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-INVENTORY-PORT"
          }
        }
        e152 = component "Native Windows Inventory Adapter" "Inventories the controlled Windows Desktop host and project-local toolchain without implying arbitrary target support." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-NATIVE-WINDOWS-INVENTORY"
          }
        }
        e153 = component "Environment Preparation Planner" "Builds one deterministic consolidated plan for all required gaps." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-PREPARATION-PLANNER"
          }
        }
        e154 = component "Environment Capability Adapter Bridge" "Binds optional acquire, configure, service-check, and target-probe adapters by capability rather than product identity." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-CAPABILITY-BRIDGE"
          }
        }
        e155 = component "Environment Evidence Assembler" "Normalizes redacted observation and effect receipts into the candidate preparation result." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-EP-EVIDENCE-ASSEMBLER"
          }
        }
      }
      e162 = container "ReleasePreparation" "Conditional semantic module that binds approved state, materializes one exact source/library candidate, and proposes verification evidence without publication authority." "Provider-neutral DevRelay contract" {
        properties {
          "devrelay.id" "EL-RP-MODULE"
        }
        e165 = component "Release Candidate Identity Resolver" "Resolves exact source, project baselines, version, configuration, toolchain, policy, and environment readiness into one immutable attempt identity." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-IDENTITY"
          }
        }
        e166 = component "Release Materializer Port" "Defines bounded provider-neutral candidate materialization capabilities." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-MATERIALIZER-PORT"
          }
        }
        e167 = component "Native Node and Windows Release Adapter" "Catalogs, packs, hashes, builds the SBOM, and verifies installed-package behavior on the controlled Windows Desktop host." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-NATIVE-WINDOWS"
          }
        }
        e168 = component "Release Evidence Assembler" "Normalizes materialization and verification observations into compact redacted evidence bound to stored candidate bytes." "Provider-neutral DevRelay contract" {
          properties {
            "devrelay.id" "EL-RP-EVIDENCE"
          }
        }
      }
      e178 = container "QualityPolicy cross-cutting Module" "Resolve versioned quality and independent-review obligations from exact approved inputs and bind them to each execution and verification attempt. Return deterministic obligations; existing verification and integration authorities enforce them. No policy adapter can approve its own work." "" {
        properties {
          "devrelay.id" "EL-RUNTIME-QUALITY"
        }
      }
      e179 = container "WorkContinuity cross-cutting Module" "Derive exact work identity from approved intent, revision, policy, assignment and effect inputs; atomically claim attempts before dispatch. Permit join, resume or reuse only after exact checkpoint and evidence validation; retain lineage and route semantic similarity or conflicting evidence to review." "" {
        properties {
          "devrelay.id" "EL-RUNTIME-CONTINUITY"
        }
      }
      e180 = container "ProjectControl cross-cutting Module" "Reconcile exact authoritative baselines, lifecycle checkpoints and current work state into a read-only current-state report. Expose drift and missing evidence without replacing Gate decisions, dependency order or integration authority." "" {
        properties {
          "devrelay.id" "EL-RUNTIME-PROJECT-CONTROL"
        }
      }
      e181 = container "HumanOrchestration cross-cutting Module" "Project lifecycle, task hierarchy, queue, worktrees, memory, tests, reviews, blockers and evidence from exact durable observations. Validate acyclic task topology and create typed intervention requests bound to the view digest and run version; dispatch only to the existing owning authority. Reject stale controls and replay exact receipts without repeating effects; expose routine work through one concise operator interaction." "" {
        properties {
          "devrelay.id" "EL-RUNTIME-HUMAN-CONTROL"
        }
      }
    }
    e1 -> e2 "Submits checkpointed updates from trusted contributors." {
      properties {
        "devrelay.id" "REL-CORE-GRAPH"
      }
    }
    e1 -> e3 "Derives establish-breakdown or decompose-change from loaded trusted project state." {
      properties {
        "devrelay.id" "REL-CORE-WB-ROUTE"
      }
    }
    e6 -> e5 "Allows adapter entry only when exact lineage and drift checks pass." {
      properties {
        "devrelay.id" "REL-PREFLIGHT-ADAPTER"
      }
    }
    e7 -> e10 "Releases only an approved WorkBreakdownBaseline or applied change set." {
      properties {
        "devrelay.id" "REL-GATE-DOWNSTREAM"
      }
    }
    e1 -> e8 "Invokes the trusted contributor only for a validated canonical candidate." {
      properties {
        "devrelay.id" "REL-CORE-CONTRIBUTOR"
      }
    }
    e1 -> e11 "Executes the registered provider-neutral WorkDependencyAnalysis contract." {
      properties {
        "devrelay.id" "REL-CORE-WDA"
      }
    }
    e3 -> e11 "Supplies one exact approved WorkBreakdownBaseline for analysis." {
      properties {
        "devrelay.id" "REL-WB-WDA"
      }
    }
    e11 -> e2 "Submits only trusted checkpointed dependency traceability updates." {
      properties {
        "devrelay.id" "REL-WDA-GRAPH"
      }
    }
    e11 -> e10 "Releases only an approved static dependency DAG to SpecialistAssignment." {
      properties {
        "devrelay.id" "REL-WDA-DOWNSTREAM"
      }
    }
    e12 -> e17 "Provides the complete snapshot and only declared pinned context slices." {
      properties {
        "devrelay.id" "REL-SNAPSHOT-PROPOSER"
      }
    }
    e17 -> e18 "Dispatches to the default native structured proposer." {
      properties {
        "devrelay.id" "REL-PROPOSER-NATIVE"
      }
    }
    e17 -> e19 "Dispatches to the configured optional adapter bridge when selected." {
      properties {
        "devrelay.id" "REL-PROPOSER-OPTIONAL"
      }
    }
    e17 -> e13 "Submits a normalized proposal for Core-owned structural validation." {
      properties {
        "devrelay.id" "REL-PROPOSER-MECHANICS"
      }
    }
    e13 -> e14 "Supplies the canonical graph and mechanical diagnostics for pinned policy evaluation." {
      properties {
        "devrelay.id" "REL-MECHANICS-OPA"
      }
    }
    e17 -> e20 "Requests an advisory cross-artifact consistency review." {
      properties {
        "devrelay.id" "REL-PROPOSER-REVIEWER"
      }
    }
    e13 -> e15 "Supplies canonical graph mechanics and cycle evidence." {
      properties {
        "devrelay.id" "REL-MECHANICS-GATE"
      }
    }
    e14 -> e15 "Supplies normalized pinned policy decisions and raw-result evidence." {
      properties {
        "devrelay.id" "REL-OPA-GATE"
      }
    }
    e20 -> e15 "Supplies bounded advisory findings without approval authority." {
      properties {
        "devrelay.id" "REL-REVIEWER-GATE"
      }
    }
    e15 -> e16 "Supplies a validated exact candidate for deterministic graph projection." {
      properties {
        "devrelay.id" "REL-GATE-CONTRIBUTOR"
      }
    }
    e16 -> e2 "Submits checkpointed forward candidate relationships for atomic merge." {
      properties {
        "devrelay.id" "REL-WDA-CONTRIBUTOR-GRAPH"
      }
    }
    e1 -> e21 "Supplies trusted standardized lifecycle facts without granting reporting progression authority." {
      properties {
        "devrelay.id" "REL-CORE-RUN-REPORTING"
      }
    }
    e2 -> e21 "Supplies one exact TraceabilityGraph checkpoint for read-only report projection." {
      properties {
        "devrelay.id" "REL-GRAPH-RUN-REPORTING"
      }
    }
    e22 -> e25 "Appends trusted content-addressed module, Gate, checkpoint, approval, and progression records." {
      properties {
        "devrelay.id" "REL-RUN-FACTS-LEDGER"
      }
    }
    e26 -> e25 "Appends sourced non-authoritative host observations with explicit availability dispositions." {
      properties {
        "devrelay.id" "REL-RUN-OBSERVATIONS-LEDGER"
      }
    }
    e25 -> e29 "Supplies one exact run lineage and observation set." {
      properties {
        "devrelay.id" "REL-RUN-LEDGER-PROJECTOR"
      }
    }
    e2 -> e29 "Supplies one exact graph snapshot and deterministic query results." {
      properties {
        "devrelay.id" "REL-RUN-GRAPH-PROJECTOR"
      }
    }
    e27 -> e29 "Supplies evidence-backed adapter binding and Core implementation maturity." {
      properties {
        "devrelay.id" "REL-RUN-MATURITY-PROJECTOR"
      }
    }
    e28 -> e29 "Supplies explicit comparable or non-comparable dispositions." {
      properties {
        "devrelay.id" "REL-RUN-COMPARABILITY-PROJECTOR"
      }
    }
    e29 -> e30 "Submits the canonical report field set for deterministic content policy." {
      properties {
        "devrelay.id" "REL-RUN-PROJECTOR-POLICY"
      }
    }
    e30 -> e31 "Supplies an allowed or explicitly redacted canonical snapshot." {
      properties {
        "devrelay.id" "REL-RUN-POLICY-RENDERER"
      }
    }
    e31 -> e32 "Publishes the exact Markdown report and structured snapshot references." {
      properties {
        "devrelay.id" "REL-RUN-RENDERER-PORT"
      }
    }
    e10 -> e23 "Submits only verified integrated-completion facts from ChangeIntegration." {
      properties {
        "devrelay.id" "REL-RUN-INTEGRATION-COMPLETION"
      }
    }
    e23 -> e24 "Supplies the exact separately approved completion fact set." {
      properties {
        "devrelay.id" "REL-RUN-COMPLETION-FRONTIER"
      }
    }
    e11 -> e24 "Supplies the immutable approved WorkDependencyBaseline DAG." {
      properties {
        "devrelay.id" "REL-RUN-DAG-FRONTIER"
      }
    }
    e24 -> e10 "Releases only the currently derived dependency-ready work-item frontier." {
      properties {
        "devrelay.id" "REL-RUN-FRONTIER-DOWNSTREAM"
      }
    }
    e37 -> e34 "Supplies the state-selected operation and exact configured generator binding." {
      properties {
        "devrelay.id" "REL-CG-ROUTE-INVOKE"
      }
    }
    e34 -> e35 "Invokes the declared JSON Schema 2020-12 generator binding." {
      properties {
        "devrelay.id" "REL-CG-JSON-SCHEMA-PORT"
      }
    }
    e34 -> e36 "Invokes one configured optional contract-kind generator through the same semantic port." {
      properties {
        "devrelay.id" "REL-CG-OPTIONAL-PORT"
      }
    }
    e34 -> e38 "Submits canonical draft entries and native bytes for independent format validation." {
      properties {
        "devrelay.id" "REL-CG-PORT-VALIDATOR"
      }
    }
    e38 -> e39 "Supplies only validated normalized entries for exact baseline comparison." {
      properties {
        "devrelay.id" "REL-CG-VALIDATOR-DIFFER"
      }
    }
    e39 -> e40 "Supplies canonical change facts and compatibility evidence for Gate policy." {
      properties {
        "devrelay.id" "REL-CG-DIFFER-GATE"
      }
    }
    e38 -> e40 "Supplies format validation evidence for semantic completeness review." {
      properties {
        "devrelay.id" "REL-CG-VALIDATOR-GATE"
      }
    }
    e34 -> e41 "Supplies the validated candidate result for non-authoritative traceability projection." {
      properties {
        "devrelay.id" "REL-CG-CANDIDATE-TRACE"
      }
    }
    e40 -> e42 "Supplies exact ContractGate promotion proof for active contract projection." {
      properties {
        "devrelay.id" "REL-CG-GATE-APPROVED-TRACE"
      }
    }
    e40 -> e3 "Releases WorkBreakdown only with an approved ContractBaseline or ApprovedNotApplicable disposition." {
      properties {
        "devrelay.id" "REL-CG-GATE-WORK-BREAKDOWN"
      }
    }
    e47 -> e44 "Supplies the state-selected operation and exact configured ranker binding." {
      properties {
        "devrelay.id" "REL-SA-ROUTE-INVOKE"
      }
    }
    e44 -> e45 "Invokes the declared native structured ranking ranker binding." {
      properties {
        "devrelay.id" "REL-SA-NATIVE-RANKER-PORT"
      }
    }
    e44 -> e46 "Invokes one configured optional profile-capability ranker through the same semantic port." {
      properties {
        "devrelay.id" "REL-SA-OPTIONAL-PORT"
      }
    }
    e44 -> e48 "Submits canonical draft entries and native bytes for independent eligibility validation." {
      properties {
        "devrelay.id" "REL-SA-RANKER-ELIGIBILITY"
      }
    }
    e48 -> e49 "Supplies only validated normalized entries for exact baseline comparison." {
      properties {
        "devrelay.id" "REL-SA-ELIGIBILITY-ASSEMBLER"
      }
    }
    e49 -> e50 "Supplies canonical change facts and assignment-policy evidence for Gate policy." {
      properties {
        "devrelay.id" "REL-SA-ASSEMBLER-GATE"
      }
    }
    e48 -> e50 "Supplies eligibility validation evidence for semantic completeness review." {
      properties {
        "devrelay.id" "REL-SA-ELIGIBILITY-GATE"
      }
    }
    e44 -> e51 "Supplies the validated candidate result for non-authoritative traceability projection." {
      properties {
        "devrelay.id" "REL-SA-CANDIDATE-TRACE"
      }
    }
    e50 -> e52 "Supplies exact SpecialistAssignmentGate promotion proof for active assignment projection." {
      properties {
        "devrelay.id" "REL-SA-GATE-APPROVED-TRACE"
      }
    }
    e50 -> e11 "Supplies the approved complete assignment baseline for dependency-ordered WorkExecution frontier calculation." {
      properties {
        "devrelay.id" "REL-SA-GATE-WORK-EXECUTION"
      }
    }
    e57 -> e58 "Requests readiness proof for the exact work item." {
      properties {
        "devrelay.id" "REL-WE-GUARD-FRONTIER"
      }
    }
    e58 -> e59 "Releases only a readiness-approved work item for binding." {
      properties {
        "devrelay.id" "REL-WE-FRONTIER-BINDING"
      }
    }
    e59 -> e54 "Supplies one exact validated execution binding and permission demand." {
      properties {
        "devrelay.id" "REL-WE-BINDING-PORT"
      }
    }
    e54 -> e55 "Invokes one user-visible Codex task through the common executor contract." {
      properties {
        "devrelay.id" "REL-WE-PORT-CODEX"
      }
    }
    e54 -> e56 "Optionally invokes a version-pinned A2A agent through the same contract." {
      properties {
        "devrelay.id" "REL-WE-PORT-A2A"
      }
    }
    e54 -> e61 "Persists exact effect bytes before canonical progression." {
      properties {
        "devrelay.id" "REL-WE-PORT-CHECKPOINT"
      }
    }
    e61 -> e60 "Supplies replay-verified executor bytes for canonical assembly." {
      properties {
        "devrelay.id" "REL-WE-CHECKPOINT-ASSEMBLER"
      }
    }
    e60 -> e62 "Supplies validated attempt and proposed change artifacts for candidate traceability." {
      properties {
        "devrelay.id" "REL-WE-ASSEMBLER-TRACE"
      }
    }
    e67 -> e68 "Releases one exact verified subject for deterministic obligation expansion." {
      properties {
        "devrelay.id" "REL-WIV-GUARD-OBLIGATIONS"
      }
    }
    e68 -> e69 "Supplies the complete obligation set for deterministic verifier selection." {
      properties {
        "devrelay.id" "REL-WIV-OBLIGATIONS-BINDING"
      }
    }
    e69 -> e64 "Supplies exact validated verifier bindings, obligation partitions, and permission demand." {
      properties {
        "devrelay.id" "REL-WIV-BINDING-PORT"
      }
    }
    e64 -> e65 "Invokes configured test evidence capabilities." {
      properties {
        "devrelay.id" "REL-WIV-PORT-TEST"
      }
    }
    e64 -> e66 "Invokes configured review evidence capabilities." {
      properties {
        "devrelay.id" "REL-WIV-PORT-REVIEW"
      }
    }
    e64 -> e73 "Persists exact effect bytes before canonical evaluation." {
      properties {
        "devrelay.id" "REL-WIV-PORT-CHECKPOINT"
      }
    }
    e73 -> e70 "Supplies replay-verified raw results for evidence normalization." {
      properties {
        "devrelay.id" "REL-WIV-CHECKPOINT-NORMALIZER"
      }
    }
    e70 -> e71 "Supplies complete subject-bound evidence and obligation dispositions." {
      properties {
        "devrelay.id" "REL-WIV-NORMALIZER-POLICY"
      }
    }
    e71 -> e72 "Supplies the closed policy disposition and exact candidate." {
      properties {
        "devrelay.id" "REL-WIV-POLICY-GATE"
      }
    }
    e70 -> e74 "Supplies validated attempt and evidence provenance for candidate traceability." {
      properties {
        "devrelay.id" "REL-WIV-NORMALIZER-CANDIDATE-TRACE"
      }
    }
    e72 -> e75 "Supplies exact Gate approval for approved verification evidence projection." {
      properties {
        "devrelay.id" "REL-WIV-GATE-APPROVED-TRACE"
      }
    }
    e79 -> e80 "Releases one exact approved verification subject for deterministic integration planning." {
      properties {
        "devrelay.id" "REL-CI-GUARD-PLAN"
      }
    }
    e80 -> e81 "Supplies the exact target ref, expected commit, policy, and idempotency identity." {
      properties {
        "devrelay.id" "REL-CI-PLAN-CAS"
      }
    }
    e81 -> e77 "Authorizes one bounded conditional integration attempt only when target pre-state matches." {
      properties {
        "devrelay.id" "REL-CI-CAS-PORT"
      }
    }
    e77 -> e78 "Invokes the configured local Git integration capability." {
      properties {
        "devrelay.id" "REL-CI-PORT-GIT"
      }
    }
    e77 -> e82 "Persists exact effect observations before canonical success or failure projection." {
      properties {
        "devrelay.id" "REL-CI-PORT-CHECKPOINT"
      }
    }
    e82 -> e83 "Supplies replay-verified native observations for closed outcome validation." {
      properties {
        "devrelay.id" "REL-CI-CHECKPOINT-VALIDATOR"
      }
    }
    e83 -> e84 "Supplies only a validated factual integrated-change record for atomic graph projection." {
      properties {
        "devrelay.id" "REL-CI-VALIDATOR-TRACE"
      }
    }
    e89 -> e90 "Releases one exact existing-undiscovered project state for discovery input validation." {
      properties {
        "devrelay.id" "REL-AD-ROUTER-GUARD"
      }
    }
    e90 -> e86 "Authorizes the mandatory local inventory over the exact declared repository surface." {
      properties {
        "devrelay.id" "REL-AD-GUARD-INVENTORY"
      }
    }
    e86 -> e87 "Invokes the version-pinned native repository inventory capability." {
      properties {
        "devrelay.id" "REL-AD-INVENTORY-NATIVE"
      }
    }
    e90 -> e88 "Authorizes only configured optional analyzer context slices and grants." {
      properties {
        "devrelay.id" "REL-AD-GUARD-ANALYZER"
      }
    }
    e86 -> e93 "Persists exact mandatory inventory observations before normalization." {
      properties {
        "devrelay.id" "REL-AD-INVENTORY-CHECKPOINT"
      }
    }
    e88 -> e93 "Persists each bounded analyzer result or failure before normalization." {
      properties {
        "devrelay.id" "REL-AD-ANALYZER-CHECKPOINT"
      }
    }
    e93 -> e91 "Supplies replay-verified native observations for canonical current-state normalization." {
      properties {
        "devrelay.id" "REL-AD-CHECKPOINT-NORMALIZER"
      }
    }
    e91 -> e92 "Supplies explicit findings, confidence, contradictions, unknowns, and candidate gaps." {
      properties {
        "devrelay.id" "REL-AD-NORMALIZER-GAP"
      }
    }
    e92 -> e94 "Supplies only a validated non-blocking observational snapshot for traceability projection." {
      properties {
        "devrelay.id" "REL-AD-GAP-TRACE"
      }
    }
    e1 -> e95 "Supplies exact approved lifecycle, source, and acceptance identities without delegating Gate authority." {
      properties {
        "devrelay.id" "REL-CORE-RELEASE-TOOLING"
      }
    }
    e96 -> e97 "Supplies the canonical expanded public export inventory." {
      properties {
        "devrelay.id" "REL-REL-EXPORT-TARBALL"
      }
    }
    e97 -> e98 "Supplies the exact candidate tarball for isolated installation." {
      properties {
        "devrelay.id" "REL-REL-TARBALL-VERIFY"
      }
    }
    e98 -> e99 "Supplies exact Windows and Node installed-consumer results." {
      properties {
        "devrelay.id" "REL-REL-VERIFY-EVIDENCE"
      }
    }
    e99 -> e100 "Supplies the exact accepted release evidence and exclusions." {
      properties {
        "devrelay.id" "REL-REL-EVIDENCE-PROMOTION"
      }
    }
    e101 -> e108 "Invokes only configured typed strategy roles and retains Core-owned closure." {
      properties {
        "devrelay.id" "REL-MQ-INTERVIEW-PROVIDERS"
      }
    }
    e102 -> e108 "Supplies an approved checksum-verified project-local provider binding." {
      properties {
        "devrelay.id" "REL-MQ-PROVIDER-SPEC"
      }
    }
    e102 -> e109 "Supplies an approved checksum-verified architecture tool binding." {
      properties {
        "devrelay.id" "REL-MQ-PROVIDER-ARCH"
      }
    }
    e102 -> e112 "Supplies only approved version-pinned Godot toolchain bindings." {
      properties {
        "devrelay.id" "REL-MQ-PROVIDER-GODOT"
      }
    }
    e107 -> e103 "Streams exact native output, process observations, and artifact identities into immutable receipts." {
      properties {
        "devrelay.id" "REL-MQ-PROVIDERS-RECEIPTS"
      }
    }
    e112 -> e103 "Streams granted input, screenshot, engine, test, export, and smoke evidence." {
      properties {
        "devrelay.id" "REL-MQ-GODOT-RECEIPTS"
      }
    }
    e103 -> e104 "Supplies exact observed durations, sizes, retries, and availability dispositions." {
      properties {
        "devrelay.id" "REL-MQ-RECEIPTS-METRICS"
      }
    }
    e111 -> e1 "Invokes released DevRelay operations through ChatGPT Desktop without hidden policy." {
      properties {
        "devrelay.id" "REL-MQ-DESKTOP-CORE"
      }
    }
    e83 -> e106 "Supplies the verified implementation commit and integration evidence after successful integration." {
      properties {
        "devrelay.id" "REL-MQ-CI-SEAL"
      }
    }
    e106 -> e103 "Records separate implementation and evidence-seal commit identities." {
      properties {
        "devrelay.id" "REL-MQ-SEAL-RECEIPT"
      }
    }
    e114 -> e115 "Contributes live-tested compatibility observations only after verification." {
      properties {
        "devrelay.id" "REL-MQ-GODOT-TEST-COMPAT"
      }
    }
    e116 -> e117 "Resolves one exact profile policy before lifecycle execution." {
      properties {
        "devrelay.id" "REL-SIM-FACADE-PROFILES"
      }
    }
    e116 -> e118 "Exposes only approved root operations and explicit advanced paths." {
      properties {
        "devrelay.id" "REL-SIM-FACADE-API"
      }
    }
    e119 -> e116 "Delegates compatible calls through the canonical facade and records migration diagnostics." {
      properties {
        "devrelay.id" "REL-SIM-COMPAT-FACADE"
      }
    }
    e128 -> e116 "Invokes the same deterministic facade used by installed library consumers." {
      properties {
        "devrelay.id" "REL-SIM-CLI-FACADE"
      }
    }
    e121 -> e1 "Supplies durable stores, grants, workspaces, and the exact executor without acquiring lifecycle authority." {
      properties {
        "devrelay.id" "REL-SIM-HOST-CORE"
      }
    }
    e122 -> e123 "Stores only content-addressed artifact references and validates them on every transition." {
      properties {
        "devrelay.id" "REL-SIM-STATE-ARTIFACTS"
      }
    }
    e125 -> e126 "Enforces exact declared grants for every executor effect." {
      properties {
        "devrelay.id" "REL-SIM-GRANTS-EXECUTOR"
      }
    }
    e124 -> e126 "Provides one revision-bound isolated worktree for the authorized work item." {
      properties {
        "devrelay.id" "REL-SIM-WORKSPACE-EXECUTOR"
      }
    }
    e127 -> e122 "Reconciles durable transaction and lease state after interruption." {
      properties {
        "devrelay.id" "REL-SIM-RECOVERY-STATE"
      }
    }
    e127 -> e123 "Verifies all referenced bytes before resuming or quarantining a run." {
      properties {
        "devrelay.id" "REL-SIM-RECOVERY-ARTIFACTS"
      }
    }
    e120 -> e123 "Packages exact full evidence and publishes a committed checksum manifest and retrieval identity." {
      properties {
        "devrelay.id" "REL-SIM-EVIDENCE-ARTIFACTS"
      }
    }
    e130 -> e131 "Invokes the default native proposer for the selected roadmap operation." {
      properties {
        "devrelay.id" "REL-RM-ROUTER-PROPOSER"
      }
    }
    e130 -> e132 "Invokes an explicitly configured optional proposer adapter when available and approved." {
      properties {
        "devrelay.id" "REL-RM-ROUTER-ADAPTERS"
      }
    }
    e131 -> e133 "Submits a validated proposal and recommendation without promotion authority." {
      properties {
        "devrelay.id" "REL-RM-PROPOSER-GATE"
      }
    }
    e133 -> e134 "Atomically promotes the approved structured baseline and matching Markdown projection." {
      properties {
        "devrelay.id" "REL-RM-GATE-BASELINE"
      }
    }
    e135 -> e136 "Validates the complete fresh-task snapshot before issuing a passing receipt." {
      properties {
        "devrelay.id" "REL-RM-BOOTSTRAP-VALIDATOR"
      }
    }
    e134 -> e135 "Supplies the exact current RoadmapBaseline and projection or RoadmapNotInitialized disposition." {
      properties {
        "devrelay.id" "REL-RM-BASELINE-BOOTSTRAP"
      }
    }
    e133 -> e136 "Marks the prior session snapshot stale after promotion so the next module boundary must refresh it." {
      properties {
        "devrelay.id" "REL-RM-GATE-CONTEXT"
      }
    }
    e133 -> e137 "Supplies only approved baseline changes for deterministic graph contribution." {
      properties {
        "devrelay.id" "REL-RM-GATE-TRACE"
      }
    }
    e139 -> e140 "Invokes deterministic local baseline loading and delta construction." {
      properties {
        "devrelay.id" "REL-PM-ROUTER-NATIVE"
      }
    }
    e139 -> e141 "Invokes a configured bounded provider capability." {
      properties {
        "devrelay.id" "REL-PM-ROUTER-PROVIDER"
      }
    }
    e141 -> e142 "Binds the V1 Mem0 retrieval and indexing adapter." {
      properties {
        "devrelay.id" "REL-PM-PROVIDER-MEM0"
      }
    }
    e140 -> e143 "Supplies authoritative baseline facts and candidate deltas." {
      properties {
        "devrelay.id" "REL-PM-NATIVE-ASSEMBLER"
      }
    }
    e142 -> e143 "Supplies derived cited retrieval results without authority." {
      properties {
        "devrelay.id" "REL-PM-MEM0-ASSEMBLER"
      }
    }
    e147 -> e143 "Supplies a checkpoint-bound read-only lifecycle projection." {
      properties {
        "devrelay.id" "REL-PM-TRACE-ASSEMBLER"
      }
    }
    e143 -> e135 "Makes CurrentSynopsis and exact project memory the first semantic context loaded by configured fresh tasks." {
      properties {
        "devrelay.id" "REL-PM-ASSEMBLER-BOOTSTRAP"
      }
    }
    e145 -> e144 "Submits an explicit candidate delta and user disposition for validation." {
      properties {
        "devrelay.id" "REL-PM-CONCLUDE-GATE"
      }
    }
    e144 -> e146 "Atomically promotes the baseline and matching synopsis projection." {
      properties {
        "devrelay.id" "REL-PM-GATE-SYNOPSIS"
      }
    }
    e144 -> e148 "Supplies only approved canonical memory changes for graph contribution." {
      properties {
        "devrelay.id" "REL-PM-GATE-TRACE"
      }
    }
    e148 -> e147 "Makes the resulting approved graph checkpoint available to later context projections." {
      properties {
        "devrelay.id" "REL-PM-TRACE-CONTRIBUTOR-PROJECTOR"
      }
    }
    e50 -> e156 "Supplies approved assignments and the next dependency frontier for environment routing." {
      properties {
        "devrelay.id" "REL-EP-SA-ROUTER"
      }
    }
    e156 -> e150 "Invokes exact profile resolution for the bound frontier." {
      properties {
        "devrelay.id" "REL-EP-ROUTER-PROFILE"
      }
    }
    e150 -> e151 "Supplies required and optional facts to inventory." {
      properties {
        "devrelay.id" "REL-EP-PROFILE-INVENTORY"
      }
    }
    e151 -> e152 "Uses the V1 native Windows inventory binding." {
      properties {
        "devrelay.id" "REL-EP-INVENTORY-NATIVE"
      }
    }
    e151 -> e153 "Supplies normalized gaps without mutation authority." {
      properties {
        "devrelay.id" "REL-EP-INVENTORY-PLANNER"
      }
    }
    e153 -> e154 "Invokes only approved capability-scoped effects." {
      properties {
        "devrelay.id" "REL-EP-PLANNER-BRIDGE"
      }
    }
    e154 -> e158 "Persists each exact effect result before progression." {
      properties {
        "devrelay.id" "REL-EP-BRIDGE-CHECKPOINT"
      }
    }
    e158 -> e155 "Supplies restart-safe effect receipts and before/after state." {
      properties {
        "devrelay.id" "REL-EP-CHECKPOINT-EVIDENCE"
      }
    }
    e151 -> e155 "Supplies exact raw and normalized observation evidence." {
      properties {
        "devrelay.id" "REL-EP-INVENTORY-EVIDENCE"
      }
    }
    e155 -> e157 "Supplies redacted current facts for deterministic fingerprinting." {
      properties {
        "devrelay.id" "REL-EP-EVIDENCE-FINGERPRINT"
      }
    }
    e157 -> e159 "Supplies current profile-bound fingerprints and drift diagnostics." {
      properties {
        "devrelay.id" "REL-EP-FINGERPRINT-GATE"
      }
    }
    e155 -> e159 "Supplies exact policy evidence and warnings." {
      properties {
        "devrelay.id" "REL-EP-EVIDENCE-GATE"
      }
    }
    e159 -> e160 "Issues an exact ready receipt for one bound frontier and attempt." {
      properties {
        "devrelay.id" "REL-EP-GATE-BINDER"
      }
    }
    e160 -> e57 "Authorizes WorkExecution only after immediate fingerprint revalidation." {
      properties {
        "devrelay.id" "REL-EP-BINDER-WE"
      }
    }
    e159 -> e161 "Supplies approved readiness facts for trusted forward graph contribution." {
      properties {
        "devrelay.id" "REL-EP-GATE-TRACE"
      }
    }
    e163 -> e169 "Supplies the exact passing SystemVerification subject and evidence for conditional release routing." {
      properties {
        "devrelay.id" "REL-RP-SV-ROUTER"
      }
    }
    e159 -> e169 "Supplies an accepted current EnvironmentReadinessReceipt for the release attempt." {
      properties {
        "devrelay.id" "REL-RP-EP-ROUTER"
      }
    }
    e169 -> e165 "Invokes exact candidate identity resolution." {
      properties {
        "devrelay.id" "REL-RP-ROUTER-IDENTITY"
      }
    }
    e165 -> e166 "Supplies the immutable attempt, source, version, configuration, policy, grants, and toolchain binding." {
      properties {
        "devrelay.id" "REL-RP-IDENTITY-MATERIALIZER"
      }
    }
    e166 -> e167 "Uses the native controlled Windows materialization and verification binding." {
      properties {
        "devrelay.id" "REL-RP-MATERIALIZER-NATIVE"
      }
    }
    e166 -> e170 "Persists exact prepared candidate bytes and raw effect results before progression." {
      properties {
        "devrelay.id" "REL-RP-MATERIALIZER-CHECKPOINT"
      }
    }
    e170 -> e168 "Supplies restart-safe candidate, command, effect, and checkpoint receipts." {
      properties {
        "devrelay.id" "REL-RP-CHECKPOINT-EVIDENCE"
      }
    }
    e170 -> e171 "Supplies content-addressed candidate bytes for exact verification." {
      properties {
        "devrelay.id" "REL-RP-CHECKPOINT-BYTES"
      }
    }
    e167 -> e168 "Supplies exact native materialization and verification observations." {
      properties {
        "devrelay.id" "REL-RP-NATIVE-EVIDENCE"
      }
    }
    e171 -> e172 "Supplies obligation-complete verification over exact stored bytes." {
      properties {
        "devrelay.id" "REL-RP-BYTES-GATE"
      }
    }
    e168 -> e172 "Supplies exact preparation, verification, supply-chain, maturity, and policy evidence." {
      properties {
        "devrelay.id" "REL-RP-EVIDENCE-GATE"
      }
    }
    e172 -> e164 "Supplies Gate-owned release readiness to BusinessAcceptance without publication authority." {
      properties {
        "devrelay.id" "REL-RP-GATE-BA"
      }
    }
    e172 -> e173 "Supplies readiness, blockers, warnings, obligations, and exact evidence links." {
      properties {
        "devrelay.id" "REL-RP-GATE-SUMMARY"
      }
    }
    e172 -> e174 "Supplies approved readiness facts for trusted graph contribution." {
      properties {
        "devrelay.id" "REL-RP-GATE-TRACE"
      }
    }
    e121 -> e178 "Uses the bounded QualityPolicy cross-cutting Module interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-QUALITY"
      }
    }
    e121 -> e179 "Uses the bounded WorkContinuity cross-cutting Module interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-CONTINUITY"
      }
    }
    e121 -> e180 "Uses the bounded ProjectControl cross-cutting Module interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-PROJECT-CONTROL"
      }
    }
    e121 -> e181 "Uses the bounded HumanOrchestration cross-cutting Module interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-HUMAN-CONTROL"
      }
    }
    e175 -> e176 "Uses the bounded Bounded Desktop task adapter interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-TASK-ADAPTER"
      }
    }
    e175 -> e177 "Uses the bounded Durable worktree ownership interface." {
      properties {
        "devrelay.id" "REL-RUNTIME-WORKTREES"
      }
    }
  }
  views {
    container e0 "VIEW-WDA-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      autoLayout lr
    }
    component e1 "VIEW-WDA-CORE-COMPONENTS" {
      include e6
      include e12
      include e13
      include e14
      include e15
      include e16
      autoLayout lr
    }
    component e11 "VIEW-WDA-MODULE-COMPONENTS" {
      include e17
      include e18
      include e19
      include e20
      autoLayout lr
    }
    container e0 "VIEW-RUN-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      autoLayout lr
    }
    component e1 "VIEW-RUN-CORE-COMPONENTS" {
      include e23
      include e22
      include e24
      autoLayout lr
    }
    component e21 "VIEW-RUN-REPORTING-COMPONENTS" {
      include e25
      include e26
      include e27
      include e28
      include e29
      include e30
      include e31
      include e32
      autoLayout lr
    }
    container e0 "VIEW-CG-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      autoLayout lr
    }
    component e1 "VIEW-CG-CORE-COMPONENTS" {
      include e37
      include e38
      include e39
      include e40
      autoLayout lr
    }
    component e33 "VIEW-CG-MODULE-COMPONENTS" {
      include e34
      include e35
      include e36
      autoLayout lr
    }
    component e2 "VIEW-CG-TRACEABILITY-COMPONENTS" {
      include e41
      include e42
      autoLayout lr
    }
    container e0 "VIEW-SA-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      autoLayout lr
    }
    component e1 "VIEW-SA-CORE-COMPONENTS" {
      include e47
      include e48
      include e49
      include e50
      autoLayout lr
    }
    component e43 "VIEW-SA-MODULE-COMPONENTS" {
      include e44
      include e45
      include e46
      autoLayout lr
    }
    component e2 "VIEW-SA-TRACEABILITY-COMPONENTS" {
      include e51
      include e52
      autoLayout lr
    }
    container e0 "VIEW-WE-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      autoLayout lr
    }
    component e1 "VIEW-WE-CORE-COMPONENTS" {
      include e57
      include e58
      include e59
      include e60
      include e61
      autoLayout lr
    }
    component e53 "VIEW-WE-MODULE-COMPONENTS" {
      include e54
      include e55
      include e56
      autoLayout lr
    }
    component e2 "VIEW-WE-TRACEABILITY-COMPONENTS" {
      include e62
      autoLayout lr
    }
    container e0 "VIEW-WIV-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      autoLayout lr
    }
    component e1 "VIEW-WIV-CORE-COMPONENTS" {
      include e67
      include e68
      include e69
      include e70
      include e71
      include e72
      include e73
      autoLayout lr
    }
    component e63 "VIEW-WIV-MODULE-COMPONENTS" {
      include e64
      include e65
      include e66
      autoLayout lr
    }
    component e2 "VIEW-WIV-TRACEABILITY-COMPONENTS" {
      include e74
      include e75
      autoLayout lr
    }
    container e0 "VIEW-CI-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      autoLayout lr
    }
    component e1 "VIEW-CI-CORE-COMPONENTS" {
      include e79
      include e80
      include e81
      include e82
      include e83
      autoLayout lr
    }
    component e76 "VIEW-CI-MODULE-COMPONENTS" {
      include e77
      include e78
      autoLayout lr
    }
    component e2 "VIEW-CI-TRACEABILITY-COMPONENTS" {
      include e84
      autoLayout lr
    }
    container e0 "VIEW-AD-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      autoLayout lr
    }
    component e1 "VIEW-AD-CORE-COMPONENTS" {
      include e89
      include e90
      include e91
      include e92
      include e93
      autoLayout lr
    }
    component e85 "VIEW-AD-MODULE-COMPONENTS" {
      include e86
      include e87
      include e88
      autoLayout lr
    }
    component e2 "VIEW-AD-TRACEABILITY-COMPONENTS" {
      include e94
      autoLayout lr
    }
    container e0 "VIEW-REL-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      autoLayout lr
    }
    component e95 "VIEW-REL-COMPONENTS" {
      include e96
      include e97
      include e98
      include e99
      include e100
      autoLayout lr
    }
    container e0 "VIEW-MQ-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      autoLayout lr
    }
    component e1 "VIEW-MQ-CORE-COMPONENTS" {
      include e101
      include e102
      include e103
      include e104
      autoLayout lr
    }
    component e107 "VIEW-MQ-PROVIDER-COMPONENTS" {
      include e108
      include e109
      autoLayout lr
    }
    component e112 "VIEW-MQ-GODOT-COMPONENTS" {
      include e113
      include e114
      include e115
      autoLayout lr
    }
    component e110 "VIEW-MQ-DESKTOP-COMPONENTS" {
      include e111
      autoLayout lr
    }
    container e0 "VIEW-SIM-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      include e121
      autoLayout lr
    }
    component e1 "VIEW-SIM-CORE-COMPONENTS" {
      include e116
      include e117
      include e118
      include e119
      autoLayout lr
    }
    component e121 "VIEW-SIM-HOST-COMPONENTS" {
      include e122
      include e123
      include e124
      include e125
      include e126
      include e127
      include e128
      autoLayout lr
    }
    component e95 "VIEW-SIM-RELEASE-COMPONENTS" {
      include e120
      autoLayout lr
    }
    container e0 "VIEW-RM-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      include e121
      include e129
      autoLayout lr
    }
    component e129 "VIEW-RM-MODULE-COMPONENTS" {
      include e130
      include e131
      include e132
      autoLayout lr
    }
    component e1 "VIEW-RM-CORE-COMPONENTS" {
      include e133
      include e134
      include e135
      include e136
      include e137
      autoLayout lr
    }
    container e0 "VIEW-PM-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      include e121
      include e129
      include e138
      autoLayout lr
    }
    component e138 "VIEW-PM-MODULE-COMPONENTS" {
      include e139
      include e140
      include e141
      include e142
      include e143
      autoLayout lr
    }
    component e1 "VIEW-PM-CORE-COMPONENTS" {
      include e144
      include e145
      include e146
      include e147
      include e148
      autoLayout lr
    }
    container e0 "VIEW-EP-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      include e121
      include e129
      include e138
      include e149
      autoLayout lr
    }
    component e149 "VIEW-EP-MODULE-COMPONENTS" {
      include e150
      include e151
      include e152
      include e153
      include e154
      include e155
      autoLayout lr
    }
    component e1 "VIEW-EP-CORE-COMPONENTS" {
      include e156
      include e157
      include e158
      include e159
      include e160
      include e161
      autoLayout lr
    }
    container e0 "VIEW-RP-CONTAINERS" {
      include e1
      include e2
      include e3
      include e10
      include e11
      include e21
      include e33
      include e43
      include e53
      include e63
      include e76
      include e85
      include e95
      include e107
      include e110
      include e112
      include e121
      include e129
      include e138
      include e149
      include e162
      autoLayout lr
    }
    component e162 "VIEW-RP-MODULE-COMPONENTS" {
      include e165
      include e166
      include e167
      include e168
      autoLayout lr
    }
    component e1 "VIEW-RP-CORE-COMPONENTS" {
      include e163
      include e164
      include e169
      include e170
      include e171
      include e172
      include e173
      include e174
      autoLayout lr
    }
    container e0 "VIEW-RUNTIME-CONTAINER" {
      include e178
      include e179
      include e180
      include e181
      include e121
      autoLayout lr
    }
    component e121 "VIEW-RUNTIME-COMPONENT" {
      include e175
      include e176
      include e177
      autoLayout lr
    }
  }
}
