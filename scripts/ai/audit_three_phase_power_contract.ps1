$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\three_phase_power\ThreePhasePowerTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\three_phase_power\ThreePhasePowerData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\three_phase_power\ThreePhasePower.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ThreePhasePowerPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\three_phase_power\ThreePhasePower.test.ets')
$review = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'docs\harness\reviews\THREE_PHASE_POWER_ENGINEERING_REVIEW.md')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Three-phase-power contract missing ${name}: $needle" }
}

Assert-Contains $types "'current_to_power' | 'output_power_to_current'" 'bidirectional modes'
Assert-Contains $types 'maxVoltageDrop: number' 'user voltage-drop limit'
Assert-Contains $data "THREE_PHASE_POWER_SOURCE_STATUS = 'partial'" 'partial source status'
Assert-Contains $domain 'const apparentPower = SQRT_THREE * input.lineVoltage * current / 1000' 'three-phase apparent power'
Assert-Contains $domain 'const usefulOutputPower = inputActivePower * efficiency' 'efficiency direction'
Assert-Contains $domain 'input.resistance * input.powerFactor + input.reactance * sine' 'R/X voltage-drop equation'
Assert-Contains $domain "code: 'VOLTAGE_DROP_EXCEEDS_SOURCE'" 'invalid voltage-drop boundary'
Assert-Contains $domain "code: 'VOLTAGE_DROP_LIMIT_EXCEEDED'" 'voltage-drop warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'getSelectArrowModifier' 'themed mode selector'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('three-phase-power')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'round trips useful output power back to current' 'inverse regression'
Assert-Contains $tests 'calculates the power triangle at unity power factor' 'power-triangle regression'
Assert-Contains $tests 'rejects invalid mode, ranges and impossible voltage drop' 'validation regression'
Assert-Contains $review 'No conductor size, ampacity, derating' 'installation-design exclusion'

Write-Output 'three-phase-power contract audit passed: balanced power chain, efficiency, R/X drop, validation, themed UI, actions, review, and regressions present'
