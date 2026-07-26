$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\compressed_air_receiver\CompressedAirReceiverTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\compressed_air_receiver\CompressedAirReceiverData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\compressed_air_receiver\CompressedAirReceiver.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\CompressedAirReceiverPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\compressed_air_receiver\CompressedAirReceiver.test.ets')
$review = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'docs\harness\reviews\COMPRESSED_AIR_RECEIVER_ENGINEERING_REVIEW.md')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) { throw "Compressed-air-receiver contract missing ${name}: $needle" }
}

Assert-Contains $types "'available_storage' | 'receiver_size' | 'pressure_decay_leak'" 'three calculation modes'
Assert-Contains $types 'standardPressure: number' 'explicit standard pressure'
Assert-Contains $data "COMPRESSED_AIR_SOURCE_STATUS = 'partial'" 'partial source status'
Assert-Contains $domain 'receiverVolume * pressureDifference / input.standardPressure * temperatureFactor' 'storage equation'
Assert-Contains $domain 'standardVolume * input.standardPressure / pressureDifference / temperatureFactor' 'receiver sizing inverse'
Assert-Contains $domain 'standardVolume / (duration / 60)' 'pressure-decay leak equation'
Assert-Contains $domain "code: 'PRESSURE_ORDER_INVALID'" 'pressure order validation'
Assert-Contains $domain "code: 'CUSTOM_STANDARD_STATE'" 'custom standard-state warning'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'getSelectArrowModifier' 'themed mode selector'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('compressed-air-receiver')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page "code: 'ABSOLUTE_PRESSURE_SCOPE'" 'absolute-pressure UI warning'
Assert-Contains $tests 'calculates available standard storage' 'storage regression'
Assert-Contains $tests 'sizes a receiver from standard demand and duration' 'sizing regression'
Assert-Contains $tests 'estimates isolated pressure-decay leakage' 'leak regression'
Assert-Contains $review 'No pressure-vessel mechanical sizing' 'mechanical-design exclusion'

Write-Output 'compressed-air-receiver contract audit passed: storage, sizing, leak screening, absolute-pressure scope, themed UI, actions, review, and regressions present'
