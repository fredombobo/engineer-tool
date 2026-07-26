$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\rectangular_tank\RectangularTankTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\rectangular_tank\RectangularTank.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\RectangularTankPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\rectangular_tank\RectangularTank.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Rectangular-tank contract missing ${name}: $needle" } }
Assert-Contains $types 'freeboardHeight: number' 'freeboard height output'
Assert-Contains $domain 'input.length * input.width' 'base area'
Assert-Contains $domain 'baseArea * input.liquidHeight' 'liquid volume'
Assert-Contains $domain 'input.totalHeight - input.liquidHeight' 'freeboard height'
Assert-Contains $domain 'fillRatio > 0.9' 'high warning boundary'
Assert-Contains $domain 'fillRatio < 0.1' 'low warning boundary'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('rectangular-tank')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'empty and full boundaries' 'empty/full regressions'
Assert-Contains $tests 'exact 10 and 90 percent warning boundaries inclusive' 'warning boundary regressions'
Write-Output 'rectangular-tank contract audit passed: linear geometry, freeboard/inventory, empty/full and warning boundaries, decimal UI, state/actions, and regressions present'
