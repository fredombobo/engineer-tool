$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\horizontal_tank\HorizontalTankData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\horizontal_tank\HorizontalTank.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\HorizontalTankPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\horizontal_tank\HorizontalTank.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Horizontal-tank contract missing ${name}: $needle" }
}

Assert-Contains $data 'GB/T 25198-2023' 'current head standard'
Assert-Contains $data "headType === 'dished' ? 'partial' : 'verified'" 'dynamic source status'
Assert-Contains $domain 'radius * radius * Math.acos' 'circular segment equation'
Assert-Contains $domain '0.5 + 0.75 * normalizedLevel - 0.25 * Math.pow(normalizedLevel, 3)' 'half-ellipsoid analytic fill fraction'
Assert-Contains $domain 'fullHeadVolume(headType, radius, depth) * ellipsoidalHeadFillFraction' 'head partial volume integration'
Assert-Contains $domain "code: 'DISHED_HEAD_APPROXIMATION'" 'dished approximation warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'AppColors.brand' 'theme-aware head selector'
Assert-Contains $page "toggleFavorite('horizontal-tank')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'analytic half-ellipsoid integration at quarter diameter' 'quarter-level regression'
Assert-Contains $tests 'complementary liquid volumes' 'volume symmetry regression'
Assert-Contains $tests 'dished heads explicitly approximate and source-partial' 'dished source regression'

Write-Output 'horizontal-tank contract audit passed: current standard, circular segment, analytic ellipsoidal-head fill, partial dished approximation, decimal UI, state/actions, and regressions present'
