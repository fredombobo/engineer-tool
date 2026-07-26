$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\media_property_query\MediaPropertyQuery.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\MediaPropertyPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\media_property_query\MediaPropertyQuery.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Media property contract missing ${name}: $needle"
  }
}

Assert-Contains $domain 'function interpolate1D' 'one-dimensional interpolation'
Assert-Contains $domain 'function interpolate2D' 'two-dimensional interpolation'
Assert-Contains $domain '缺少二维插值网格点' 'explicit missing-grid failure'
Assert-Contains $domain "code: 'MISSING_CONCENTRATION'" 'required concentration validation'
Assert-Contains $domain "code: 'UNSUPPORTED_PROPERTY'" 'unsupported-property validation'
Assert-Contains $domain "code: 'PRESSURE_BASIS'" 'gas pressure-basis warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal query controls'
if ([regex]::Matches($page, 'InputType\.NUMBER_DECIMAL').Count -ne 1) {
  throw 'Media property page must keep its shared numeric input builder decimal-enabled.'
}
Assert-Contains $page 'private clearResult' 'stale-result clearing action'
Assert-Contains $page "code: 'CALCULATION_FAILED'" 'calculation error presentation'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('media-property-query')" 'favorite action'
Assert-Contains $tests 'looks up water density at 20 degC' 'water reference regression'
Assert-Contains $tests 'looks up NaOH solution review point' 'solution reference regression'
Assert-Contains $tests 'interpolates a two-dimensional solution grid without substituting a nearest point' 'two-dimensional regression'
Assert-Contains $tests 'requires concentration for solution media' 'concentration validation regression'
Assert-Contains $tests 'looks up gas data at 1 atm and warns about pressure basis' 'pressure-basis regression'

Write-Output 'media property contract audit passed: interpolation, validation, decimal input, state reset, warnings, history/favorite, and regressions present'
