param(
    [string]$Command = "start"
)

$ErrorActionPreference = "Stop"
$WikiDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $WikiDir

$VenvDir = Join-Path $env:LOCALAPPDATA "benchbear\venv"
$VenvPy = Join-Path $VenvDir "Scripts\python.exe"
$VenvMkdocs = Join-Path $VenvDir "Scripts\mkdocs.exe"

function Resolve-Python {
    if (Test-Path $VenvPy) { return $VenvPy }
    foreach ($cmd in @("python", "py")) {
        $found = Get-Command $cmd -ErrorAction SilentlyContinue
        if ($found) { return $found.Source }
    }
    throw "Python 3 not found on PATH. Install Python 3.9+ and re-run."
}

function Ensure-MkDocs {
    if (Get-Command "mkdocs" -ErrorAction SilentlyContinue) { return }
    if (Test-Path $VenvMkdocs) { return }
    $sysPy = Resolve-Python
    Write-Host ":: [BenchBear] Setting up local Python environment at $VenvDir ..."
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $VenvDir) | Out-Null
    & $sysPy -m venv $VenvDir
    & $VenvPy -m pip install --upgrade pip
    & $VenvPy -m pip install mkdocs-material pyyaml
}

function Invoke-BenchBearBin {
    param([string[]]$BinArgs)
    foreach ($cand in @(
        (Join-Path $WikiDir "target\release\benchbear.exe"),
        (Join-Path $WikiDir "benchbear.exe"),
        (Join-Path $WikiDir "bin\benchbear.exe")
    )) {
        if (Test-Path $cand) {
            & $cand --wiki-root $WikiDir @BinArgs
            return
        }
    }
    throw "benchbear.exe not found. Download a release bundle or run 'cargo build --release'."
}

switch ($Command.ToLowerInvariant()) {
    "stop" {
        $py = Resolve-Python
        & $py (Join-Path $WikiDir "wiki_server.py") stop
        Write-Host ":: [BenchBear] Stopped."
    }
    "sync" {
        $py = Resolve-Python
        & $py (Join-Path $WikiDir "wiki_server.py") sync
    }
    "check-update" {
        Invoke-BenchBearBin -BinArgs @("check-update")
    }
    "update" {
        $dirty = git status --porcelain
        if ($dirty) {
            Write-Error ":: [BenchBear] Uncommitted local changes detected. Commit or stash them before updating."
            exit 1
        }
        git fetch --tags origin
        git pull --ff-only
        if (Get-Command "cargo" -ErrorAction SilentlyContinue) {
            cargo build --release
        }
        $py = Resolve-Python
        & $py (Join-Path $WikiDir "wiki_server.py") sync
        Write-Host ":: [BenchBear] Updated! Run .\benchbear.bat to start."
    }
    default {
        Ensure-MkDocs
        $py = Resolve-Python
        Write-Host "============================================================"
        Write-Host "  [OK] Launching BenchBear!"
        Write-Host "  Wiki:      http://benchbear.localhost:8000"
        Write-Host "  Inventory: http://benchbear.localhost:8090"
        Write-Host "  Press Ctrl+C to stop."
        Write-Host "============================================================"
        & $py (Join-Path $WikiDir "wiki_server.py") serve
    }
}
