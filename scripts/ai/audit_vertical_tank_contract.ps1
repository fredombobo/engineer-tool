$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\vertical_tank\VerticalTankTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\vertical_tank\VerticalTank.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\VerticalTankPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\vertical_tank\VerticalTank.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Vertical-tank contract missing ${name}: $needle" }
}

Assert-Contains $types 'activeMass?: number' 'optional active mass'
Assert-Contains $types 'concentration?: number' 'optional concentration output'
Assert-Contains $domain 'Math.PI * radius * radius' 'cylinder area'
Assert-Contains $domain 'crossSectionArea * input.totalHeight' 'straight-shell volume'
Assert-Contains $domain 'input.concentration !== undefined ? inventoryMass * input.concentration / 100 : undefined' 'no invented active mass'
Assert-Contains $domain "code: 'ACTIVE_MASS_NOT_CALCULATED'" 'omitted-concentration warning'
Assert-Contains $domain 'fillRatio > 0.9' 'high-level boundary'
Assert-Contains $domain 'fillRatio < 0.1' 'low-level boundary'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('vertical-tank')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'does not invent active mass when concentration is omitted' 'omitted concentration regression'
Assert-Contains $tests 'empty, full, and zero-concentration boundaries' 'physical boundaries'
Assert-Contains $tests 'inclusive 10 and 90 percent boundaries' 'warning boundaries'

Write-Output 'vertical-tank contract audit passed: straight-cylinder geometry, freeboard/inventory, optional active mass, level boundaries, decimal UI, state/actions, and regressions present'
