# ADR-RUNTIME-UNCERTAINTY: Recover expired or uncertain work through exact checkpoints, never blind replay

Status: proposed; not Gate-approved.

## Context

A saved host test lost its lease across a long scheduling gap. Dispatch and integration can likewise finish externally without returning a recorded response. Neither uncertainty nor expired ownership can safely imply completion or permit repeated effects.

## Decision drivers

- No duplicate effects
- No false completion
- Restart-safe ownership

## Options considered

### Fail closed and reconcile exact durable evidence

- Benefit: Preserves ownership and effect identity
- Benefit: Separates safe preparation replay from uncertain effects
- Cost: Some interruptions require operator reconciliation

### Extend stale leases and retry every failed operation

- Benefit: Appears to recover automatically
- Cost: Can duplicate tasks or integration
- Cost: Can overwrite successor ownership

## Proposed decision

An expired owner must stop. A new owner reconstructs durable state and establishes whether an effect happened before deciding to retry, resume or quarantine.

## Consequences

- Interrupted work remains auditable without granting stale authority.
- Recovery requires phase-specific tests and explicit uncertainty handling.

## Required confirmation

Pending: injected-clock queue recovery, successor-owner rejection, lost dispatch response, interrupted integration and fresh-task recovery tests.

## Requirement links

- NFR-DO-RELIABILITY-001
- NFR-QC-RECOVERY-001
- CON-QC-EXACT-REUSE-001
