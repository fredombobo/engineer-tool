$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_thermal_expansion\PipeThermalExpansionTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_thermal_expansion\PipeThermalExpansionData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_thermal_expansion\PipeThermalExpansion.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipeThermalExpansionPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_thermal_expansion\PipeThermalExpansion.test.ets')
$review = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'docs\harness\reviews\PIPE_THERMAL_EXPANSION_ENGINEERING_REVIEW.md')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Pipe-thermal-expansion contract missing ${name}: $needle"
  }
}

Assert-Contains $types 'restraintFactor: number' 'restraint input'
Assert-Contains $types 'allowableStress?: number' 'optional allowable input'
Assert-Contains $data "PIPE_THERMAL_EXPANSION_SOURCE_STATUS = 'partial'" 'partial source status'
Assert-Contains $domain 'const fullyRestrainedStress = -input.youngModulus * 1000 * thermalStrain' 'tension-positive sign convention'
Assert-Contains $domain "code: 'SCREENING_ONLY'" 'screening warning'
Assert-Contains $domain "code: 'ALLOWABLE_STRESS_EXCEEDED'" 'allowable exceedance warning'
Assert-Contains $domain "code: 'MATERIAL_REFERENCE_RANGE_EXCEEDED'" 'material temperature warning'
$zeroMovement = [string]([char]0x65E0) + [char]0x70ED + [char]0x4F4D + [char]0x79FB
Assert-Contains $domain "'$zeroMovement'" 'zero-direction status'
Assert-Contains $page 'materialModified ? undefined' 'custom material identity'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pipe-thermal-expansion')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page 'FormulaTrace' 'formula trace'
Assert-Contains $tests 'calculates signed expansion and restrained stress' 'signed reference regression'
Assert-Contains $tests 'preserves contraction direction and tensile restraint stress' 'cooling regression'
Assert-Contains $tests 'handles zero temperature difference' 'zero regression'
Assert-Contains $tests 'rejects invalid ranges and preset property mismatches' 'validation regression'
Assert-Contains $review 'No expansion-loop allowance or geometry output.' 'loop-sizing exclusion'

Write-Output 'pipe-thermal-expansion contract audit passed: signed movement/stress, source boundary, validation, decimal UI, stale state, actions, review, and regressions present'
