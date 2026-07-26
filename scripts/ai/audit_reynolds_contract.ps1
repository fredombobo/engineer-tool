$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\reynolds_number\ReynoldsNumber.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ReynoldsNumberPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\reynolds_number\ReynoldsNumber.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Reynolds contract missing ${name}: $needle" } }
Assert-Contains $domain 'input.density * input.velocity * input.diameter / input.viscosity' 'dynamic-viscosity equation'
Assert-Contains $domain 'input.velocity * input.diameter / (input.kinematicViscosity as number)' 'kinematic-viscosity equation'
Assert-Contains $domain "if (re < 2300)" 'laminar threshold'
Assert-Contains $domain "if (re < 4000)" 'turbulent threshold'
Assert-Contains $domain "code: 'LOW_TURBULENT'" 'low turbulent warning'
Assert-Contains $domain "code: 'VERY_HIGH_RE'" 'very high warning'
Assert-Contains $page 'viscosityBasisIndex' 'viscosity basis control'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('reynolds-number')" 'favorite action'
Assert-Contains $tests 'calculates the same Reynolds number from kinematic viscosity' 'kinematic regression'
Assert-Contains $tests 'classifies exact regime boundaries consistently' 'threshold regression'
Assert-Contains $tests 'emits low-turbulent and very-high Reynolds warnings' 'warning regression'
Assert-Contains $tests 'rejects invalid kinematic viscosity without requiring density' 'kinematic validation regression'
Write-Output 'Reynolds contract audit passed: dynamic/kinematic equations, thresholds, warnings, decimal UI, state reset, actions, and regressions present'
