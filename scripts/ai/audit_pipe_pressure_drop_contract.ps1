$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_pressure_drop\PipePressureDrop.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipePressureDropPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_pressure_drop\PipePressureDrop.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Pipe pressure drop contract missing ${name}: $needle" } }
Assert-Contains $domain 'frictionFactor = 64 / reynolds' 'laminar factor'
Assert-Contains $domain 'solveColebrook' 'turbulent factor'
Assert-Contains $domain 'frictionFactor * (input.length / diameterM) * dynamicPressure / 1000' 'Darcy-Weisbach pressure loss'
Assert-Contains $domain 'input.kSum * dynamicPressure / 1000' 'local loss'
Assert-Contains $domain 'input.density * GRAVITY * input.elevationChange / 1000' 'elevation pressure'
Assert-Contains $domain "code: 'TRANSITIONAL_FLOW'" 'transition warning'
Assert-Contains $domain "code: 'NET_PRESSURE_GAIN'" 'descending-line warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('pipe-pressure-drop')" 'favorite action'
Assert-Contains $tests 'calculates Darcy-Weisbach pressure drop for water' 'base regression'
Assert-Contains $tests 'adds local and elevation pressure drop' 'component regression'
Assert-Contains $tests 'uses laminar friction factor' 'laminar regression'
Assert-Contains $tests 'warns for transitional flow' 'transition regression'
Assert-Contains $tests 'reports net pressure gain for a descending line' 'pressure gain regression'
Write-Output 'pipe pressure drop contract audit passed: Darcy/Colebrook, components, decimal UI, state reset, warnings, actions, and regressions present'
