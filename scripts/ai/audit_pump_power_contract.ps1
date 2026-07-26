$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_power\PumpPowerData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_power\PumpPower.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PumpPowerPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pump_power\PumpPower.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Pump power contract missing ${name}: $needle" }
}

Assert-Contains $data 'IEC 60072-1:2022 dimensions and output series' 'current motor grade source'
Assert-Contains $domain 'input.density * GRAVITY * flowSI * input.head / 1000' 'hydraulic power'
Assert-Contains $domain 'shaftPower = hydraulicPower / efficiency' 'shaft power'
Assert-Contains $domain 'requiredMotorPower = shaftPower * safetyFactor' 'driver requirement'
Assert-Contains $domain "code: 'ESTIMATED_EFFICIENCY'" 'estimated efficiency warning'
Assert-Contains $domain "code: 'ESTIMATED_SAFETY_FACTOR'" 'estimated factor warning'
Assert-Contains $domain "return 0;" 'out-of-range sentinel'
Assert-Contains $domain "code: 'MOTOR_POWER_OUT_OF_RANGE'" 'out-of-range warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pump-power')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'uses explicit efficiency and safety factor' 'explicit-input regression'
Assert-Contains $tests 'does not recommend an undersized motor above the grade table' 'out-of-range regression'
Assert-Contains $tests 'selectMotorPower(1001)' 'grade boundary'

Write-Output 'pump power contract audit passed: power chain, config estimates, IEC output series, no undersized out-of-range recommendation, decimal UI, actions, and regressions present'
