$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_spec_lookup\PipeSpecLookup.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipeSpecLookupPage.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\standard_dn\StandardPipeData.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_spec_lookup\PipeSpecLookup.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Pipe specification contract missing ${name}: $needle"
  }
}

Assert-Contains $data "id: 'GB'" 'GB standard table'
Assert-Contains $data "id: 'HG'" 'HG standard table'
Assert-Contains $data "id: 'ASME'" 'ASME standard table'
if ([regex]::Matches($data, "sourceStatus: 'verified'").Count -lt 3) {
  throw 'Pipe specification tables must retain verified source status for GB, HG, and ASME.'
}
Assert-Contains $domain "input.searchType === 'dn'" 'DN lookup'
Assert-Contains $domain 'normalizeNps' 'NPS normalization'
Assert-Contains $domain '/^nps\s*/i' 'case-insensitive NPS prefix normalization'
Assert-Contains $domain '/\s*(in|inch|inches)\s*$/i' 'inch suffix normalization'
Assert-Contains $domain "code: 'NO_MATCH'" 'no-match warning'
Assert-Contains $domain "code: 'INVALID_DN'" 'DN validation'
Assert-Contains $domain "code: 'UNKNOWN_SCHEDULE'" 'schedule validation'
Assert-Contains $page 'private resetSelection' 'dependent selector reset'
Assert-Contains $page 'AppColors.brand' 'theme-aware mode action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "toggleFavorite('pipe-spec-lookup')" 'favorite action'
Assert-Contains $tests 'finds all GB DN50 records' 'GB reference regression'
Assert-Contains $tests 'finds ASME NPS 2 inch Sch40' 'ASME reference regression'
Assert-Contains $tests 'finds HG DN100 Sch40' 'HG reference regression'
Assert-Contains $tests 'normalizes a common NPS inch input before lookup' 'NPS normalization regression'
Assert-Contains $tests 'normalizes a fractional NPS input before lookup' 'fractional NPS regression'
Assert-Contains $tests 'rejects non-positive and fractional DN values' 'DN validation regression'
Assert-Contains $tests 'warns when no pipe spec matches' 'no-match regression'

Write-Output 'pipe specification contract audit passed: standards, normalization, selectors, validation, actions, and regressions present'
