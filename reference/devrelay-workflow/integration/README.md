# BMAD to Zeroshot on Windows

BMAD Studio is the planning repository. Keep application code in a separate clean Git checkout. Open **BMAD-Studio** in Codex and say:

> Use BMAD to plan my product. Start with Questions, the customer outcome and exclusions. Show me a diagram, the ordered MVP and a verifiable first story. Stop for my decision before implementation.

Once the story is agreed, ask Codex to **validate the approved story for Zeroshot** with the application folder. A standalone story needs a complete interface contract and examples. Keep approved architecture decisions and working rules in short files beside the context manifest. The model receives the story, selected references, route and risk guidance, and relevant approved practices. Review that text for sensitive information. Other Studio conversations and files are excluded from this handoff.

## How a change flows

```text
Questions -> design -> ordered BMAD tickets -> owner confirms scope
    -> tickets.py next + spec_lint.py -> context and risks -> validate-only
    -> explicit Execute -> isolated app checkout
       trivial or small -> Codex worker -> focused review for small
       medium or complex -> planning -> Zeroshot worker
                         -> acceptance + code review in parallel
                         -> repair if required -> repeat review
    -> operator checks evidence and tests -> owner accepts exact change
    -> BMAD walkthrough and optional lessons
```

See [task routing, project lessons and evidence formats](workflows.md) for automatic workflow selection and the required route-specific check.

### Prepare and authorize

At Questions, record applicable risks alongside the approved decisions. Ask which inputs must survive a round trip, what happens after a crash, which providers can fail, and which stored versions must keep working. Pick only the relevant rows. Zeroshot reviewers share one repair loop. The independent operator provides a separate test for each check.

| If the story involves | Use `-Risk` | Required evidence |
| --- | --- | --- |
| Opaque identifiers or text | `opaque-keys` | `identity-roundtrip` preserves identity and text |
| An irreversible effect | `irreversible-action` | `process-loss` confirms recovery after an abrupt stop. `revocation-overlap` verifies a competing withdrawal prevents the action |
| Another service or SDK | `provider-boundary` | `provider-contract` rejects malformed results. `provider-clean-exit` checks process health after failure |
| Work that must scale with load | `-Risk scale-sensitive` and `-ScaleBudget` | [Measured growth and absolute limits](scalability.md) |
| An upgrade to persisted data | `schema-upgrade` | `read-contention` verifies reads during a write reservation |

