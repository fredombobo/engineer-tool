$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\gas_density\GasDensity.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\GasDensityPage.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\gas_density\GasDensityData.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\gas_density\GasDensity.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Gas density contract missing ${name}: $needle"
  }
}

Assert-Contains $data 'GAS_CONSTANT = 8.314462618' 'gas constant'
Assert-Contains $data 'STANDARD_ATM_KPA = 101.325' 'standard atmosphere'
Assert-Contains $data "sourceStatus: 'source_required'" 'custom source status'
Assert-Contains $domain 'pressurePa * molarMass / (1000 * GAS_CONSTANT * input.temperatureK)' 'ideal gas equation'
Assert-Contains $domain "input.presetId === 'custom' ? input.molarMass : preset.molarMass" 'preset molar-mass authority'
Assert-Contains $domain "code: 'HIGH_PRESSURE_REAL_GAS'" 'high-pressure warning'
Assert-Contains $domain "code: 'LOW_TEMPERATURE_LIQUEFACTION'" 'low-temperature warning'
Assert-Contains $domain "code: 'NON_STANDARD_PRESSURE'" 'pressure-basis warning'
Assert-Contains $page "this.currentPreset().id === 'custom'" 'custom-only molar-mass editing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal engineering inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('gas-density')" 'favorite action'
Assert-Contains $tests 'calculates air density at 20 degC and 1 atm' 'air reference regression'
Assert-Contains $tests 'calculates hydrogen density at 20 degC and 1 atm' 'hydrogen reference regression'
Assert-Contains $tests 'uses the selected preset molar mass instead of a conflicting input value' 'preset integrity regression'
Assert-Contains $tests 'uses a custom molar mass when custom gas is selected' 'custom gas regression'
Assert-Contains $tests 'warns for low temperature and non-standard pressure' 'warning regression'
Assert-Contains $tests 'rejects ideal-gas inputs outside the hard scope' 'hard-scope validation regression'

Write-Output 'gas density contract audit passed: equation, preset authority, decimal UI, state reset, warnings, actions, and regressions present'
