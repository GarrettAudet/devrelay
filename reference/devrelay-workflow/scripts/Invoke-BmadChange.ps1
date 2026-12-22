# Use from the BMAD Studio root. Preparation validates the graph without starting agents.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Story,
    [Parameter(Mandatory)][string]$Workspace,
    [Parameter(Mandatory)][string]$Context,
    [string]$ApprovedDigest,
    [switch]$Execute
)
$ErrorActionPreference = 'Stop'
$originalPath = $env:Path
$contextPath = (Resolve-Path -LiteralPath $Context).Path
$ticket = Get-Item -LiteralPath $Story
$target = (Resolve-Path -LiteralPath $Workspace).Path
$root = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $root '.tools'
$stable = "$tools\codex-stable\node_modules\@openai\codex-win32-x64\vendor\x86_64-pc-windows-msvc\bin"
$engine = "$tools\zeroshot\node_modules\@the-open-engine-company\zeroshot\bin\native\zeroshot.exe"
Push-Location -LiteralPath $root
try {
    . "$PSScriptRoot\Use-Bmad.ps1"
    $env:Path = "$stable;$tools\mingit\cmd;$env:Path"
    if (-not (Test-Path "$stable\codex.exe") -or -not (Test-Path $engine)) {
        throw "Install the project tools described in integration/README.md first."
    }
    if (-not $ticket.Name.StartsWith('story-') -or $ticket.Extension -ne '.md') {
        throw "Select a BMAD story file."
    }
    $board = $ticket.Directory.FullName
    $result = uv run "_bmad/method/scripts/tickets.py" --project-root $root next $board
    if ($LASTEXITCODE) { throw "BMAD could not read the ticket board." }
    $ready = @(($result | ConvertFrom-Json).ready_to_start | Where-Object {
        $_.file -eq $ticket.Name -and $_.refined -and -not $_.hitl
    })
    if ($ready.Count -ne 1) { throw "This story is not independently ready for implementation." }
    $lint = uv run "_bmad/method/scripts/spec_lint.py" $ticket.FullName
    if ($LASTEXITCODE) { throw "BMAD could not check the specification." }
    $report = $lint | ConvertFrom-Json
    if ($report.files_checked -ne 1 -or $report.findings.Count) { throw "Resolve specification findings before launch. $lint" }

    $gitRoot = git -C $target rev-parse --show-toplevel
    if ($LASTEXITCODE -or (Resolve-Path -LiteralPath $gitRoot).Path -ne $target) { throw "Select a separate Git root." }
    if ($target -eq $root) { throw "Keep application work separate from BMAD Studio." }
    $status = git -C $target status --porcelain
    if ($LASTEXITCODE -or $status) { throw "Use a clean application checkout." }
    $base = git -C $target rev-parse HEAD
    if ($LASTEXITCODE) { throw "Commit the seed first." }

    $prepared = node "$PSScriptRoot\handoff.mjs" prepare $ticket.FullName $contextPath $target $base
    if ($LASTEXITCODE) { throw "Story or context verification failed." }
    $handoff = $prepared | ConvertFrom-Json
    $key = $handoff.approval
    if ($Execute -and $ApprovedDigest -cne $key) { throw "Approval is missing or stale. Inspect a fresh preview." }
    $payload = @{task=$handoff.task} | ConvertTo-Json
    $runtime = "$root\integration\runtime.json"
    $folder = "$tools\handoffs\$key"
    [IO.Directory]::CreateDirectory($folder) | Out-Null
    $inputPath = Join-Path $folder 'input.json'
    $receipt = Join-Path $folder 'receipt.json'
    [IO.File]::WriteAllText($inputPath,$payload)
    [IO.File]::WriteAllText($receipt,$prepared)
    $options = @('run','--controller','contained','--title',$ready[0].title,'--template','software-change',
      '--delivery','none','--input',$inputPath,'--uniform-runtime-config',$runtime,'--cwd',$target)
    $local = $handoff.record.staffing.level -in @('trivial','small')
    if (!$local) {
        $validation = & $engine @options --validate-only
        if ($LASTEXITCODE) { throw "Zeroshot validation failed." }
    }
    if (-not $Execute) {
        [pscustomobject]@{ Approval = $key; Receipt = $receipt; Task = $handoff.task; Workspace = $target
            DesignMethod = $handoff.record.designMethod
            CompareDesigns = [bool]$handoff.record.compareDesigns
            Challenge = $handoff.record.challenge; ScaleBudget = $handoff.record.scaleBudget
            Staffing = $handoff.record.staffing; Workflow = $handoff.record.workflow; Evidence = $handoff.record.required; Lessons = $handoff.record.lessons }
        return
    }

    # CreateNew is atomic. A lost response must never cause an automatic second dispatch.
    $marker = Join-Path $folder 'started.txt'
    if (Test-Path $marker) { throw "Already reserved. Check zeroshot list and status before any retry." }
    $handle = [IO.File]::Open($marker,[IO.FileMode]::CreateNew)
    $handle.Dispose()
    [IO.File]::WriteAllText($marker,[DateTimeOffset]::UtcNow.ToString('o'))
    node "$PSScriptRoot\handoff.mjs" dispatch $folder "$stable\codex.exe" $runtime 2> "$folder\dispatch.log"
    if ($LASTEXITCODE) { throw "Dispatch stopped. Inspect $folder\dispatch.log before resuming." }
    if (!$local) {
        $options[$options.IndexOf('--input')+1] = "$folder\planned-input.json"
        & $engine @options | Tee-Object -FilePath "$folder\events.jsonl"
        if ($LASTEXITCODE) { throw "Run stopped. Inspect the original run before retrying." }
        $snapshot = node "$PSScriptRoot\handoff.mjs" snapshot $target
        if ($LASTEXITCODE) { throw "Candidate could not be inspected. Acceptance blocked." }
        [IO.File]::WriteAllText("$folder\candidate.json",$snapshot)
        $runId = (Get-Content "$folder\events.jsonl" -Tail 1 | ConvertFrom-Json).runId
        if (!$runId) { throw "Missing run ID. Acceptance blocked." }
        $reviews = @(& $engine logs $runId | ForEach-Object {
            $entry = $_ | ConvertFrom-Json
            if ($entry.record.message -like '{"diagnostic"*') {
                $result = $entry.record.message | ConvertFrom-Json
                [pscustomobject]@{runId=$entry.runId; execution=$entry.execution; verdict=$result.signals.verdict}
            }
        })
        if ($LASTEXITCODE -or $reviews.Count -lt 2) { throw "Review evidence unavailable. Inspect the original run." }
        [IO.File]::WriteAllText("$folder\reviews.json",(ConvertTo-Json -InputObject $reviews))
    }
    if ($handoff.record.challenge) {
        node "$PSScriptRoot\handoff.mjs" challenge $folder "$stable\codex.exe" $runtime 2> "$folder\challenge.log"
        if ($LASTEXITCODE) { throw "Challenge incomplete. Inspect the original handoff." }
    }
    Write-Host "Pending independent evidence. Receipt: $receipt"
} finally {
    $env:Path = $originalPath
    Pop-Location
}
