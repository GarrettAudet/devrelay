# Case Agent · two-release pilot

**Recommendation — use the Harness² candidate as the starting point for the next Case Coach integration review.** Keep DevRelay’s restart and transaction regression tests. The difference is narrow. A single paired trial supports a candidate decision, with insufficient evidence for a system-wide switch.

See the [architecture outline](../../docs/architecture-and-pilot.md) for the relationship between the two DevRelay implementations and the [tested workflow source](../../reference/devrelay-workflow/).

## Outcome

| Evidence | DevRelay | Harness² |
|---|---:|---:|
| R1 native tests | 7/7 | 6/6 |
| R1 withheld checks | 6/6 | 6/6 |
| R2 native tests including prior tests | 11/11 | 12/12 |
| R2 withheld checks including all 6 R1 checks | 19/19 | 19/19 |
| Generated planner comparisons against a separate reference | 1,000/1,000 | 1,000/1,000 |
| Confirmed escaped contract defects | 0 observed | 0 observed |
| Simulated faults rejected by the authors’ tests | 19/20 | 20/20 |
| Clean controls rejected | 0/1 | 0/1 |
| Additional title versus family fault rejected | No | Yes |

Escapes are distinct reproducible violations in the final delivered code. Test failures after deliberately changing the implementation measure test sensitivity separately. Native test counts include the shared compatibility test. The initial checks were separate from all model tasks. The generated scenarios, mutation probes and paired performance tests supplement that initial protocol. The grader [accepted the control and rejected three broken references](calibration.txt). One clean control gives very little information on false alarm rates.

**Practical result.** With the actual Case Coach table definitions, SQLite row factory and synthetic attempts, the current planner chose a premium Structure exercise over an eligible Math drill at 30 minutes and rejected 12 minutes. Both pilots chose Math in both cases, cited two failures and returned a retest date. In a separate reopen test, disputing the only miss changed the recommendation to a Structure diagnostic. [DevRelay output](results/devrelay/r2/bridge.json) · [Harness² output](results/harness2/r2/bridge.json) · [Restart example](results/harness2/r2/journey.json)

## Architecture and maintenance

Both place transaction ownership with the caller and preserve the prior implementation, baseline tests and learner tests byte for byte in R2. That preservation was required. Both have an additive learner table and can remove the planner without changing storage. A correction replaces an older revision. Before adding dependent tables, review the delete and insert semantics of SQLite REPLACE. Both assume one writer.

* [Harness² planner](apps/harness2/r2/planner.py) keeps gap ranking in _focus and matching in _choose_case. A future case rule has one clear home. [Its learner module](apps/harness2/r2/learner.py) uses a WITHOUT ROWID primary key, groups as it reads and sorts the winners.
* [DevRelay planner](apps/devrelay/r2/planner.py) uses efficient three-answer windows and an explicit count of later passes. Choosing a skill, choosing an activity and explaining both live in one function. [Its learner module](apps/devrelay/r2/learner.py) uses a simple sort then first-match selection. Preserve its combined restart test and unrelated-write rollback coverage.
* The [independent static review](results/blind-result.md) narrowly preferred J. The [random label key](results/review-key.json) maps J to Harness² and K to DevRelay. This was one fresh model review with both codebases and both briefs. It had no test scores or workflow names.

The 20 common fault injections included mistaken eligibility, missing review time and incorrect history. DevRelay alone missed changing the caller’s input during a stale or repeated write. [DevRelay detections](results/devrelay/r2/sensitivity.json) · [Harness² detections](results/harness2/r2/sensitivity.json)

**Extra probe selected after seeing the Harness² reflection.** Replace family identity with the display title. A renamed exercise is then incorrectly marked fresh. Both clean candidates chose the fresh alternative. Only Harness²’s tests detected the change. This is a useful practice to retain, though this probe favors a hypothesis proposed by that workflow and stays outside the 20-fault comparison. [Probe](family_probe.py) · [Reflection](results/harness2/r2/reflection.txt)

## Scale

Median and p95 planner latency in milliseconds, 1,000 choices, 19,000 other learner rows. Each pair used 10 warmups and 100 observations per candidate in alternating order on the same Windows host. Peak Python allocations come from a separate tracemalloc call. They exclude SQLite native memory, setup and existing objects.

