$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\ph_calculator\PhCalculator.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PhCalculatorPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\ph_calculator\PhCalculator.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "pH calculator contract missing ${name}: $needle"
  }
}

Assert-Contains $domain 'solveWeakIonConcentration' 'weak electrolyte charge-balance solver'
Assert-Contains $domain 'midpoint - KW_25C / midpoint' 'water autoionization in weak solver'
Assert-Contains $domain "case 'strong-acid'" 'strong acid mode'
Assert-Contains $domain "case 'strong-base'" 'strong base mode'
Assert-Contains $domain 'Henderson-Hasselbalch' 'buffer equation'
Assert-Contains $domain "code: 'AMBIGUOUS_KA'" 'Ka/pKa ambiguity validation'
Assert-Contains $domain "code: 'AMBIGUOUS_KB'" 'Kb/pKb ambiguity validation'
Assert-Contains $domain "code: 'BUFFER_RATIO_OUT_OF_RANGE'" 'buffer applicability warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal controls'
Assert-Contains $page 'private updateKa' 'Ka/pKa exclusive UI state'
Assert-Contains $page 'private updateKb' 'Kb/pKb exclusive UI state'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('ph-calculator')" 'favorite action'
Assert-Contains $tests 'calculates 0.1 mol/L strong acid pH' 'strong acid regression'
Assert-Contains $tests 'calculates weak acid using charge balance' 'weak acid regression'
Assert-Contains $tests 'keeps an ultra-dilute weak acid near neutral by including water autoionization' 'weak acid water regression'
Assert-Contains $tests 'keeps an ultra-dilute weak base near neutral by including water autoionization' 'weak base water regression'
Assert-Contains $tests 'accepts pKa as an alternative to Ka' 'pKa regression'
Assert-Contains $tests 'warns when a buffer ratio is outside the effective range' 'buffer warning regression'
Assert-Contains $tests 'rejects ambiguous Ka and pKa or Kb and pKb inputs' 'ambiguity regression'

Write-Output 'pH calculator contract audit passed: five modes, Kw charge balance, exclusive constants, decimal UI, state reset, actions, and regressions present'
