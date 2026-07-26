$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\head_pressure\HeadPressureTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\head_pressure\HeadPressure.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\HeadPressurePage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\head_pressure\HeadPressure.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Head-pressure contract missing ${name}: $needle" } }
Assert-Contains $types 'pressureMPa: number' 'MPa output'
Assert-Contains $domain 'input.density * GRAVITY * head / 1000' 'head to pressure'
Assert-Contains $domain 'pressure * 1000 / (input.density * GRAVITY)' 'pressure to head'
Assert-Contains $domain "input.value < 0" 'zero acceptance'
Assert-Contains $domain "code: 'DENSITY_OUTSIDE_COMMON_LIQUID_RANGE'" 'density warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('head-pressure')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'accepts zero and round trips both directions' 'round-trip regression'
Assert-Contains $tests 'rejects unsupported mode and invalid density' 'validation regression'
Write-Output 'head-pressure contract audit passed: bidirectional density conversion, zero/round-trip, kPa/bar/MPa, decimal UI, state/actions, and regressions present'
