$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\hydraulic_gradient\HydraulicGradient.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\HydraulicGradientPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\hydraulic_gradient\HydraulicGradient.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Hydraulic gradient contract missing ${name}: $needle"
  }
}

Assert-Contains $domain "input.shape === 'rectangular'" 'rectangular geometry'
Assert-Contains $domain "input.shape === 'trapezoidal'" 'trapezoidal geometry'
Assert-Contains $domain 'const theta = 2 * Math.acos(1 - input.waterDepth / radius)' 'part-full circular geometry'
Assert-Contains $domain "input.target === 'flow'" 'flow target'
Assert-Contains $domain 'slope = Math.pow(velocity * input.roughnessN' 'reverse slope target'
Assert-Contains $domain "code: 'LOW_VELOCITY'" 'low velocity warning'
Assert-Contains $domain "code: 'HIGH_VELOCITY'" 'high velocity warning'
Assert-Contains $domain "code: 'STEEP_SLOPE'" 'steep slope warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "this.presetIndex = -1" 'custom preset state'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('hydraulic-gradient')" 'favorite action'
Assert-Contains $tests 'calculates trapezoidal channel flow from slope' 'trapezoidal regression'
Assert-Contains $tests 'calculates rectangular channel slope from flow' 'reverse regression'
Assert-Contains $tests 'calculates half-full circular section' 'half-full circular regression'
Assert-Contains $tests 'calculates full circular section boundary' 'full circular boundary'
Assert-Contains $tests 'round trips flow and slope for the same geometry' 'round-trip regression'
Assert-Contains $tests 'rejects non-finite inputs and invalid modes' 'invalid input regression'
Assert-Contains $tests 'emits low velocity and steep slope warnings' 'warning regression'

Write-Output 'hydraulic gradient contract audit passed: three geometries, two targets, boundaries, decimal UI, state actions, warnings, and regressions present'
