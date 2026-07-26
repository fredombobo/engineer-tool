$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCvTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCvData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCv.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ControlValveCvPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\control_valve_cv\ControlValveCv.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Control-valve-cv contract missing ${name}: $needle"
  }
}

Assert-Contains $types 'fl?: number' 'liquid FL input'
Assert-Contains $types 'xT?: number' 'compressible xT input'
Assert-Contains $types 'sourceStatus: SourceStatus' 'preset source status'
Assert-Contains $data 'currently listed by ISA' 'current official listing note'
Assert-Contains $domain 'const dpMax = fl * fl * (input.p1 - ff * pv)' 'entered FL use'
Assert-Contains $domain 'input.xT as number' 'entered xT use'
Assert-Contains $domain "code: 'VALVE_COEFFICIENT_MANUFACTURER_DATA'" 'vendor coefficient warning'
Assert-Contains $domain "code: 'CUSTOM_MEDIUM_PROPERTIES'" 'custom property warning'
Assert-Contains $page 'presetModified ? undefined : this.currentPreset().id' 'preset integrity'
Assert-Contains $page '.value(this.presetModified ?' 'custom preset display'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('control-valve-cv')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'uses the entered FL for liquid choked-flow sizing' 'FL regression'
Assert-Contains $tests 'uses the entered xT for compressible choked-flow sizing' 'xT regression'
Assert-Contains $tests 'separates edited custom properties from hazardous presets' 'preset integrity regression'
Assert-Contains $tests 'rejects invalid valve coefficients and non-finite optional properties' 'validation regression'

Write-Output 'control-valve-cv contract audit passed: explicit FL/xT, preset integrity, decimal UI, stale-state clearing, actions, source scope, and regressions present'
