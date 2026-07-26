$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\safety_valve_relief\SafetyValveReliefTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\safety_valve_relief\SafetyValveReliefData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\safety_valve_relief\SafetyValveRelief.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\SafetyValveReliefPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\safety_valve_relief\SafetyValveRelief.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Safety-valve-relief contract missing ${name}: $needle" } }
Assert-Contains $types 'combinationFactor?: number' 'Kc input'
Assert-Contains $types 'viscosityFactor?: number' 'Kw input'
Assert-Contains $types 'criticalPressureRatio: number' 'critical ratio output'
Assert-Contains $data 'API Standard 520 Part I, 10th Edition' 'current API 520 edition'
Assert-Contains $data 'API Standard 521, 7th Edition' 'current API 521 edition'
Assert-Contains $domain "code: 'NONCRITICAL_GAS_UNSUPPORTED'" 'noncritical rejection'
Assert-Contains $domain 'gasCriticalBackPressureRatio' 'critical pressure proof'
Assert-Contains $domain 'dischargeCoefficient * viscosityFactor * combinationFactor' 'liquid correction chain'
Assert-Contains $domain 'backPressureFactor * combinationFactor' 'gas correction chain'
Assert-Contains $domain "code: 'CERTIFIED_PSV_DESIGN_REQUIRED'" 'certified design warning'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page "toggleFavorite('safety-valve-relief')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'rejects noncritical gas instead of applying the critical formula' 'noncritical regression'
Assert-Contains $tests 'accepts the exact gas critical pressure ratio boundary' 'critical boundary regression'
Assert-Contains $tests 'applies liquid viscosity and combination factors' 'Kw/Kc regression'
Write-Output 'safety-valve-relief contract audit passed: current API editions, critical-flow proof, Kw/Kc chains, certified warning, decimal UI, actions, and regressions present'
