# ============================================================
# Generate-All.ps1 — Barick Officer (Staff) App
# Runs all Maishell feature generators in dependency order.
# ============================================================

param(
    [string]$ManifestPath = (Join-Path $PSScriptRoot "Maishell.manifest.json"),
    [string]$ProjectRoot = (Get-Location).Path,
    [switch]$DryRun,
    [switch]$Force,
    [switch]$StopOnError
)

Set-StrictMode -Version Latest
$ErrorActionPreference = if ($StopOnError) { "Stop" } else { "Continue" }

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Barick Officer (Staff) App - Feature Generation" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $ManifestPath)) {
    Write-Host "[ERROR] Manifest not found: $ManifestPath" -ForegroundColor Red
    exit 1
}

$manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
$features = $manifest.features
$total = $features.Count
$success = 0
$failed = 0

Write-Host "Found $total features to generate."
Write-Host ""

foreach ($i in 0..($total - 1)) {
    $entry = $features[$i]
    $configPath = Join-Path $PSScriptRoot $entry.config
    $comment = $entry._comment

    Write-Host "[$($i+1)/$total] $comment" -ForegroundColor Yellow

    if (-not (Test-Path $configPath)) {
        Write-Host "  [SKIP] Config not found: $configPath" -ForegroundColor DarkYellow
        $failed++
        continue
    }

    $levelMatch = [regex]::Match($entry.config, 'level_(\d+)')
    if (-not $levelMatch.Success) {
        Write-Host "  [SKIP] Cannot determine level from path" -ForegroundColor DarkYellow
        $failed++
        continue
    }
    $level = $levelMatch.Groups[1].Value
    $generatorScript = Join-Path $PSScriptRoot "Maishell\level_$level\Generate-Level$level.ps1"

    if (-not (Test-Path $generatorScript)) {
        Write-Host "  [SKIP] Generator not found: $generatorScript" -ForegroundColor DarkYellow
        $failed++
        continue
    }

    $args = @{ ConfigPath = $configPath; ProjectRoot = $ProjectRoot }
    if ($DryRun) { $args["DryRun"] = $true }
    if ($Force) { $args["Force"] = $true }

    try {
        & $generatorScript @args
        $success++
        Write-Host "  [OK]" -ForegroundColor Green
    } catch {
        $failed++
        Write-Host "  [FAIL] $($_.Exception.Message)" -ForegroundColor Red
        if ($StopOnError) { exit 1 }
    }

    Write-Host ""
}

$resultColor = if ($failed -gt 0) { "Yellow" } else { "Green" }

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Results: $success OK, $failed failed, $total total" -ForegroundColor $resultColor
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
