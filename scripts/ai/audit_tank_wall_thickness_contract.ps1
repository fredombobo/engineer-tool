$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\tank_wall_thickness\TankWallThicknessTypes.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\tank_wall_thickness\TankWallThicknessData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\tank_wall_thickness\TankWallThickness.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\TankWallThicknessPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\tank_wall_thickness\TankWallThickness.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Tank-wall-thickness contract missing ${name}: $needle" } }
Assert-Contains $types 'designTemperature: number' 'design temperature'
Assert-Contains $types 'negativeToleranceAllowance: number' 'negative tolerance allowance'
Assert-Contains $types 'requiredNominalThickness: number' 'required nominal output'
Assert-Contains $data 'GB/T 150.3-2024' 'current standard'
Assert-Contains $data '2*[sigma]t*phi-Pc' 'current denominator source'
Assert-Contains $domain '2 * input.allowableStress * input.weldEfficiency - input.pressure' 'current denominator implementation'
Assert-Contains $domain 'designThickness + input.negativeToleranceAllowance' 'nominal addition chain'
Assert-Contains $domain "code: 'FORMULA_SCOPE_EXCEEDED'" 'formula scope validation'
Assert-Contains $domain 'return 0' 'no fabricated over-table grade'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('tank-wall-thickness')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'current internal-diameter cylinder denominator and additions' 'formula regression'
Assert-Contains $tests 'does not fabricate a listed plate thickness' 'over-table regression'
Assert-Contains $tests 'rejects formula scope even while denominator remains positive' 'scope regression'
Write-Output 'tank-wall-thickness contract audit passed: current GB/T formula, temperature/material traceability, thickness additions, scope and over-table safety, decimal UI, actions, and regressions present'
