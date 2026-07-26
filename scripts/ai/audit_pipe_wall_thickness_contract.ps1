$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_wall_thickness\PipeWallThicknessTypes.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_wall_thickness\PipeWallThicknessData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_wall_thickness\PipeWallThickness.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipeWallThicknessPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_wall_thickness\PipeWallThickness.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Pipe wall thickness contract missing ${name}: $needle"
  }
}

Assert-Contains $types "'GB_T_20801_1_2025'" 'current GB standard id'
if ($types.Contains("'GB_T_20801'")) { throw 'Obsolete GB/T 20801 standard id remains in pipe wall types' }
Assert-Contains $data 'GB/T 20801.1-2025 clause 6.6.1.2' 'current GB reference'
Assert-Contains $data 'ASME B31.3-2024 para. 304.1.2' 'current ASME reference'
Assert-Contains $domain '2 * (designStrength + input.designPressure * input.coefficientY)' 'correct denominator grouping'
Assert-Contains $domain 'input.weldStrengthReduction' 'weld strength reduction factor'
Assert-Contains $domain 'input.additionalAllowance' 'other thickness allowance'
Assert-Contains $domain "code: 'FORMULA_SCOPE_EXCEEDED'" 'formula applicability warning'
Assert-Contains $domain "code: 'STANDARD_SIZE_NOT_SELECTED'" 'pipe schedule warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pipe-wall-thickness')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'calculates the migrated ASME sample' 'ASME regression'
Assert-Contains $tests 'uses current GB formula with quality and weld reduction factors' 'current GB regression'
Assert-Contains $tests 'rejects invalid weld reduction and additional allowance' 'new input validation'
Assert-Contains $tests 'FORMULA_SCOPE_EXCEEDED' 'scope regression'

Write-Output 'pipe wall thickness contract audit passed: current standards, corrected equation, W/allowances, scope and schedule warnings, decimal UI, actions, and regressions present'
