$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\convection_ht\ConvectionHtTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\convection_ht\ConvectionHtData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\convection_ht\ConvectionHt.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ConvectionHtPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\convection_ht\ConvectionHt.test.ets')
function Assert-Contains([string]$content, [string]$needle, [string]$name) { if (-not $content.Contains($needle)) { throw "Convection-ht contract missing ${name}: $needle" } }
function Assert-NotContains([string]$content, [string]$needle, [string]$name) { if ($content.Contains($needle)) { throw "Convection-ht contract contains forbidden ${name}: $needle" } }
Assert-Contains $types "'preset_typical' | 'manual'" 'coefficient source model'
Assert-Contains $types 'directionLabel: string' 'direction output'
Assert-Contains $types 'requiresDedicatedCorrelation: boolean' 'phase-change scope flag'
Assert-Contains $data "sourceStatus: 'partial'" 'preset source status'
Assert-Contains $domain "code: 'ZERO_HEAT_FLOW'" 'zero-duty behavior'
Assert-Contains $domain "code: 'PRESET_PROPERTY_MISMATCH'" 'preset integrity'
Assert-Contains $domain "code: 'UNKNOWN_PRESET'" 'unknown preset rejection'
Assert-Contains $domain "code: 'MANUAL_H_SOURCE_REQUIRED'" 'manual source warning'
Assert-Contains $domain "code: 'PHASE_CHANGE_CORRELATION_REQUIRED'" 'phase-change warning'
Assert-Contains $page "coefficientSource = 'manual'" 'manual UI state'
Assert-Contains $page 'private reverseTemperatureDifference' 'direction action'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page "toggleFavorite('convection-ht')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-NotContains $page '.align(Alignment.TopStart).height' 'duplicate root height chain'
Assert-Contains $tests 'accepts zero temperature difference as a zero-duty state' 'zero regression'
Assert-Contains $tests 'rejects false preset identity and unknown presets' 'preset integrity regression'
Assert-Contains $tests 'uses a strict high-heat-flux warning boundary' 'warning boundary regression'
Write-Output 'convection-ht contract audit passed: coefficient source, zero/signed duty, preset integrity, phase-change scope, decimal UI, direction action, stale state, and regressions present'
