$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\humid_air_properties\HumidAirPropertiesTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\humid_air_properties\HumidAirPropertiesData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\humid_air_properties\HumidAirProperties.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\HumidAirPropertiesPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\humid_air_properties\HumidAirProperties.test.ets')
$review = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'docs\harness\reviews\HUMID_AIR_PROPERTIES_ENGINEERING_REVIEW.md')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Humid-air-properties contract missing ${name}: $needle"
  }
}

Assert-Contains $types 'relativeHumidity: number' 'relative humidity input'
Assert-Contains $types 'moistAirDensity: number' 'density output'
Assert-Contains $data "HUMID_AIR_SOURCE_STATUS = 'partial'" 'partial source status'
Assert-Contains $domain 'dryBulbTemperature <= TRIPLE_POINT_WATER_C' 'ice and water saturation branches'
Assert-Contains $domain 'WATER_DRY_AIR_MASS_RATIO * vaporPressure / (pressurePa - vaporPressure)' 'humidity-ratio equation'
Assert-Contains $domain 'humidityRatio * (2501 + 1.86 * input.dryBulbTemperature)' 'enthalpy equation'
Assert-Contains $domain 'const moistAirDensity = (1 + humidityRatio) / specificVolume' 'moist-air density basis'
Assert-Contains $domain "code: 'SATURATION_PRESSURE_NOT_BELOW_TOTAL'" 'pressure compatibility validation'
Assert-Contains $domain "code: 'FROST_POINT_REGION'" 'frost-point warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('humid-air-properties')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page 'FormulaTrace' 'formula trace'
Assert-Contains $tests 'calculates the standard reference state' 'reference regression'
Assert-Contains $tests 'returns the dry bulb as dew point at saturation' 'saturation regression'
Assert-Contains $tests 'uses the ice branch for subzero frost-point states' 'ice-branch regression'
Assert-Contains $tests 'rejects invalid and pressure-incompatible states' 'validation regression'
Assert-Contains $review 'No wet-bulb, HVAC process-line, comfort or indoor-air-quality recommendation.' 'scope exclusion'

Write-Output 'humid-air-properties contract audit passed: source boundary, saturation branches, state equations, validation, decimal UI, stale state, actions, review, and regressions present'