The operator chooses risks explicitly. Optimization tickets require a [scalability budget](scalability.md) even without a risk flag. [Delivery policy](../scripts/delivery-policy.mjs) adds corresponding checks and role instructions during preview. Every story requires operator review evidence, native tests, contract checks and regression checks. The [staffing level](workflows.md#staffing-and-review) determines additional model reviews. Use `-ExtraCheck` for project-specific checks. The launcher verifies the report. Each application needs its own test commands and thresholds.

### Verify permission changes and provider failures

Use a temporary store and simulated effects. Keep probes separate from the implementation. Test the permission cutoff agreed during Questions. In [the render example](../benchmarks/compute/checks.mjs), an operator pauses a project in a transaction. A separate process starts the action while the writer is outstanding. Commit the pause before the action can reserve credits. Verify the launch is blocked, the provider receives no call and no credits are consumed. This check covers a withdrawal that wins the reservation race, not cancellation after dispatch.

For each provider, inject malformed results in a fresh child process. For Node, run with `--unhandled-rejections=strict` and exercise both fulfilled and rejected Promises nested in a receipt field. Verify the agreed failure response, durable state and exit code zero. A correct response followed by a crash fails. In other runtimes use the analogous asynchronous failure. Attach the observations and exit status to the report. Never silently omit a check when the test driver is missing.

For ordinary work omit specialists. For complex migrations or new recovery semantics, consider a [pinned test design](#planning-library). Include its reviewed handoff as another reference and select the specialist listed in the project lock. Store only approved decisions below the manifest directory. Keep simulated decisions out of real projects.

Use PowerShell 7 from this repository root. The preview runs no model. Executing it spends model usage and edits the application.

```powershell
$story = '.\_bmad-output\backlog\story-example.md'
$app = 'C:\path\to\clean-application'
. .\scripts\Use-Bmad.ps1
$context = .\scripts\New-BmadContext.ps1 -Story $story -Reference '.\_bmad-output\decisions.md' `
    -OutputPath '.\_bmad-output\context.json' -Risk opaque-keys,irreversible-action
# This creates a new file. For a later preview of the same scope, reuse that file.
$preview = .\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context
$preview | Format-List
# Pause here. Ask the owner to authorize this exact preview. Keep their decision on the ticket.
.\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context -Execute -ApprovedDigest $preview.Approval
```

The [adapter](../scripts/Invoke-BmadChange.ps1) checks the selected story's immediate BMAD board for one ready, refined story with no required human implementation step. Confirm external dependencies separately. It requires a clean, committed application root. A graph validation checks the configuration, not the agent's ability to finish. The local execution flow uses a contained controller because a detached process cannot leave this Windows job. No PR, push, remote service or automated acceptance is requested. Model calls still use the signed-in OpenAI account. Keep private data out of prompts and logs.

[Runtime settings](runtime.json) select Codex, workspace-write, disabled web search and no prompts for extra permissions. Automatic Active Memory collection and the postmortem are off. Only save lessons the owner approved. Location, Git seed, task, selected manifest, specialist pins and runtime settings determine the local launch reservation under `.tools/handoffs`. A duplicate launch on that same input stops. A different revision or folder creates a different reservation. This is local protection and does not replace checking current run status.

On an interruption, use the original run ID before considering a retry. For example:

```powershell
$zs = '.\.tools\zeroshot\node_modules\@the-open-engine-company\zeroshot\bin\native\zeroshot.exe'
& $zs list
& $zs status $runId
```

For a short route, inspect the receipt directory directly. For a Zeroshot run, a status read is safe. A resume can repeat the last selected node. Review the checkpoint before resuming. Do not submit a second run to discover whether the first finished. Verify the tests and actual environment state separately. Bring the diff and exact local Git candidate to the owner. Update the ticket after their decision. No automatic deployment or automatic board completion.

### Check the reviewed candidate

The check command also records a project-local [Engineering experience](engineering-memory.md). Review the experience ID or memoryError separately from readiness. A recorded check cannot grant acceptance.

Success leaves a pending candidate in the receipt directory. The independent operator collects evidence outside the application and writes a report next to the evidence. Read `candidate.json` for the exact tree digest. This excerpt shows one row. Include exactly one row per required check in the full report.

```json
{
  "approval": "<preview fingerprint>",
  "tree": "<candidate tree digest>",
  "results": [
    {"id":"reviews","status":"pass","file":"replay.log","sha256":"<digest>"}
  ]
}
```

```powershell
node scripts/handoff.mjs check $preview.Receipt $app C:\reviews\story-1\report.json
if ($LASTEXITCODE) { throw 'Acceptance blocked' }
```

Only `ready-for-owner-review` can advance to a decision. Stop for absent, failed, skipped, duplicate, stale or modified evidence. Ask the owner to accept that tree and link the resulting exact commit in the walkthrough. Recheck after any edit. The tree includes tracked files and unignored new files. Keep necessary deliverables out of ignore rules. Submodules and file links are unsupported. The check verifies integrity and controller success. A trusted operator must still verify the meaning of test results. Neither the preview digest nor the report authenticates the human who supplied it.

### Planning library

[Specialist lock](specialists.lock.json) pins external planning repositories separately from BMAD's installed skills. Use the following commands with local Git on PATH.

```powershell
. .\scripts\Use-Bmad.ps1
$env:Path = "$PWD\.tools\mingit\cmd;$env:Path"
node scripts/specialists.mjs restore
node scripts/specialists.mjs verify
node scripts/specialists.mjs export test-design C:\work\new-planning-folder
```

Restore fetches missing commits only. Export creates a new folder and copies the selected skill and knowledge from the verified cache. Keep this outside the application. Give that planning workspace only the public story, source and project config. For the TEA pilot use [the planning instructions](../benchmarks/provider-window/planning/prompt.md). Review the resulting handoff and bind its hash in the context manifest. Zeroshot gets the handoff, without a second test repair loop.

To add a source, review its license, scripts, network behavior, dependencies and instructions. Give it a new key, HTTPS GitHub origin, full commit, version label and required files inside its skill folders. Restore and inspect it in isolation. The commit is authoritative. To update all selected specialists together, create a complete proposed lock with the same keys and origins, then run `node scripts/specialists.mjs stage proposed-lock.json`. This verifies every proposed commit before writing a separate `.candidate` file. Compare and promote it on a branch, regenerate the affected plans, rerun controls and review one Git change. Revert that Git change to roll back. Other projects and the BMAD core installation are unaffected.

## Local dependencies

This installation uses a project-local npm 11.6.2, uv 0.14.0, and bundled Node 24.19.0 and Python 3.12.14. The pinned executables below live in ignored `.tools` and are selected for this workflow only. A fresh clone needs these tools provisioned separately.

| Folder under .tools | Dependency |
| --- | --- |
| mingit | [MinGit 2.56.1.2 Windows x64](https://github.com/git-for-windows/git/releases/tag/v2.56.1.windows.2), verified release SHA-256 `e9a9cad9be796c049d2bf709aadb728d85615011675b8e0c67548bda66f30d28` |
| codex-stable | npm package `@openai/codex@0.178.0` including the Windows x64 executable |
| zeroshot | npm package `@the-open-engine-company/zeroshot@18.3.3` with native installer, global skill installation disabled |

No changes to Desktop Codex, its global CLI or DevRelay are required. Zeroshot rejected the Desktop preview version in this pilot. See [the upstream first-run workflow](https://github.com/the-open-engine/zeroshot/blob/v18.3.3/docs/getting-started/first-run.md), [Active Memory controls](https://github.com/the-open-engine/zeroshot/blob/v18.3.3/docs/guides/active-memory.md) and [the measured pilot](../benchmarks/follow-up/README.md).
