$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\solution_preparation\SolutionPreparation.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\SolutionPreparationPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\solution_preparation\SolutionPreparation.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Solution preparation contract missing ${name}: $needle"
  }
}

Assert-Contains $domain "input.mode === 'dilute'" 'dilution mode'
Assert-Contains $domain 'sourceConcentration * sourceVolume' 'source material balance'
Assert-Contains $domain '(contributionA + contributionB) / mixVolume' 'mixing material balance'
Assert-Contains $domain "solveMode = 'balance_check'" 'over-specified target check'
Assert-Contains $domain "code: 'MATERIAL_BALANCE_MISMATCH'" 'balance mismatch warning'
Assert-Contains $domain "code: 'TARGET_NOT_DILUTE'" 'concentration direction validation'
Assert-Contains $domain "code: 'TARGET_VOLUME_TOO_SMALL'" 'volume direction validation'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'AppColors.brand' 'theme-aware mode actions'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('solution-preparation')" 'favorite action'
Assert-Contains $tests 'calculates diluent volume from target concentration' 'target concentration regression'
Assert-Contains $tests 'calculates final concentration from target volume' 'target volume regression'
Assert-Contains $tests 'accepts a consistent target concentration and target volume balance' 'consistent balance regression'
Assert-Contains $tests 'warns when target concentration and target volume do not balance' 'mismatch regression'
Assert-Contains $tests 'calculates two-solution mixed concentration' 'mixing regression'
Assert-Contains $tests 'allows zero concentration as a solvent in mix mode' 'solvent stream regression'
Assert-Contains $tests 'rejects mixing two zero-concentration streams' 'zero-solute validation regression'

Write-Output 'solution preparation contract audit passed: dilution, mixing, balance checks, decimal UI, state reset, actions, and regressions present'
