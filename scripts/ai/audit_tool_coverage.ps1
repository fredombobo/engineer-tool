Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')

$expectedToolIds = @(
  'unit-converter',
  'concentration-converter',
  'media-property-query',
  'pipe-spec-lookup',
  'gas-density',
  'solution-preparation',
  'ph-calculator',
  'pipe-diameter-calculation',
  'standard-dn-recommend',
  'reynolds-number',
  'velocity-reference',
  'pipe-pressure-drop',
  'gas-reducer-pressure-drop',
  'fitting-resistance',
  'gravity-flow',
  'hydraulic-gradient',
  'pipe-wall-thickness',
  'pipe-thermal-expansion',
  'pipe-series-parallel',
  'water-hammer',
  'compressed-air-receiver',
  'pump-power',
  'pump-head',
  'head-pressure',
  'npsha',
  'pump-affinity',
  'fan-power',
  'npsh-margin',
  'pump-system-curve',
  'three-phase-power',
  'vertical-tank',
  'horizontal-tank',
  'spherical-tank',
  'rectangular-tank',
  'tank-wall-thickness',
  'control-valve-cv',
  'choked-flow',
  'orifice-meter',
  'safety-valve-relief',
  'prv-sizing',
  'humid-air-properties',
  'heat-conduction',
  'convection-ht',
  'exchanger-area',
  'lmtd-calc',
  'ntu-effectiveness',
  'insulation-thickness',
  'ht-coefficient-lookup',
  'fin-tube-ht',
  'heat-loss',
  'lmtd-correction',
  'radiation-ht',
  'saturated-steam',
  'superheated-steam',
  'steam-consumption',
  'condensate-load'
)

$pageFiles = @{
  'unit-converter' = 'UnitConverterPage.ets'
  'concentration-converter' = 'ConcentrationConverterPage.ets'
  'media-property-query' = 'MediaPropertyPage.ets'
  'pipe-spec-lookup' = 'PipeSpecLookupPage.ets'
  'gas-density' = 'GasDensityPage.ets'
  'solution-preparation' = 'SolutionPreparationPage.ets'
  'ph-calculator' = 'PhCalculatorPage.ets'
  'pipe-diameter-calculation' = 'PipeDiameterPage.ets'
  'standard-dn-recommend' = 'StandardDNPage.ets'
  'reynolds-number' = 'ReynoldsNumberPage.ets'
  'velocity-reference' = 'VelocityReferencePage.ets'
  'pipe-pressure-drop' = 'PipePressureDropPage.ets'
  'gas-reducer-pressure-drop' = 'GasReducerPressureDropPage.ets'
  'fitting-resistance' = 'FittingResistancePage.ets'
  'gravity-flow' = 'GravityFlowPage.ets'
  'hydraulic-gradient' = 'HydraulicGradientPage.ets'
  'pipe-wall-thickness' = 'PipeWallThicknessPage.ets'
  'pipe-thermal-expansion' = 'PipeThermalExpansionPage.ets'
  'pipe-series-parallel' = 'PipeSeriesParallelPage.ets'
  'water-hammer' = 'WaterHammerPage.ets'
  'compressed-air-receiver' = 'CompressedAirReceiverPage.ets'
  'pump-power' = 'PumpPowerPage.ets'
  'pump-head' = 'PumpHeadPage.ets'
  'head-pressure' = 'HeadPressurePage.ets'
  'npsha' = 'NpshaPage.ets'
  'pump-affinity' = 'PumpAffinityPage.ets'
  'fan-power' = 'FanPowerPage.ets'
  'npsh-margin' = 'NpshMarginPage.ets'
  'pump-system-curve' = 'PumpSystemCurvePage.ets'
  'three-phase-power' = 'ThreePhasePowerPage.ets'
  'vertical-tank' = 'VerticalTankPage.ets'
  'horizontal-tank' = 'HorizontalTankPage.ets'
  'spherical-tank' = 'SphericalTankPage.ets'
  'rectangular-tank' = 'RectangularTankPage.ets'
  'tank-wall-thickness' = 'TankWallThicknessPage.ets'
  'control-valve-cv' = 'ControlValveCvPage.ets'
  'choked-flow' = 'ChokedFlowPage.ets'
  'orifice-meter' = 'OrificeMeterPage.ets'
  'safety-valve-relief' = 'SafetyValveReliefPage.ets'
  'prv-sizing' = 'PrvSizingPage.ets'
  'humid-air-properties' = 'HumidAirPropertiesPage.ets'
  'heat-conduction' = 'HeatConductionPage.ets'
  'convection-ht' = 'ConvectionHtPage.ets'
  'exchanger-area' = 'ExchangerAreaPage.ets'
  'lmtd-calc' = 'LmtdCalcPage.ets'
  'ntu-effectiveness' = 'NtuEffectivenessPage.ets'
  'insulation-thickness' = 'InsulationThicknessPage.ets'
  'ht-coefficient-lookup' = 'HtCoefficientLookupPage.ets'
  'fin-tube-ht' = 'FinTubeHtPage.ets'
  'heat-loss' = 'HeatLossPage.ets'
  'lmtd-correction' = 'LmtdCorrectionPage.ets'
  'radiation-ht' = 'RadiationHtPage.ets'
  'saturated-steam' = 'SaturatedSteamPage.ets'
  'superheated-steam' = 'SuperheatedSteamPage.ets'
  'steam-consumption' = 'SteamConsumptionPage.ets'
  'condensate-load' = 'CondensateLoadPage.ets'
}

