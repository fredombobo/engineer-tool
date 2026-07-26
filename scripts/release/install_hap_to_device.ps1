param(
  [Parameter(Mandatory = $true)]
  [string]$HapPath,

  [string]$Target = "",

  [string]$HdcPath = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-DefaultHdcPath {
  $repoRoot = Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..\..")
  $candidates = @(
    "C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe",
    "C:\Users\13818\Documents\Codex\2026-06-04\d-codex-app\work\ohos-sdk-6.1\sdk\23\toolchains\hdc.exe",
    "C:\Users\13818\HarmonyOS\Sdk\openharmony\9\toolchains\hdc.exe",
    "C:\Users\13818\AppData\Local\Huawei\Sdk\openharmony\9\toolchains\hdc.exe",
    (Join-Path $repoRoot "hdc.exe")
  )

  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return (Resolve-Path -LiteralPath $candidate).Path
    }
  }

  $command = Get-Command hdc -ErrorAction SilentlyContinue
  if ($null -ne $command) {
    return $command.Source
  }

  throw "No hdc executable found. Pass -HdcPath explicitly."
}

function Select-HdcTarget {
  param([string]$ResolvedHdcPath)

  $targetOutput = & $ResolvedHdcPath list targets -v 2>&1
  $lines = @(
    $targetOutput |
      ForEach-Object { $_.ToString().Trim() } |
      Where-Object { $_ -and $_ -ne "[Empty]" }
  )

  if ($lines.Count -eq 0) {
    throw "No hdc target found. Connect a device, run hdc tconn <ip:port>, or pass -Target."
  }

  $connected = @($lines | Where-Object { $_ -match "\bConnected\b" })
  $selected = if ($connected.Count -gt 0) { $connected[0] } else { $lines[0] }
  return (($selected -split "\s+")[0])
}

$resolvedHap = (Resolve-Path -LiteralPath $HapPath).Path

if (-not $HdcPath) {
  $HdcPath = Get-DefaultHdcPath
}

if (-not (Test-Path -LiteralPath $HdcPath -PathType Leaf)) {
  throw "hdc executable not found: $HdcPath"
}

$resolvedHdc = (Resolve-Path -LiteralPath $HdcPath).Path

if (-not $Target) {
  $Target = Select-HdcTarget -ResolvedHdcPath $resolvedHdc
}

Write-Host "Using hdc: $resolvedHdc"
Write-Host "Target: $Target"
Write-Host "HAP: $resolvedHap"

$installOutput = & $resolvedHdc -t $Target install -r $resolvedHap 2>&1
$installOutput | ForEach-Object { $_.ToString() | Write-Output }
$exitCode = $LASTEXITCODE
$joinedOutput = ($installOutput | ForEach-Object { $_.ToString() }) -join "`n"

if ($exitCode -ne 0 -or $joinedOutput -match "(?i)(\berror:|failed to install|install failed|\[fail\]|Failure)") {
  throw "HAP install failed. hdc exit code=$exitCode"
}

Write-Host "HAP install succeeded."
