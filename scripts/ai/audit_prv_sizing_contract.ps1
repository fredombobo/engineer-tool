$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\prv_sizing\PrvSizingTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\prv_sizing\PrvSizingData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\prv_sizing\PrvSizing.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PrvSizingPage.ets')
$registry = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\data\ToolRegistry.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\prv_sizing\PrvSizing.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Prv-sizing contract missing ${name}: $needle" } }
Assert-Contains $types 'criticalDownstreamPressure: number' 'critical P2 output'
Assert-Contains $types 'chokeReachable: boolean' 'reachability output'
Assert-Contains $data 'currently listed by ISA' 'current official listing note'
Assert-Contains $data 'not a pressure-relief-device standard' 'scope identity'
Assert-Contains $domain "code: 'NOT_PRESSURE_RELIEF_DEVICE_SIZING'" 'misuse danger warning'
Assert-Contains $domain 'deltaP + 1e-12 >= dpMax' 'liquid exact boundary'
Assert-Contains $domain 'x + 1e-12 >= criticalRatio' 'gas exact boundary'
Assert-Contains $domain "code: 'CHOKE_UNREACHABLE_WITH_INPUTS'" 'unreachable handling'
Assert-Contains $domain "code: 'VALVE_COEFFICIENT_MANUFACTURER_DATA'" 'vendor coefficient warning'
Assert-Contains $registry "tool('prv-sizing'" 'registry entry'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page "toggleFavorite('prv-sizing')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'requires explicit phase properties and valve coefficients' 'explicit-property regression'
Assert-Contains $tests 'treats the exact gas critical outlet pressure as choked' 'gas boundary regression'
Assert-Contains $tests 'treats the exact liquid blocked-flow pressure as choked' 'liquid boundary regression'
Write-Output 'prv-sizing contract audit passed: reducing-valve identity, explicit properties, exact boundaries, reachability, manufacturer coefficients, decimal UI, actions, and regressions present'
