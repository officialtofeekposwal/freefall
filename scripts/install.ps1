<#
.SYNOPSIS
From a fresh clone to a working Freefall Python brain (and optional Windows client) in one command.

.DESCRIPTION
  scripts/install.ps1            Python brain in .venv (with local-stt on Python 3.12/3.13)
  scripts/install.ps1 -Dev       Also install dev/test dependencies (.[dev])
  scripts/install.ps1 -Voice     Also install live microphone dependency (.[voice])
  scripts/install.ps1 -Client    Also build the Rust Windows client (clients/windows)

Needs Windows 10/11 and Python 3.11+ (or uv, which fetches Python for you).
Installs pinned dependencies only into .venv inside this folder.
#>
[CmdletBinding()]
param(
    [switch]$Dev,
    [switch]$Voice,
    [switch]$Client
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

function Write-Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message"
}

function Test-Python311([string]$Exe, [string[]]$PrefixArgs = @()) {
    try {
        & $Exe @PrefixArgs -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)" 2>$null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

Write-Step "Python brain (.venv)"
$Venv = Join-Path $Root ".venv"
$VenvPython = Join-Path $Venv "Scripts\python.exe"
$Uv = Get-Command uv -ErrorAction SilentlyContinue

if (-not (Test-Path $VenvPython) -or -not (Test-Python311 $VenvPython)) {
    if (Test-Path $Venv) {
        Remove-Item -Recurse -Force $Venv
    }
    if ($Uv) {
        & $Uv.Source venv --quiet --no-python-downloads --python ">=3.12,<3.14" $Venv 2>$null
        if ($LASTEXITCODE -ne 0) {
            & $Uv.Source venv --quiet --python ">=3.11" $Venv
            if ($LASTEXITCODE -ne 0) { throw "uv venv failed" }
        }
    } else {
        $Created = $false
        $PyLauncher = Get-Command py -ErrorAction SilentlyContinue
        if ($PyLauncher) {
            foreach ($Ver in @("-3.13", "-3.12", "-3.11")) {
                if (Test-Python311 $PyLauncher.Source @($Ver)) {
                    & $PyLauncher.Source $Ver -m venv $Venv
                    if ($LASTEXITCODE -eq 0) { $Created = $true; break }
                }
            }
        }
        if (-not $Created) {
            $Py = Get-Command python -ErrorAction SilentlyContinue
            if ($Py -and (Test-Python311 $Py.Source)) {
                & $Py.Source -m venv $Venv
                if ($LASTEXITCODE -eq 0) { $Created = $true }
            }
        }
        if (-not $Created) {
            throw "Python 3.11 or newer is missing. Install uv (https://docs.astral.sh/uv/) or Python 3.11+ from python.org."
        }
    }
}

$PyVersion = & $VenvPython --version 2>&1
Write-Host "    $PyVersion at $Venv"

$Extras = @()
& $VenvPython -c "import sys; sys.exit(0 if (3, 12) <= sys.version_info[:2] < (3, 14) else 1)" 2>$null
if ($LASTEXITCODE -eq 0) {
    $Extras += "local-stt"
}
if ($Dev) { $Extras += "dev" }
if ($Voice) { $Extras += "voice" }

$Target = if ($Extras.Count -gt 0) { "$Root[$($Extras -join ',')]" } else { $Root }

if ($Uv) {
    & $Uv.Source pip install --quiet --python $VenvPython -e $Target
} else {
    & $VenvPython -m pip install --quiet --disable-pip-version-check -e $Target
}
if ($LASTEXITCODE -ne 0) { throw "Failed to install Freefall brain dependencies" }

& $VenvPython -m freefall.cli --version | Out-Null
if ($LASTEXITCODE -ne 0) { throw "The brain did not import; see the pip output above" }
Write-Host "    brain installed (pinned dependencies)"

if ($Client) {
    Write-Step "Windows client (clients/windows)"
    $Cargo = Get-Command cargo -ErrorAction SilentlyContinue
    if (-not $Cargo) {
        throw "cargo is not on PATH. Install Rust (https://rustup.rs/) to build freefall-windows."
    }
    & $Cargo.Source build --locked --release --manifest-path (Join-Path $Root "clients\Cargo.toml") -p freefall-windows
    if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }
    Write-Host "    client built at clients\target\release\freefall-windows.exe"
}

Write-Step "Next steps"
Write-Host "    .venv\Scripts\freefall.exe doctor"
Write-Host "    .venv\Scripts\freefall.exe run --provider fake:demo --decider local --text `"show me a dry run`""
