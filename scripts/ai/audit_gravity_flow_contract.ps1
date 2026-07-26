$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\gravity_flow\GravityFlow.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\GravityFlowPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\gravity_flow\GravityFlow.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Gravity flow contract missing ${name}: $needle" } }
Assert-Contains $domain 'stateForVelocity' 'hydraulic state equation'
Assert-Contains $domain 'input.localK' 'local loss input'
Assert-Contains $domain 'for (let index = 0; index < 80; index++)' 'bounded bisection'
Assert-Contains $domain 'Math.abs(residual) / input.head < 1e-6' 'convergence criterion'
Assert-Contains $domain '缺少重力流物性网格点' 'strict property grid'
Assert-Contains $domain "code: 'NO_LOCAL_LOSS'" 'zero-local-loss warning'
Assert-Contains $domain "code: 'LOCAL_LOSS_DOMINANT'" 'local-loss warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('gravity-flow')" 'favorite action'
Assert-Contains $tests 'calculates water gravity flow with local loss' 'water regression'
Assert-Contains $tests 'shows local K reduces gravity flow' 'local-loss regression'
Assert-Contains $tests 'interpolates solution properties and converges' 'solution interpolation regression'
Assert-Contains $tests 'warns when local loss dominates available head' 'dominance regression'
Assert-Contains $tests 'validates concentration range for acid data' 'property range regression'
Write-Output 'gravity flow contract audit passed: energy equation, local K, interpolation grid, convergence, decimal UI, warnings, actions, and regressions present'
