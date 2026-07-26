$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\npsh_margin\NpshMarginTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\npsh_margin\NpshMargin.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\NpshMarginPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\npsh_margin\NpshMargin.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "NPSH-margin contract missing ${name}: $needle" }
}

Assert-Contains $types 'npshaRatio: number' 'ratio output'
Assert-Contains $types 'absoluteMarginMet: boolean' 'absolute criterion output'
Assert-Contains $types 'ratioMarginMet: boolean' 'ratio criterion output'
Assert-Contains $domain 'absoluteMarginMet && ratioMarginMet' 'dual safe criterion'
Assert-Contains $domain 'input.doubleSuction ? input.flow / 2 : input.flow' 'double-suction flow correction'
Assert-Contains $domain "code: 'LOW_ABSOLUTE_NPSH_MARGIN'" 'absolute-margin warning'
Assert-Contains $domain "code: 'LOW_NPSH_RATIO'" 'ratio warning'
Assert-Contains $domain "code: 'SUCTION_SPECIFIC_SPEED_SOURCE_PARTIAL'" 'specific-speed source warning'
Assert-Contains $domain 'screening limit 252 source status partial' 'partial threshold source'
Assert-Contains $domain 'validateNonNegative(input.npsha' 'zero NPSHa acceptance'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('npsh-margin')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'requires both absolute margin and ratio criteria' 'dual-criterion regression'
Assert-Contains $tests 'half flow only for double-suction' 'double-suction regression'
Assert-Contains $tests 'accepts zero NPSHa as an unsafe physical input' 'zero boundary regression'

Write-Output 'npsh-margin contract audit passed: dual safety criteria, same-condition contract, double-suction flow correction, source-scoped specific-speed screening, decimal UI, actions, and regressions present'
