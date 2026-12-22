# Dot-source in the same PowerShell command as a BMAD helper. No profile changes.
$projectRoot = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $projectRoot '.tools'
$runtime = Join-Path $env:USERPROFILE '.cache\codex-runtimes\codex-primary-runtime\dependencies'
$python = Join-Path $runtime 'python\python.exe'
$uvBin = Join-Path $tools 'uv\bin'
if (Test-Path -LiteralPath "$uvBin\uv.exe") {
    $env:Path = "$uvBin;$env:Path"
}
if (Test-Path -LiteralPath $python) {
    $env:UV_PYTHON = $python
    $env:Path = "$runtime\python;$runtime\node\bin;$env:Path"
}
if (Test-Path -LiteralPath "$tools\bin\npm.cmd") {
    $env:Path = "$tools\bin;$env:Path"
}
if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    throw 'uv is missing. Follow the local setup instructions in README.md.'
}
$env:UV_CACHE_DIR = "$tools\uv-cache"
$env:UV_PYTHON_DOWNLOADS = 'never'
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
$env:UV_NO_PROGRESS = '1'
