$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\npsha\NpshaTypes.ets')
$data = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\npsha\NpshaData.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\npsha\Npsha.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\NpshaPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\npsha\Npsha.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "NPSHa contract missing ${name}: $needle" }
}

Assert-Contains $types 'presetKey: string' 'preset identity'
Assert-Contains $types 'fluidTemperature: number' 'property temperature'
Assert-Contains $types 'absoluteMarginMet: boolean' 'absolute-margin output'
Assert-Contains $types 'ratioMarginMet: boolean' 'ratio-margin output'
Assert-Contains $data "sourceStatus: 'source_required'" 'custom source status'
Assert-Contains $domain "code: 'PRESET_TEMPERATURE_MISMATCH'" 'temperature applicability guard'
Assert-Contains $domain "preset.key === 'custom' ? input.density : preset.density" 'built-in density integrity'
Assert-Contains $domain "preset.key === 'custom' ? input.vaporPressure : preset.vaporPressure" 'built-in vapor-pressure integrity'
Assert-Contains $domain 'absoluteMarginMet && ratioMarginMet' 'conservative dual criterion'
Assert-Contains $domain "code: 'CUSTOM_PROPERTY_SOURCE_REQUIRED'" 'custom-source warning'
Assert-Contains $domain 'UPSTREAM_FREE_SURFACE_PRESSURE_BASIS' 'pressure measurement contract'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private markCustom' 'custom preset transition'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('npsha')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'requires both absolute margin and ratio criteria' 'dual-criterion regressions'
Assert-Contains $tests 'normalizes built-in preset properties' 'preset-integrity regression'
Assert-Contains $tests 'rejects preset temperature mismatch and unknown preset' 'preset validation regressions'

Write-Output 'npsha contract audit passed: measurement basis, temperature-scoped presets, source status, dual safety criteria, decimal UI, state/actions, and regressions present'