function Get-DomainDirName {
  param([string]$ToolId)
  switch ($ToolId) {
    'pipe-diameter-calculation' { return 'pipe_diameter' }
    'standard-dn-recommend' { return 'standard_dn' }
    default { return ($ToolId -replace '-', '_') }
  }
}

function Test-TextContainsToolId {
  param(
    [string]$Text,
    [string]$ToolId
  )
  $escaped = [regex]::Escape($ToolId)
  return ($Text -match "'$escaped'")
}

$featuresPath = Join-Path $root 'docs\harness\FEATURES.json'
$registryPath = Join-Path $root 'entry\src\main\ets\data\ToolRegistry.ets'
$appShellPath = Join-Path $root 'entry\src\main\ets\ui\pages\AppShell.ets'
$features = Get-Content -Raw -LiteralPath $featuresPath -Encoding UTF8 | ConvertFrom-Json
$registryText = Get-Content -Raw -LiteralPath $registryPath -Encoding UTF8
$appShellText = Get-Content -Raw -LiteralPath $appShellPath -Encoding UTF8

$allowedNonToolFeatureIds = @(
  'tool-module-collapse-ui-v1'
)

$failures = New-Object System.Collections.Generic.List[string]

foreach ($toolId in $expectedToolIds) {
  $featureId = "$toolId-v1"
  $feature = $features.features | Where-Object { $_.id -eq $featureId }
  if (-not $feature) {
    $failures.Add("$toolId missing FEATURES.json entry")
  } elseif ($feature.status -notmatch '^(implemented-skeleton|locally-closed)$') {
    $failures.Add("$toolId feature status is $($feature.status)")
  }

  if (-not (Test-TextContainsToolId -Text $registryText -ToolId $toolId)) {
    $failures.Add("$toolId missing ToolRegistry entry")
  }

  if (-not (Test-TextContainsToolId -Text $appShellText -ToolId $toolId)) {
    $failures.Add("$toolId missing AppShell route")
  }

  $pagePath = Join-Path (Join-Path $root 'entry\src\main\ets\ui\pages') $pageFiles[$toolId]
  if (-not (Test-Path -LiteralPath $pagePath)) {
    $failures.Add("$toolId missing page file $($pageFiles[$toolId])")
  }

  $domainDir = Join-Path (Join-Path $root 'entry\src\main\ets\domain\tools') (Get-DomainDirName $toolId)
  if (-not (Test-Path -LiteralPath $domainDir)) {
    $failures.Add("$toolId missing domain dir $domainDir")
  } else {
    $domainFiles = @(Get-ChildItem -LiteralPath $domainDir -File -Filter '*.ets')
    if ($domainFiles.Count -eq 0) {
      $failures.Add("$toolId domain dir has no ArkTS files")
    }
  }

  $testDir = Join-Path (Join-Path $root 'entry\src\ohosTest\ets\domain\tools') (Get-DomainDirName $toolId)
  $tests = @()
  if (Test-Path -LiteralPath $testDir) {
    $tests = @(Get-ChildItem -LiteralPath $testDir -File -Filter '*.test.ets')
  }
  if ($tests.Count -eq 0) {
    $failures.Add("$toolId missing ohosTest source")
  }
}

$featureToolIds = @(
  $features.features |
    Where-Object { $_.status -match '^(implemented-skeleton|locally-closed)$' } |
    ForEach-Object { $_.id -replace '-v1$', '' }
)
$extraFeatures = @($featureToolIds | Where-Object { $expectedToolIds -notcontains $_ })
if ($extraFeatures.Count -gt 0) {
  $unexpectedFeatureIds = @()
  foreach ($feature in $extraFeatures) {
    $candidateId = "$feature-v1"
    if (-not $allowedNonToolFeatureIds.Contains($candidateId)) {
      $unexpectedFeatureIds += $candidateId
    }
  }
  if ($unexpectedFeatureIds.Count -gt 0) {
    $failures.Add('unexpected implemented features: ' + ($unexpectedFeatureIds -join ', '))
  }
}

if ($failures.Count -gt 0) {
  $failures | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output "tool coverage audit passed: $($expectedToolIds.Count) tools"
