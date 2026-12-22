# Local validation record — 2026-09-18

Status: Windows executable built; 10 automated checks passed; native source
reviews completed; a fresh native handoff smoke check reached `succeeded`.

This record concerns the experimental bridge tool only. No DevRelay product
baseline, lifecycle Gate, release or business acceptance is promoted.

## Exact build

- Zeroshot v10.3.0 source commit: `054ad3fd6c763b98d12f5b2e90830b97116561ad`.
- Upstream code is an unchanged Cargo dependency, pinned again in `Cargo.lock`.
- Rust: `1.98.1 (48a229cea 2026-09-01)`, `x86_64-pc-windows-gnu`.
- Portable compiler: w64devkit 2.10.0 / GCC 16.2.0.
- Compiler archive SHA-256: `18d0a4c71a166f8401ab6305781bec5882b40b5e06ba9807c61cb5f3b3c6325e`.
- Binary SHA-256: `a57a5114848bdbf724376a3c39e17d03e390efcd538eb5191db9ce0c94c2f969`.
- Executable: `.devrelay/zeroshot-build-20260918/target/debug/devrelay-zeroshot-desktop.exe`.
- Build logs: `.devrelay/zeroshot-build-20260918/bridge-build-self-contained.log`.
- Toolchain files are project-local; system PATH and Windows features were not changed.

## Automated evidence

`bridge-tests.log` in the setup directory records **10 passed, 0 failed**:
five broker tests and five tests against the compiled upstream engine. The
engine responses in these tests are explicitly simulated. Native-agent
evidence is recorded separately below.

The source was copied from the isolated `codex/modular-zeroshot` worktree to
`tools/zeroshot-desktop-bridge`; all 11 copied files matched by SHA-256. The
broker tests then passed 5/5 against the main checkout's actual imports.
`ZEROSHOT-LICENSE` preserves the upstream MIT license for the exported graph.

## Native diagnostic run

Source-review run: `desktop-bridge-smoke-v2-20260918`.
Queue: `.devrelay/zeroshot-build-20260918/live-smoke-v2`.
Exact diagnostic source manifest: `bridge-source-snapshot.json` in the setup
directory. It binds the original 164-file candidate snapshot plus the bridge
sources. The initial, unused `live-smoke` queue was stopped before native
dispatch so the final configuration could bind this complete bridge manifest.

| Request | Upstream node | Native task | Bootstrap receipt |
| --- | --- | --- | --- |
| 1 | worker | `/root/zeroshot_smoke_worker` | `DPMBR-8241D13EFC993348` |
| 2 | acceptance | `/root/zeroshot_acceptance_review` | `DPMBR-4E924CE58476437F` |
| 3 | code | `/root/zeroshot_code_review` | `DPMBR-16E1DA6BA38503AA` |

Both independent source reviewers returned `accepted`, but their finals arrived
after the 1,800-second execution deadline. The broker rejected the late result;
neither verdict was substituted into a later request. The engine's bounded
verifier retries produced requests 4 and 5, which were never dispatched to
native agents. Reconciliation ended this graph with `failed/review_failed`.
This is retained failure evidence, not a successful graph-run claim.

The fresh run `desktop-bridge-handoff-20260918` uses a smaller read-only task
(independently validate the exact configuration) and a configuration-bound
7,200-second per-node limit. Its queue is `live-handoff` in the same setup
directory. It completed with three actual native executions and terminal
`succeeded`, cursor `v2:8`. Both reviewers independently ran the exact built
executable's read-only configuration validation and returned `accepted`.
Reopening the same completed run returned its saved result with **zero new
dispatches**, preserving the exact three requests. This checks actual native
handoffs; it does not replace the separate source-review evidence above.

| Request | Node | Native task | Bootstrap receipt |
| --- | --- | --- | --- |
| 1 | worker | `/root/zeroshot_handoff_worker` | `DPMBR-D81BE72051A99956` |
| 2 | acceptance | `/root/zeroshot_handoff_acceptance` | `DPMBR-0356D88E3FDF46CA` |
| 3 | code | `/root/zeroshot_handoff_code` | `DPMBR-C4001D0430279EDA` |

The successful terminal export SHA-256 is
`8356cd1cc8312396eb0a0d5654694c7174957c205d8d43a81b207c19cd081057`.
An independent read-only SQLite query confirmed the export equals the stored
snapshot and final terminal event: eight events, three executions, succeeded.
The exact native finals, bound receipts, plans, request/response files and SQLite
ledger remain in the queue. `live-handoff-evidence.json` retains the live
execution and replay observations. The test-log SHA-256 is
`050d15398629c63fd935cd59130686fd6e081abe499c1ff8af6c0921318aa7f5`.

All six native tasks concluded and returned candidate-only observations to the
parent. No native task remains outstanding. The earlier unused queue was also
reconciled to `failed/runtime_lost` without native dispatch.

All native plans bind their exact bootstrap receipts and memory-context digests.
The parent reserves each request before creating its native task and preserves
the actual native tool receipt and final text. The workers are read-only
diagnostics of this tool, not product implementation workers.

Shared approved memory orientation (bootstrap outcome `pass`):

- Baseline: `PMB-MUC-7A172C974C0158E7`.
- Baseline digest: `sha256:47eddea9836521b0b1557782740121feab15d5fbc9ad6556654172b0334a57e4`.
- Synopsis digest: `sha256:4d1ec4b933d0736cb2d7ad568816788d50bcbc5dd018e7a95cce51fd83e6caab`.
- Graph-checkpoint digest: `sha256:1207f84ad9e7ea077f59f4a4d8731c31feb0b9e0ee8c22a75a02600e7d8dccee`.
- Prior session: concluded. Conclusions from this diagnostic are candidate-only.

The existing requirements/overview files were checked unchanged:

- Requirements SHA-256: `bc30f849481c962c66e33ced6791f37e227e949744e54ca42164fcb4df518284`.
- Overview SHA-256: `071ba150c1c1c760cc88839f1d84f3b829e49f9ece1b96557a7f7f023a72004d`.

## Remaining product work

This tool does not complete the preset/module configuration product, the
Meta-Harness optimizer, lifecycle reconciliation, installed plug-in distribution
or production acceptance. See the product-direction intake for that scope.
