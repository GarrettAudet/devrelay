# ADR-RUNTIME-OWNERSHIP: Compose Desktop orchestration around existing lifecycle authorities

Status: proposed; not Gate-approved.

## Context

The current runtime candidates combine scheduling, quality, continuity and operator controls. Their ownership must be explicit without adding another progression authority or requiring manual worktree bookkeeping.

## Decision drivers

- Simple operator experience
- Deterministic progression
- Independent verification
- Replaceable bounded integrations

## Options considered

### Bounded coordinator and independently owned cross-cutting Modules

- Benefit: Preserves existing Gates and provider-neutral boundaries
- Benefit: Allows independent work without shared authority
- Cost: Requires explicit handoffs and composition tests

### One host handler owns planning, execution and approval

- Benefit: Fewer immediate integration points
- Cost: Conflates approval and implementation
- Cost: Makes state and failures harder to understand

## Proposed decision

Keep orchestration understandable through explicit small operations while preserving distinct readiness, verification, integration, memory and Gate ownership.

## Consequences

- Agents can work in parallel within exact ownership boundaries.
- Every boundary needs versioned inputs and composed evidence.

## Required confirmation

Pending: declared chain execution, Gate review, independent authority tests and real installed Desktop end-to-end evidence.

## Requirement links

- CON-DO-CROSS-CUTTING-001
- CON-HO-NO-STAGE-001
- CON-QC-NO-STAGE-001
- NFR-QC-MODULARITY-001
