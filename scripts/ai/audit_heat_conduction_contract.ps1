$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\heat_conduction\HeatConductionTypes.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\heat_conduction\HeatConduction.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\HeatConductionPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\heat_conduction\HeatConduction.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Heat-conduction contract missing ${name}: $needle" } }
Assert-Contains $types 'meanTemperature: number' 'mean material temperature'
Assert-Contains $types 'directionLabel: string' 'direction output'
Assert-Contains $domain "code: 'MATERIAL_PROPERTY_MISMATCH'" 'preset integrity'
Assert-Contains $domain "code: 'MATERIAL_TEMPERATURE_EXCEEDED'" 'temperature scope warning'
Assert-Contains $domain "code: 'ZERO_HEAT_FLOW'" 'zero duty handling'
Assert-Contains $page 'materialModified ? undefined' 'custom material identity'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page "toggleFavorite('heat-conduction')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'accepts zero temperature difference as zero heat flow' 'zero regression'
Assert-Contains $tests 'rejects mismatched material identity' 'material integrity regression'
Assert-Contains $tests 'uses a strict high-heat-flux warning boundary' 'warning boundary regression'
Write-Output 'heat-conduction contract audit passed: zero/signed duty, material identity and temperature, decimal UI, stale state, actions, and regressions present'
