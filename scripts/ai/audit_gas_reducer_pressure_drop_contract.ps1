$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\gas_reducer_pressure_drop\GasReducerPressureDropTypes.ets')
$domain = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\gas_reducer_pressure_drop\GasReducerPressureDrop.ets')
$page = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\GasReducerPressureDropPage.ets')
$tests = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\gas_reducer_pressure_drop\GasReducerPressureDrop.test.ets')
$registry = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\data\ToolRegistry.ets')
$shell = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\AppShell.ets')
$app = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'AppScope\app.json5')
$executableDomain = [regex]::Replace($domain, '/\*[\s\S]*?\*/', '')
$executableDomain = [regex]::Replace($executableDomain, '(?m)//.*$', '')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Gas-reducer contract missing ${name}: $needle"
  }
}

function Assert-Matches([string]$content, [string]$pattern, [string]$name) {
  if (-not [regex]::IsMatch($content, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
    throw "Gas-reducer contract missing ${name}: $pattern"
  }
}

Assert-Contains $types "'chlorine' | 'hydrogen' | 'oxygen'" 'hazardous gas types'
Assert-Contains $types "'mass-kg-h' | 'Nm3h-dry' | 'actual-m3h'" 'flow bases'
Assert-Contains $types "'dry' | 'saturated-rh' | 'extra-steam' | 'both'" 'humidity modes'
Assert-Contains $domain "code: 'WET_GAS_ESTIMATE'" 'wet-gas warning'
Assert-Contains $domain "code: 'HAZARDOUS_GAS'" 'hazardous-gas warning'
Assert-Matches $executableDomain "import\s*\{[^}]*\bbuildGasMixture\b[^}]*\}\s*from\s*'\.\./\.\./shared/gas_condition/GasCondition'" 'shared gas mixture import'
Assert-Matches $executableDomain 'function\s+mixtureForFlow\s*\([^)]*\)\s*:\s*GasReducerMixtureProperty\s*\{[\s\S]*?const\s+dryMass\s*=\s*dryMassFlowKgH\(input,\s*dry\);[\s\S]*?return\s+buildGasMixture\(\{[\s\S]*?dryMassFlowKgH\s*:\s*dryMass[\s\S]*?\}\);\s*\}' 'live shared gas mixture assignment'
Assert-Matches $executableDomain 'export\s+function\s+calculate\s*\([^)]*\)[\s\S]*?const\s+mixture\s*=\s*mixtureForFlow\(input,\s*inletPressure\);\s*const\s+massFlowKgH\s*=\s*mixture\.totalMassFlowKgH;[\s\S]*?const\s+result\s*=\s*calculateStage\(stage,\s*index,\s*pressure,\s*mixture,\s*massFlowKgH\);' 'balanced total mass assignment and stage call in calculate'
Assert-Matches $executableDomain 'function\s+calculateStage\s*\([^)]*massFlowKgH[^)]*\)[\s\S]*?const\s+aResult\s*=\s*modelA\(geometry,\s*mixture,\s*massFlowKgH,\s*inletPressure\);\s*const\s+bResult\s*=\s*modelB\(geometry,\s*mixture,\s*massFlowKgH,\s*inletPressure\);' 'same balanced mass passed to Model A and Model B'
Assert-Matches $executableDomain 'export\s+function\s+calculate\s*\([^)]*\)[\s\S]*?const\s+totalA\s*=\s*stageResults\.reduce\([^;]*stage\.modelA\.deltaP[^;]*;\s*const\s+totalB\s*=\s*stageResults\.reduce\([^;]*stage\.modelB\.deltaP[^;]*;' 'live Model A/B total assignments in calculate'
Assert-Contains $domain 'Peng-Robinson/Sutherland' 'property-model disclosure'
Assert-Contains $page "toggleFavorite('gas-reducer-pressure-drop')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $page 'FormulaTrace' 'formula trace'
Assert-Contains $tests '0.00038478982072831514' 'corrected base frozen golden vector'
Assert-Contains $tests 'relativeHumidityWaterKgH' 'humid mass balance regression'
Assert-Contains $tests 'massFlowKgH < 20' 'unit-scale regression guard'
Assert-Contains $tests 'preserves the shared total-pressure condensation diagnosis' 'total-pressure two-phase regression'
Assert-Contains $tests 'preserves the shared combined-steam saturation diagnosis' 'combined-steam two-phase regression'
Assert-Contains $registry "'gas-reducer-pressure-drop'" 'tool registry entry'
Assert-Contains $shell "'gas-reducer-pressure-drop'" 'application route'
Assert-Contains $app '"versionCode": 3' 'release version code'
Assert-Contains $app '"versionName": "2.1.0"' 'release version name'

Write-Output 'gas-reducer-pressure-drop contract audit passed: live shared wet-gas mass assignment feeds both models, numerical regressions, safety diagnoses, ArkUI actions, route, and 2.1.0 metadata present'
