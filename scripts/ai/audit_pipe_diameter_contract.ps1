$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_diameter\PipeDiameter.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipeDiameterPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_diameter\PipeDiameter.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Pipe diameter contract missing ${name}: $needle"
  }
}

Assert-Contains $domain "mode === 'diameter'" 'diameter reverse mode'
Assert-Contains $domain "mode === 'flow'" 'flow reverse mode'
Assert-Contains $domain "mode === 'velocity'" 'velocity reverse mode'
Assert-Contains $domain 'if (velocity > 5) {' 'high velocity warning for every calculated mode'
Assert-Contains $page 'private modeFromIndex' 'mode selection action'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal numeric controls'
if ([regex]::Matches($page, 'InputType\.NUMBER_DECIMAL').Count -ne 3) {
  throw 'Pipe diameter page must keep exactly three decimal numeric controls.'
}
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page 'toggleFavorite' 'favorite action'
Assert-Contains $tests 'calculates diameter from flow and velocity' 'diameter regression'
Assert-Contains $tests 'calculates flow from diameter and velocity' 'flow regression'
Assert-Contains $tests 'calculates velocity from flow and diameter' 'velocity regression'
Assert-Contains $tests 'warns when the velocity reverse calculation is high' 'high velocity regression'
Assert-Contains $tests 'rejects invalid values for each reverse mode' 'validation regression'

Write-Output 'pipe diameter contract audit passed: modes, decimal inputs, warning, history/favorite, and regressions present'
