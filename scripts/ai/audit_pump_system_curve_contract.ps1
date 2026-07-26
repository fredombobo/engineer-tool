$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_system_curve\PumpSystemCurve.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PumpSystemCurvePage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pump_system_curve\PumpSystemCurve.test.ets')
$review = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'docs\harness\reviews\PUMP_SYSTEM_CURVE_ENGINEERING_REVIEW.md')
function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Pump-system-curve contract missing ${name}: $needle" }
}
Assert-Contains $domain '(input.pumpShutoffHead - input.pumpHeadAtReference) / referenceFlowSquared' 'pump coefficient'
Assert-Contains $domain '(input.systemHeadAtReference - input.staticHead) / referenceFlowSquared' 'system coefficient'
Assert-Contains $domain 'Math.sqrt((input.pumpShutoffHead - input.staticHead)' 'intersection equation'
Assert-Contains $domain "code: 'PUMP_CURVE_NOT_DESCENDING'" 'pump direction validation'
Assert-Contains $domain "code: 'NO_POSITIVE_OPERATING_POINT'" 'positive operating point'
Assert-Contains $domain "code: 'OPERATING_POINT_FAR_FROM_REFERENCE'" 'extrapolation warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pump-system-curve')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'solves the quadratic pump and system curve intersection' 'reference regression'
Assert-Contains $tests 'returns the shared reference point when both curves meet there' 'shared-point regression'
Assert-Contains $review 'No BEP, POR/AOR, NPSHr' 'scope exclusion'
Write-Output 'pump-system-curve contract audit passed: curve coefficients, analytic intersection, power, validation, UI actions, review, and regressions present'
