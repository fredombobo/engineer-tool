$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\choked_flow\ChokedFlowTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\choked_flow\ChokedFlowData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\choked_flow\ChokedFlow.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ChokedFlowPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\choked_flow\ChokedFlow.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Choked-flow contract missing ${name}: $needle" } }
Assert-Contains $types 'criticalDownstreamPressure: number' 'critical P2 output'
Assert-Contains $types 'chokeReachable: boolean' 'reachability output'
Assert-Contains $data 'currently listed by ISA' 'current official listing note'
Assert-Contains $data "sourceStatus: 'partial'" 'preset source status'
Assert-Contains $domain 'pressureDropRatio + 1e-12 >= criticalRatio' 'inclusive critical boundary'
Assert-Contains $domain 'input.p1 * (1 - criticalRatio)' 'critical P2 calculation'
Assert-Contains $domain "code: 'GAS_PRESET_PROPERTY_MISMATCH'" 'preset property integrity'
Assert-Contains $domain "code: 'CHOKE_UNREACHABLE_WITH_INPUTS'" 'unreachable threshold handling'
Assert-Contains $page 'private updateCustomK' 'custom k action'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page "toggleFavorite('choked-flow')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'treats the exact critical downstream pressure as choked' 'exact boundary regression'
Assert-Contains $tests 'reports an unreachable choke threshold' 'unreachable regression'
Assert-Contains $tests 'requires custom identity after manually changing' 'preset integrity regression'
Write-Output 'choked-flow contract audit passed: current source, critical P2, exact boundary, property integrity, reachability, decimal UI, actions, and regressions present'
