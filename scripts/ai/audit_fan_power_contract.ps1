$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\fan_power\FanPowerTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\fan_power\FanPower.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\FanPowerPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\fan_power\FanPower.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Fan-power contract missing ${name}: $needle" }
}

Assert-Contains $types 'totalPressure: number' 'total pressure input'
Assert-Contains $types 'fanTotalEfficiencyPercent: number' 'matched total efficiency input'
Assert-Contains $types 'fanShaftPower: number' 'fan shaft output'
Assert-Contains $types 'transmissionInputPower: number' 'transmission input output'
Assert-Contains $types 'motorGradeAvailable: boolean' 'grade availability output'
Assert-Contains $domain 'airPower / fanTotalEfficiency' 'fan efficiency applied once'
Assert-Contains $domain 'fanShaftPower / transmissionEfficiency' 'transmission efficiency separation'
Assert-Contains $domain 'return 0' 'out-of-range grade sentinel'
Assert-Contains $domain "code: 'MOTOR_POWER_OUT_OF_RANGE'" 'out-of-range warning'
Assert-Contains $domain "code: 'PRESSURE_EFFICIENCY_BASIS'" 'pressure-efficiency basis warning'
Assert-Contains $domain 'ANSI/AMCA 210-25' 'current AMCA source'
Assert-Contains $domain 'GB/T 1236-2017' 'current GB source'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('fan-power')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'separated fan and transmission power chain' 'power-chain regression'
Assert-Contains $tests 'does not present a fabricated standard grade' 'out-of-range regression'
Assert-Contains $tests 'rejects invalid pressure, efficiency, transmission, and safety factor' 'validation regressions'

Write-Output 'fan-power contract audit passed: total-pressure basis, separated fan/transmission power chain, safe motor-grade selection, decimal UI, state/actions, and regressions present'
