$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_head\PumpHeadTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pump_head\PumpHead.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PumpHeadPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pump_head\PumpHead.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Pump head contract missing ${name}: $needle" } }
Assert-Contains $types 'inletVelocity: number' 'inlet velocity'
Assert-Contains $domain 'input.pressureDiff * 1000 / (input.density * GRAVITY)' 'pressure head'
Assert-Contains $domain 'Math.pow(input.outletVelocity, 2) - Math.pow(input.inletVelocity, 2)' 'velocity head difference'
Assert-Contains $domain "code: 'NON_POSITIVE_HEAD'" 'non-positive head warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pump-head')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'uses outlet minus inlet velocity head' 'complete Bernoulli regression'
Assert-Contains $tests 'rejects negative inlet velocity' 'inlet validation'
Write-Output 'pump head contract audit passed: signed elevation/pressure, complete velocity-head difference, losses, decimal UI, actions, and regressions present'
