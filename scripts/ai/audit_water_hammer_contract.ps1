$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\water_hammer\WaterHammerTypes.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\water_hammer\WaterHammerData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\water_hammer\WaterHammer.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\WaterHammerPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\water_hammer\WaterHammer.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Water hammer contract missing ${name}: $needle"
  }
}

if ($types.Contains('poissonRatio')) { throw 'Unused Poisson-ratio control remains in water-hammer input contract' }
Assert-Contains $data "id: 'custom'" 'custom presets'
Assert-Contains $domain "if (input.waveMode === 'auto')" 'mode-specific validation'
Assert-Contains $domain 'resolvePresetValues' 'preset property integrity'
Assert-Contains $domain 'directDeltaPressurePa = resolvedInput.density * waveSpeed * velocityChange' 'Joukowsky equation'
Assert-Contains $domain 'criticalClosureTime = 2 * resolvedInput.pipeLength / waveSpeed' 'critical closure time'
Assert-Contains $domain 'criticalClosureTime / closureTime' 'slow closure ratio'
Assert-Contains $domain "code: 'NEGATIVE_SURGE_NOT_MODELED'" 'negative surge limitation'
Assert-Contains $domain "code: 'CUSTOM_PROPERTY_SOURCE_REQUIRED'" 'custom source warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('water-hammer')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'calculates automatic wave speed and direct Joukowsky pressure' 'automatic regression'
Assert-Contains $tests 'estimates slow-closure effective pressure' 'slow closure regression'
Assert-Contains $tests 'manual mode ignores auto-only pipe properties' 'manual-mode regression'
Assert-Contains $tests 'built-in presets own their physical properties' 'preset integrity regression'
Assert-Contains $tests 'rejects negative velocity reduction' 'velocity semantics regression'

Write-Output 'water hammer contract audit passed: Joukowsky/wave speed, closure regimes, preset integrity, mode-specific validation, decimal UI, limitations, actions, and regressions present'
