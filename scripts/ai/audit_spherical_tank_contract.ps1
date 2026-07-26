$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\spherical_tank\SphericalTankTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\spherical_tank\SphericalTank.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\SphericalTankPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\spherical_tank\SphericalTank.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Spherical-tank contract missing ${name}: $needle" }
}

Assert-Contains $types 'wettedSurfaceArea: number' 'wetted area output'
Assert-Contains $types 'drySurfaceArea: number' 'dry area output'
Assert-Contains $domain '(4 / 3) * Math.PI * radius * radius * radius' 'sphere volume'
Assert-Contains $domain 'Math.PI * height * height * (3 * radius - height) / 3' 'spherical cap volume'
Assert-Contains $domain '2 * Math.PI * radius * input.liquidHeight' 'wetted spherical-zone area'
Assert-Contains $domain 'surfaceArea - wettedSurfaceArea' 'dry area'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('spherical-tank')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'half-full spherical tank volume' 'half-full regression'
Assert-Contains $tests 'empty and full boundaries' 'empty/full regressions'
Assert-Contains $tests 'complementary volume and inner-area relationships' 'symmetry regression'

Write-Output 'spherical-tank contract audit passed: spherical-cap volume, inventory, total/wetted/dry inner area, empty/full/symmetry boundaries, decimal UI, state/actions, and regressions present'
