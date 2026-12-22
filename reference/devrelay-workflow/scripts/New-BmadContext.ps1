# Create a proposed context next to the selected decision files. No models or dispatch.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Story,
    [Parameter(Mandatory)][string[]]$Reference,
    [string[]]$Risk = @(),
    [string[]]$Specialist = @(),
    [string[]]$ExtraCheck = @(),
    [ValidateSet('auto','feature','diagnose','optimize','review')][string]$Workflow = 'auto',
    [string]$LessonFolder,
    [string]$ScaleBudget,
    [string]$OutputPath,
    [string]$Investigation,
    [string]$Challenge,
    [switch]$CompareDesigns
)
$ErrorActionPreference = 'Stop'
$ticket = Get-Item -LiteralPath $Story
if (!$OutputPath) {
    $OutputPath = Join-Path $ticket.DirectoryName ($ticket.BaseName + '.context.json')
}
$path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$parent = Split-Path -Parent $path
function Get-ContextReference([string]$item) {
    $file = Get-Item -LiteralPath $item
    $relative = [IO.Path]::GetRelativePath($parent,$file.FullName)
    if ([IO.Path]::IsPathRooted($relative) -or $relative.StartsWith('..')) {
        throw "The reference must be under the context folder: $item"
    }
    @{ path = $relative.Replace('\','/'); sha256 = (Get-FileHash -LiteralPath $file.FullName).Hash.ToLowerInvariant() }
}
$context = @{
    storyHash = (Get-FileHash -LiteralPath $ticket.FullName).Hash.ToLowerInvariant()
    references = @(foreach ($item in $Reference) { Get-ContextReference $item })
    workflow = $Workflow.ToLowerInvariant()
    risks = $Risk
    specialists = $Specialist
    required = @('reviews','native-tests','contract','regressions') + $ExtraCheck
}
if ($CompareDesigns) { $context.compareDesigns = $true }
if ($Challenge) {
    $context.challenge = Get-ContextReference $Challenge
}
if ($Investigation) {
    $context.investigations = Get-ContextReference $Investigation
}
if ($ScaleBudget) {
    $context.scaleBudget = Get-ContextReference $ScaleBudget
}
if ($LessonFolder) {
    $folder = Get-Item -LiteralPath $LessonFolder
    $relative = [IO.Path]::GetRelativePath($parent,$folder.FullName)
    if (!$folder.PSIsContainer -or [IO.Path]::IsPathRooted($relative) -or $relative.StartsWith('..')) {
        throw 'Select a lesson folder beneath the context directory.'
    }
    $context.lessonFolder = $relative.Replace('\','/')
}
$bytes = [Text.Encoding]::UTF8.GetBytes(($context | ConvertTo-Json -Depth 5))
$stream = [IO.File]::Open($path,[IO.FileMode]::CreateNew)
try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
$path
