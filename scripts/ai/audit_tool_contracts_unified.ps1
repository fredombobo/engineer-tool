param(
  [string[]]$ToolIds
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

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

$existingContractScripts = Get-ChildItem -Path (Join-Path $root 'scripts\ai') -Filter 'audit_*_contract.ps1' | ForEach-Object {
  ($_.BaseName -replace '^audit_', '') -replace '_contract$', ''
}

if (-not $ToolIds -or $ToolIds.Count -eq 0) {
  $ToolIds = $expectedToolIds
}

$featuresPath = Join-Path $root 'docs\harness\FEATURES.json'
$registryPath = Join-Path $root 'entry\src\main\ets\data\ToolRegistry.ets'
$appShellPath = Join-Path $root 'entry\src\main\ets\ui\pages\AppShell.ets'
$features = Get-Content -Raw -LiteralPath $featuresPath | ConvertFrom-Json
$registryText = Get-Content -Raw -LiteralPath $registryPath
$appShellText = Get-Content -Raw -LiteralPath $appShellPath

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

function Assert-Contains([string]$content, [string]$needle, [string]$name, [string]$toolId) {
  if (-not $content.Contains($needle)) {
    throw "$toolId contract audit missing ${name}: $needle"
  }
}

  $failures = New-Object System.Collections.Generic.List[string]

foreach ($toolId in $ToolIds) {
  if ($expectedToolIds -notcontains $toolId) {
    $failures.Add("unknown toolId passed to audit: $toolId")
    continue
  }

  $featureId = "$toolId-v1"
  $feature = $features.features | Where-Object { $_.id -eq $featureId }
  if (-not $feature) {
    $failures.Add("$toolId missing FEATURES.json feature $featureId")
    continue
  }
  if ($feature.status -notmatch 'implemented|local|runtime|installed|device') {
    $failures.Add("$toolId status in FEATURES.json is non-implemented: $($feature.status)")
  }
  $toolContractIdCandidates = @($toolId -replace '-', '_')
  if ($toolId -eq 'media-property-query') {
    $toolContractIdCandidates += 'media_property'
  }
  if ($toolId -eq 'reynolds-number') {
    $toolContractIdCandidates += 'reynolds'
  }
  $hasDedicatedContract = $false
  foreach ($candidate in $toolContractIdCandidates) {
    if ($existingContractScripts -contains $candidate) {
      $hasDedicatedContract = $true
      break
    }
  }
  if (-not $hasDedicatedContract) {
    Write-Output "$toolId has no dedicated *_contract.ps1; unified contract audit active"
  }

  if (-not $registryText.Contains("'$toolId'")) {
    $failures.Add("$toolId missing ToolRegistry entry")
  }

  if (-not $appShellText.Contains("'$toolId'")) {
    $failures.Add("$toolId missing AppShell route")
  }

  $pageName = $pageFiles[$toolId]
  $pagePath = Join-Path (Join-Path $root 'entry\src\main\ets\ui\pages') $pageName
  if (-not (Test-Path -LiteralPath $pagePath)) {
    $failures.Add("$toolId missing page file $pageName")
    continue
  }
  $pageText = Get-Content -Raw -LiteralPath $pagePath

  $domainDirName = Get-DomainDirName $toolId
  $domainDir = Join-Path (Join-Path $root 'entry\src\main\ets\domain\tools') $domainDirName
  if (-not (Test-Path -LiteralPath $domainDir)) {
    $failures.Add("$toolId missing domain dir $domainDirName")
    continue
  }

  $testDir = Join-Path (Join-Path $root 'entry\src\ohosTest/ets/domain/tools') $domainDirName
  $testFiles = @()
  if (Test-Path -LiteralPath $testDir) {
    $testFiles = @(Get-ChildItem -LiteralPath $testDir -File -Filter '*.test.ets')
  }
  if ($testFiles.Count -eq 0) {
    $failures.Add("$toolId missing domain regression tests")
  } else {
    $testText = Get-Content -Raw -LiteralPath $testFiles[0].FullName
    Assert-Contains $testText "describe('" "regression describe block" $toolId
    Assert-Contains $testText "it(" "regression case" $toolId
  }

  Assert-Contains $pageText 'appStateStore.addHistory' 'history write'
  Assert-Contains $pageText 'toggleFavorite' 'favorite action'
  Assert-Contains $pageText 'ResultCard' 'result card'
  Assert-Contains $pageText 'FormulaTrace' 'trace card'
  if ($pageText -match 'TextInput\(' -and -not ($pageText -match 'InputType.NUMBER_DECIMAL')) {
    $failures.Add("$toolId has text inputs without NUMBER_DECIMAL")
  }
}

if ($failures.Count -gt 0) {
  $failures | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output "unified tool contract audit passed: $($ToolIds.Count) tools"
