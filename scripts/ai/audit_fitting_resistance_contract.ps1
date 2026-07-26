$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\fitting_resistance\FittingResistance.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\FittingResistancePage.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\fitting_resistance\FittingResistanceData.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\fitting_resistance\FittingResistance.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Fitting resistance contract missing ${name}: $needle" } }
if ([regex]::Matches($data, "\{ id: '").Count -ne 21) { throw 'Fitting catalog must contain 21 records.' }
Assert-Contains $data "id: 'globe_valve_open'" 'globe valve record'
Assert-Contains $data "id: 'lift_check_valve'" 'lift-check record'
if ([regex]::Matches($data, 'kValue: 8.0').Count -lt 2) { throw 'Corrected globe and lift-check K values must remain 8.0.' }
Assert-Contains $domain 'Math.floor(item.quantity) !== item.quantity' 'integer quantity validation'
Assert-Contains $domain 'option.kValue * item.quantity' 'K accumulation'
Assert-Contains $domain 'option.leOverD * item.quantity' 'Le/D accumulation'
Assert-Contains $domain 'totalK * dynamicPressure / 1000' 'pressure-drop equation'
Assert-Contains $domain "code: 'K_ONLY'" 'K-only warning'
Assert-Contains $domain "code: 'CORRECTED_FITTING_DATA'" 'partial-source warning'
Assert-Contains $page 'private clearResult' 'state clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal hydraulic inputs'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('fitting-resistance')" 'favorite action'
Assert-Contains $tests 'calculates local pressure drop with hydraulic inputs' 'hydraulic regression'
Assert-Contains $tests 'uses corrected conservative globe valve K value' 'globe regression'
Assert-Contains $tests 'uses corrected conservative lift-check valve K value' 'lift-check regression'
Assert-Contains $tests 'warns for high local resistance and high velocity' 'warning regression'
Assert-Contains $tests 'rejects zero or fractional fitting quantities' 'quantity regression'
Write-Output 'fitting resistance contract audit passed: catalog, corrected K values, quantities, actions, hydraulic calculation, warnings, and regressions present'
