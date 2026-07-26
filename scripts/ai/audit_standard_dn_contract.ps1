$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\standard_dn\StandardDN.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\StandardDNPage.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\standard_dn\StandardPipeData.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\standard_dn\StandardDN.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Standard DN contract missing ${name}: $needle" }
}

Assert-Contains $data "id: 'GB'" 'GB table'
Assert-Contains $data "id: 'HG'" 'HG table'
Assert-Contains $data "id: 'ASME'" 'ASME table'
Assert-Contains $domain 'item.id >= input.calculatedId' 'minimum adequate ID selection'
Assert-Contains $domain 'a.idMargin - b.idMargin' 'minimum margin ranking'
Assert-Contains $domain "code: 'NO_MATCH'" 'no-match warning'
Assert-Contains $domain "code: 'HIGH_ID_MARGIN'" 'margin warning'
Assert-Contains $domain "code: 'VELOCITY_OUT_OF_RANGE'" 'velocity warning'
Assert-Contains $page 'private optionalNumber' 'optional flow parsing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('standard-dn-recommend')" 'favorite action'
Assert-Contains $tests 'recommends DN50 for a 48.56 mm GB calculated ID' 'base recommendation regression'
Assert-Contains $tests 'respects schedule filtering' 'schedule regression'
Assert-Contains $tests 'warns when the selected standard size causes excessive velocity' 'velocity regression'
Assert-Contains $tests 'warns when the next standard size has more than twenty percent ID margin' 'margin regression'
Assert-Contains $tests 'reports no match for oversized calculated ID' 'no-match regression'
Assert-Contains $tests 'rejects non-positive optional flow when it is supplied' 'flow validation regression'

Write-Output 'standard DN contract audit passed: standards, minimum-ID selection, optional flow, decimal UI, warnings, actions, and regressions present'