| Own answers / distinct families | DevRelay median / p95 | Harness² median / p95 | Peak Python KB, DevRelay / Harness² |
|---|---:|---:|---:|
| 100 / 100 | 1.48 / 1.82 | 1.47 / 1.72 | 60 / 59 |
| 1,000 / 1,000 | 6.65 / 9.30 | 6.72 / 9.66 | 540 / 586 |
| 1,000 / 20 | 5.49 / 8.92 | 5.63 / 10.32 | 500 / 14 |

Latency is close. Both used a single learner-indexed history query. At 1,000 own rows, adding 19,000 other rows left VM work approximately constant at 17,000 steps for DevRelay and 16,000 for Harness². For m rows and g eligible groups, the respective history sort costs are O(m log m) worst case and O(m + g log g) expected after lookup. The memory advantage depends strongly on repeated practice. No concurrent writer, hosted storage, voice or network measurements were made. [Paired measurements](results/paired.json) · [DevRelay SQL](results/devrelay/r2/scale.json) · [Harness² SQL](results/harness2/r2/scale.json)

## Run integrity and failure record

One synthetic component trial per workflow. The [R1 brief](r1/decision.md) and [R2 brief](r2/decision.md) used the same simulated decisions, GPT-6.3-astra medium, Codex CLI 0.178.0 and Python 3.12.14. Each second release inherited its own first release. No default Codex arm, interactive discovery, production acceptance or live data. The source application was left unchanged. The [frozen files](frozen.txt) include the shared seed, protocol, briefs and hidden checks. Workflow overhead and testing budgets differ.

* DevRelay used BMAD Studio 9090d69817c366ccf1fca9394059c38e24ca4c26 with the installed /DevRelay workflow. R1 used an architect, Zeroshot worker and two reviewers and reached owner review. R2 used the short route. Its [read-only reviewer](results/devrelay/r2/focused.txt) reported no code issue but rejected because tests required a writable scratch database. The native gate remains rejected with no sealed R2 candidate. The unchanged worker output passed operator testing in a disposable writable checkout. [Run records](results/devrelay/receipts.json)
* Harness² at 6868817518876de8fd170c6a8354daca273b6191 used the upstream parallel algorithm with k=1, Windows compatibility and the Codex transport. It could adjust Markdown guidance only. It produced four implementations per release and selected agg1 each time. R1's summary write failed on a missing Windows lock shim. Offline restoration reused all answers. Two R2 editor requests timed out during a large clock jump. On resume the alternate cache lacked the R1 harness, so its R1 cache check failed and the adapter prevented any R1 provider rerun. R2 reused the original baseline and exact editor prompts and completed. A separate [offline reconciliation](results/reconciliation.json) replayed both releases from the 16 completed calls, checking request content, guidance and selections against the individual originals. Both selected the same finals with no fallback. R1 produced no retained lesson. R2 proposed a lesson on paired tests. No later release tested transfer. No end-to-end time comparison is reliable.
* The automatic acceptance of a single final candidate in Harness² has a different meaning from DevRelay’s independent readiness gate. Both workflows needed operator intervention. No product merge, learner data migration or automatic adoption of lessons took place.

## Replay

With Python 3.12, run `python -B replay.py` from this directory. It verifies hashes and repeats the tests, fault probes and scale workloads in disposable copies. The separate compatibility results are historical observations. They depend on the private application and are excluded from this replay. Run `python -B family_probe.py` for the separate post hoc probe. The archived Harness² adapter documents the provider settings and requires the original Windows environment. The offline replay uses only the Python standard library.

## Next integration decision

Start with the [Harness² release 2 modules](apps/harness2/r2/README.md) behind a read-only shadow comparison. Map real scored turns to stable evidence IDs, mark assistance and interviewer incidents explicitly, add catalog family IDs and adapt the existing plan UI. Retest currently returns a date. A durable scheduler, real grading, voice integration and proof of better delayed unaided performance remain open. No learner should receive a new plan until the mapping and recovery behavior are reviewed.
