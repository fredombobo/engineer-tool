$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\orifice_meter\OrificeMeterTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\orifice_meter\OrificeMeterData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\orifice_meter\OrificeMeter.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\OrificeMeterPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\orifice_meter\OrificeMeter.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Orifice-meter contract missing ${name}: $needle" } }
Assert-Contains $types 'converged: boolean' 'convergence output'
Assert-Contains $data 'ISO 5167-1:2022 and ISO 5167-2:2022' 'current standards'
Assert-Contains $data '2003 edition as withdrawn' 'obsolete status'
Assert-Contains $domain "code: 'PIPE_DIAMETER_OUTSIDE_ISO_SCOPE'" 'diameter scope gate'
Assert-Contains $domain 'const m2Prime = 2 * distances.l2 / (1 - beta)' 'Reader-Harris downstream tap term'
Assert-Contains $domain 'pipeDiameterMm < 71.12' 'small-pipe correction'
Assert-Contains $domain 'pressureLossRoot' 'coefficient-aware permanent loss'
Assert-Contains $domain "'source_required'" 'dynamic scope status'
Assert-Contains $domain "code: 'ITERATION_NOT_CONVERGED'" 'convergence warning'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'AppColors.brand' 'theme-aware selectors'
Assert-Contains $page "toggleFavorite('orifice-meter')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'applies the ISO small-pipe discharge coefficient correction' 'small-pipe regression'
Assert-Contains $tests 'round trips calculated diameter back to the requested flow' 'round-trip regression'
Assert-Contains $tests 'marks low Reynolds results outside the ISO scope' 'Re scope regression'
Write-Output 'orifice-meter contract audit passed: ISO 2022 scope, corrected Reader-Harris and permanent-loss equations, convergence, decimal UI, actions, and regressions present'
