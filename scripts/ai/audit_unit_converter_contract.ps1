$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$definitions = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\unit_converter\UnitDefinitions.ets')
$calculator = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\unit_converter\UnitConverter.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\UnitConverterPage.ets')
$component = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\components\UnitInput.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\unit_converter\UnitConverter.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Unit converter contract missing ${name}: $needle"
  }
}

@('area', 'volume', 'mass-flow', 'flow', 'normal-flow', 'velocity', 'pressure', 'temperature', 'temperature-difference', 'density', 'dynamic-viscosity', 'kinematic-viscosity', 'thermal-conductivity', 'heat-transfer-coefficient', 'energy', 'force') | ForEach-Object {
  Assert-Contains $definitions "id: '$_'" "unit category $_"
}

Assert-Contains $component '@Prop selectedUnit: string' 'reactive selected unit prop'
Assert-Contains $component '@Prop units: UnitDefinition[]' 'reactive unit list prop'
Assert-Contains $component 'InputType.NUMBER_DECIMAL' 'decimal input control'
Assert-Contains $calculator 'export function swapInput' 'pure swap operation'
Assert-Contains $calculator "input.targetIsGauge" 'target pressure basis'
Assert-Contains $calculator "'NORMAL_FLOW_ASSUMPTION'" 'standard-flow warning'
Assert-Contains $page 'private selectCategory' 'category selection action'
Assert-Contains $page 'private swapUnits' 'swap action'
Assert-Contains $page 'this.renderResult(calculate(swapped), false)' 'swap result refresh without history'
Assert-Contains $page 'targetIsGauge' 'target gauge UI'
Assert-Contains $tests 'converts 36 km/h to 10 m/s' 'velocity regression'
Assert-Contains $tests 'converts gauge pressure to an absolute target' 'pressure-basis regression'
Assert-Contains $tests 'swaps units, value, and pressure bases without writing history' 'swap regression'

Write-Output 'unit converter contract audit passed: categories, reactive unit inputs, pressure basis, and swap behavior present'
