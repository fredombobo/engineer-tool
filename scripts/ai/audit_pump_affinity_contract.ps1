$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_affinity\PumpAffinityTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_affinity\PumpAffinity.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PumpAffinityPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pump_affinity\PumpAffinity.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Pump-affinity contract missing ${name}: $needle" }
}

Assert-Contains $types "'speed' | 'flow' | 'head' | 'power'" 'four target modes'
Assert-Contains $types 'speed2: number' 'derived target speed'
Assert-Contains $domain "input.targetValue / input.speed1" 'speed target equation'
Assert-Contains $domain "input.targetValue / input.flow1" 'flow target equation'
Assert-Contains $domain 'Math.sqrt(input.targetValue / input.head1)' 'head target equation'
Assert-Contains $domain 'Math.pow(input.targetValue / input.power1, 1 / 3)' 'power target equation'
Assert-Contains $domain "code: 'LARGE_SPEED_CHANGE'" 'large-change warning'
Assert-Contains $domain "code: 'OVERSPEED_REVIEW'" 'overspeed warning'
Assert-Contains $domain "code: 'AFFINITY_ESTIMATE'" 'curve/system warning'
Assert-Contains $domain 'source status partial' 'source status'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'Select(this.targetModeNames()' 'target selector'
Assert-Contains $page "toggleFavorite('pump-affinity')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'solves speed from target flow' 'flow inverse regression'
Assert-Contains $tests 'solves speed from target head' 'head inverse regression'
Assert-Contains $tests 'solves speed from target shaft power' 'power inverse regression'
Assert-Contains $tests 'exact unchanged and 20 percent boundaries' 'boundary regression'

Write-Output 'pump-affinity contract audit passed: four inverse modes, shaft-power basis, curve/system scope, warnings, decimal UI, state/actions, and regressions present'
