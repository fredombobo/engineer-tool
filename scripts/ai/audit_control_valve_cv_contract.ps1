$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCvTypes.ets')
$data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCvData.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\control_valve_cv\ControlValveCv.ets')
$gasCondition = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\shared\gas_condition\GasCondition.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\ControlValveCvPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\control_valve_cv\ControlValveCv.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Control-valve-cv contract missing ${name}: $needle"
  }
}

function Assert-Matches([string]$content, [string]$pattern, [string]$name) {
  if (-not [regex]::IsMatch($content, $pattern)) {
    throw "Control-valve-cv contract missing ${name}: $pattern"
  }
}

function Assert-NotMatches([string]$content, [string]$pattern, [string]$name) {
  if ([regex]::IsMatch($content, $pattern)) {
    throw "Control-valve-cv contract violates ${name}: $pattern"
  }
}

$airLabel = ([char]0x7A7A) + ([char]0x6C14)
$nitrogenLabel = ([char]0x6C2E) + ([char]0x6C14) + ' N' + ([char]0x2082)
$oxygenLabel = ([char]0x6C27) + ([char]0x6C14) + ' O' + ([char]0x2082)
$hydrogenLabel = ([char]0x6C22) + ([char]0x6C14) + ' H' + ([char]0x2082)
$chlorineLabel = ([char]0x6C2F) + ([char]0x6C14) + ' Cl' + ([char]0x2082)
$relativeHumidityLabel = ([char]0x76F8) + ([char]0x5BF9) + ([char]0x6E7F) + ([char]0x5EA6)
$extraSteamLabel = ([char]0x989D) + ([char]0x5916) + ([char]0x9971) + ([char]0x548C) + ([char]0x84B8) + ([char]0x6C7D)
$degreeC = ([char]0x00B0) + 'C'
$gasLabelOrder = "return ['$airLabel', '$nitrogenLabel', '$oxygenLabel', '$hydrogenLabel', '$chlorineLabel'];"

Assert-Contains $types 'fl?: number' 'liquid FL input'
Assert-Contains $types 'xT?: number' 'compressible xT input'
Assert-Contains $types 'sourceStatus: SourceStatus' 'preset source status'
Assert-Contains $types 'relativeHumidityPercent?: number' 'RH percent input'
Assert-Contains $types 'extraSteamKgH?: number' 'extra steam input'
Assert-Contains $data 'currently listed by ISA' 'current official listing note'
Assert-Contains $data "gasId: 'nitrogen'" 'nitrogen preset'
Assert-Contains $domain 'const dpMax = fl * fl * (input.p1 - ff * pv)' 'entered FL use'
Assert-Contains $domain 'input.xT as number' 'entered xT use'
Assert-Contains $domain 'buildGasMixture({' 'shared mixture call'
Assert-Contains $domain "code: 'VALVE_COEFFICIENT_MANUFACTURER_DATA'" 'vendor coefficient warning'
Assert-Contains $domain "code: 'WET_CHLORINE_CORROSION'" 'wet chlorine warning'
Assert-Contains $gasCondition 'const totalMassFlow = input.dryMassFlowKgH + relativeHumidityWaterMass + extraSteamMass' 'mass balance'
Assert-Contains $page ("'" + $airLabel + "'") 'air selector label'
Assert-Contains $page ("'" + $nitrogenLabel + "'") 'nitrogen selector label'
Assert-Contains $page ("'" + $oxygenLabel + "'") 'oxygen selector label'
Assert-Contains $page ("'" + $hydrogenLabel + "'") 'hydrogen selector label'
Assert-Contains $page ("'" + $chlorineLabel + "'") 'chlorine selector label'
Assert-Contains $page $gasLabelOrder 'five-gas selector order'
Assert-Contains $page "if (this.gasIndex === 1) return 'nitrogen';" 'gas index 1 nitrogen mapping'
Assert-Contains $page "if (this.gasIndex === 2) return 'oxygen';" 'gas index 2 oxygen mapping'
Assert-Contains $page "if (this.gasIndex === 3) return 'hydrogen';" 'gas index 3 hydrogen mapping'
Assert-Contains $page "if (this.gasIndex === 4) return 'chlorine';" 'gas index 4 chlorine mapping'
Assert-Contains $page "return 'air';" 'gas index 0 air fallback mapping'
Assert-Contains $page 'input.gasId = this.gasId()' 'fixed gas ID input'
Assert-Contains $page 'private requiredNumber(text: string): number' 'required-number parser'
Assert-Contains $page 'text.trim().length > 0 ? Number(text) : Number.NaN' 'required-number blank guard'
Assert-Contains $page 'this.requiredNumber(this.temperatureCText)' 'required Celsius mapping'
Assert-Contains $page 'this.requiredNumber(this.relativeHumidityText)' 'required RH mapping'
Assert-Contains $page 'this.requiredNumber(this.extraSteamText)' 'required extra-steam mapping'
Assert-Matches $page 'private switchPhase\(nextPhase: FluidPhase\): void \{\s*if \(nextPhase === this\.phase\) \{\s*return;\s*\}' 'same-phase no-op'
Assert-Contains $page "if (this.phase === 'steam')" 'steam-only editable MW and k card'
Assert-Contains $page ("'" + $degreeC + "'") 'Celsius gas temperature UI'
Assert-Contains $page ("'" + $relativeHumidityLabel + "'") 'relative humidity UI'
Assert-Contains $page ("'" + $extraSteamLabel + "'") 'extra steam UI'
Assert-Contains $page 'this.relativeHumidityText' 'conditional RH state'
Assert-Contains $page 'this.extraSteamText' 'conditional extra steam state'
Assert-Contains $page 'relativeHumidityPercent' 'RH percent input mapping'
Assert-Contains $page 'extraSteamKgH' 'extra steam input mapping'
Assert-Contains $page 'private humidityMode(): GasHumidityMode' 'humidity mode mapping'
Assert-NotMatches $page 'private applyPreset\(index: number\): void \{[\s\S]*?this\.humidityIndex\s*=\s*0;[\s\S]*?private switchPhase' 'gas preset must preserve the selected humidity mode'
Assert-Contains $page "field: 'calculation'" 'calculation exception handling'
Assert-Contains $page '.value(this.presetModified ?' 'custom preset display'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('control-valve-cv')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'uses the entered FL for liquid choked-flow sizing' 'FL regression'
Assert-Contains $tests 'uses the entered xT for compressible choked-flow sizing' 'xT regression'
Assert-Contains $tests 'rejects invalid valve coefficients and non-finite optional properties' 'validation regression'

Write-Output 'control-valve-cv contract audit passed: shared wet-gas core, fixed five-gas IDs, Celsius/RH/extra-steam UI, mass balance, exception safety, FL/xT, stale-state clearing, actions, and regressions present'
