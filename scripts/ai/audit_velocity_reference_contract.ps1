$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\velocity_reference\VelocityReference.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\VelocityReferencePage.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\standard_dn\StandardPipeData.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\velocity_reference\VelocityReference.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Velocity reference contract missing ${name}: $needle" } }
if ([regex]::Matches($data, '\{ mediaType:').Count -ne 18) { throw 'Velocity reference table must contain exactly 18 reviewed records.' }
Assert-Contains $domain "code: 'UNKNOWN_MEDIA'" 'media validation'
Assert-Contains $domain "code: 'UNKNOWN_CONDITION'" 'condition validation'
Assert-Contains $domain "code: 'NO_MATCH'" 'no-match warning'
Assert-Contains $domain 'result.outputs.recommendations.forEach' 'complete result display'
Assert-Contains $page 'const validation = validate(input)' 'page validation action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('velocity-reference')" 'favorite action'
Assert-Contains $tests 'returns all 18 velocity references by default' 'full table regression'
Assert-Contains $tests 'filters water references' 'media filter regression'
Assert-Contains $tests 'filters single condition references' 'condition filter regression'
Assert-Contains $tests 'rejects an unknown selector value' 'selector validation regression'
Assert-Contains $tests 'warns when valid filters have no combined match' 'no-match regression'
Write-Output 'velocity reference contract audit passed: 18 records, validation, complete display, no-match warning, actions, and regressions present'
