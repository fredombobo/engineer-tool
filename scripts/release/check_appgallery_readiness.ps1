param(
  [switch]$StrictRelease,
  [string]$SignedAppPath = '',
  [string]$HapSignToolPath = '',
  [string]$JavaPath = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$items = New-Object System.Collections.Generic.List[object]
$releaseVerifierPath = Join-Path $PSScriptRoot 'HarmonyReleaseVerifier.ps1'
. $releaseVerifierPath

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Security

function Add-Check {
  param(
    [Parameter(Mandatory=$true)][string]$Status,
    [Parameter(Mandatory=$true)][string]$Item,
    [Parameter(Mandatory=$true)][string]$Evidence,
    [Parameter(Mandatory=$true)][string]$NextAction
  )
  $items.Add([pscustomobject]@{
    status = $Status
    item = $Item
    evidence = $Evidence
    nextAction = $NextAction
  })
}

function Read-Json {
  param([string]$Path)
  return (Get-Content -Raw -LiteralPath $Path -Encoding UTF8 | ConvertFrom-Json)
}

function Get-ImageSize {
  param([string]$Path)
  $image = [System.Drawing.Image]::FromFile($Path)
  try {
    return [pscustomobject]@{
      width = $image.Width
      height = $image.Height
    }
  } finally {
    $image.Dispose()
  }
}

function Test-TextHasTodo {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    return $true
  }
  $text = Get-Content -Raw -LiteralPath $Path -Encoding UTF8
  $mustFill = -join ([int[]](0x5FC5,0x987B,0x586B,0x5199) | ForEach-Object { [char]$_ })
  $pendingFill = -join ([int[]](0x5F85,0x586B,0x5199) | ForEach-Object { [char]$_ })
  return (($text -match 'TODO|TBD|replace-with') -or $text.Contains($mustFill) -or $text.Contains($pendingFill))
}

function Test-TextHasHttpLink {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    return $false
  }
  $text = Get-Content -Raw -LiteralPath $Path -Encoding UTF8
  return ($text -match 'https?://')
}

function Test-TextHasPlaceholderPrivacyUrl {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    return $false
  }
  $text = Get-Content -Raw -LiteralPath $Path -Encoding UTF8
  $mustFill = -join ([int[]](0x5FC5,0x987B,0x586B,0x5199) | ForEach-Object { [char]$_ })
  return (($text -match 'your-domain\.example|example\.com|placeholder|replace-with|placeholder-url') -or $text.Contains($mustFill))
}

function Safe-GetProperty {
  param(
    [Parameter(Mandatory=$true)] [object]$Obj,
    [Parameter(Mandatory=$true)] [string]$Name
  )
  if ($null -eq $Obj) {
    return $null
  }
  if ($Obj.PSObject.Properties.Name -contains $Name) {
    return $Obj.$Name
  }
  return $null
}

function Get-SigningConfigProfilePath {
  param([Parameter(Mandatory=$true)] [object]$Config)
  if ($null -eq $Config) {
    return $null
  }

  if ($Config.PSObject.Properties.Name -contains 'material') {
    $material = $Config.material
    if ($material.PSObject.Properties.Name -contains 'profile') {
      return $material.profile
    }
  }

  if ($Config.PSObject.Properties.Name -contains 'profile') {
    return $Config.profile
  }

  return $null
}

$appJsonPath = Join-Path $root 'AppScope\app.json5'
$stringsPath = Join-Path $root 'entry\src\main\resources\base\element\string.json'
$moduleJsonPath = Join-Path $root 'entry\src\main\module.json5'
$buildProfilePath = Join-Path $root 'build-profile.json5'
$featuresPath = Join-Path $root 'docs\harness\FEATURES.json'
$hapPath = Join-Path $root 'entry\build\default\outputs\default\entry-default-unsigned.hap'
$signedHapPath = Join-Path $root 'entry\build\default\outputs\default\entry-default-signed.hap'
$iconDir = Join-Path $root 'assets\appgallery\icons'
$screenshotDir = Join-Path $root 'assets\appgallery\screenshots\upload-ready-2.1.0-industrial-blue-1080x1920'
$officialSourcesPath = Join-Path $root 'docs\release\appgallery\OFFICIAL_SOURCES.md'
$storeListingPath = Join-Path $root 'docs\release\appgallery\STORE_LISTING.zh-CN.md'
$privacyPath = Join-Path $root 'docs\release\appgallery\PRIVACY_POLICY_DRAFT.md'
$privacyLabelPath = Join-Path $root 'docs\release\appgallery\PRIVACY_LABEL_WORKSHEET.md'
$signingPlanPath = Join-Path $root 'docs\release\appgallery\SIGNING_AND_PACKAGE_PLAN.md'
$screenshotPlanPath = Join-Path $root 'docs\release\appgallery\SCREENSHOT_CAPTURE_MATRIX.md'
$smokeResultsPath = Join-Path $root 'docs\release\appgallery\runtime-smoke-results.md'
$inspectSigningScriptPath = Join-Path $PSScriptRoot 'inspect_harmony_signing_materials.ps1'

$appJson = Read-Json $appJsonPath
$strings = Read-Json $stringsPath
$moduleJson = Read-Json $moduleJsonPath
$buildProfile = Read-Json $buildProfilePath
$features = Read-Json $featuresPath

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
$expectedFeatureIds = @($expectedToolIds | ForEach-Object { "$_-v1" })

$expectedAppName = -join ([int[]](0x5DE5,0x7A0B,0x8BA1,0x7B97,0x5DE5,0x5177,0x7BB1) | ForEach-Object { [char]$_ })
$appName = ($strings.string | Where-Object { $_.name -eq 'app_name' }).value
if ($appName -eq $expectedAppName) {
  Add-Check 'PASS' 'app name resource' $appName 'no action'
} else {
  Add-Check 'FAIL' 'app name resource' $appName 'set final Chinese app name'
}

if ($appJson.app.bundleName -eq 'engineering.tool.calculationb') {
  Add-Check 'PASS' 'bundle name' $appJson.app.bundleName 'confirm the same APP ID in AGC'
} else {
  Add-Check 'FAIL' 'bundle name' $appJson.app.bundleName 'match AGC APP ID'
}

$requestedPermissions = @()
if ($moduleJson.module.PSObject.Properties.Name -contains 'requestPermissions') {
  $requestedPermissions = @($moduleJson.module.requestPermissions)
}
if ($requestedPermissions.Count -eq 0) {
  Add-Check 'PASS' 'sensitive permissions' 'no requestPermissions declared' 'keep AGC privacy labels aligned with actual permissions'
} else {
  Add-Check 'WARN' 'sensitive permissions' "$($requestedPermissions.Count) permission declaration(s)" 'review purpose strings and privacy labels'
}

$implementedToolFeatureCount = 0
$missingFeatureIds = New-Object System.Collections.Generic.List[string]
$extraFeatureIds = New-Object System.Collections.Generic.List[string]

$implementedFeatureSet = @{}
foreach ($feature in $features.features) {
  if ($feature.id -in $expectedFeatureIds -and $feature.status -match '^(implemented-skeleton|locally-closed)$') {
    $implementedToolFeatureCount++
  }
  if ($feature.id -in $expectedFeatureIds -and $feature.status -notmatch '^(implemented-skeleton|locally-closed)$') {
    $missingFeatureIds.Add($feature.id)
  }
}
foreach ($expectedId in $expectedFeatureIds) {
  if (-not ($features.features | Where-Object { $_.id -eq $expectedId -and $_.status -match '^(implemented-skeleton|locally-closed)$' })) {
    $missingFeatureIds.Add($expectedId)
  }
}

foreach ($feature in $features.features) {
  if ($feature.status -match '^(implemented-skeleton|locally-closed)$' -and ($expectedFeatureIds -notcontains $feature.id)) {
    $extraFeatureIds.Add($feature.id)
  }
}
$allowedExtraFeatureIds = @('tool-module-collapse-ui-v1')
$cleanExtraFeatureIds = @($extraFeatureIds | Where-Object { $_ -notin $allowedExtraFeatureIds })

if ($implementedToolFeatureCount -eq 56 -and $missingFeatureIds.Count -eq 0 -and $cleanExtraFeatureIds.Count -eq 0) {
  Add-Check 'PASS' 'tool coverage' "$implementedToolFeatureCount locally closed tool features" 'run emulator/device UI smoke'
} else {
  $coverageDetails = "implemented=$implementedToolFeatureCount, missing=$($missingFeatureIds.Count), extra=$($cleanExtraFeatureIds.Count)"
  Add-Check 'FAIL' 'tool coverage' $coverageDetails ('mark only tool features as locally-closed or implemented-skeleton; ensure expected 56 tool features are implemented')
}

$iconSpecs = @(
  @{ file = 'app_icon_1024.png'; width = 1024; height = 1024 },
  @{ file = 'app_icon_216.png'; width = 216; height = 216 },
  @{ file = 'app_icon_foreground_1024.png'; width = 1024; height = 1024 },
  @{ file = 'app_icon_background_1024.png'; width = 1024; height = 1024 }
)
foreach ($spec in $iconSpecs) {
  $file = $spec.file
  $path = Join-Path $iconDir $file
  if (Test-Path -LiteralPath $path) {
    $size = Get-ImageSize $path
    $expected = "$($spec.width)x$($spec.height)"
    $actual = "$($size.width)x$($size.height)"
    if (($size.width -eq $spec.width) -and ($size.height -eq $spec.height)) {
      Add-Check 'PASS' "icon asset $file" $actual 'review against official visual asset spec before upload'
    } else {
      Add-Check 'FAIL' "icon asset $file" $actual "regenerate as $expected"
    }
  } else {
    Add-Check 'FAIL' "icon asset $file" $path 'run scripts/release/generate_appgallery_assets.ps1'
  }
}

$screenshots = @()
if (Test-Path -LiteralPath $screenshotDir) {
  $screenshots = @(Get-ChildItem -LiteralPath $screenshotDir -File -ErrorAction SilentlyContinue | Where-Object {
    $_.Extension.ToLowerInvariant() -in @('.png', '.jpg', '.jpeg')
  })
}
if ($screenshots.Count -ge 3 -and $screenshots.Count -le 5) {
  $invalidScreenshots = @($screenshots | Where-Object {
    $size = Get-ImageSize $_.FullName
    $size.width -ne 1080 -or $size.height -ne 1920
  })
  if ($invalidScreenshots.Count -eq 0) {
    Add-Check 'PASS' '2.1.0 industrial-blue screenshots' "$($screenshots.Count) screenshots at 1080x1920" 'visually confirm the images come from the final signed 2.1.0 package'
  } else {
    Add-Check 'FAIL' '2.1.0 industrial-blue screenshots' "$($invalidScreenshots.Count) image(s) are not 1080x1920" 'recapture or resize without distortion'
  }
} else {
  Add-Check 'FAIL' '2.1.0 industrial-blue screenshots' "$($screenshots.Count) screenshots" 'capture 3 to 5 real 1080x1920 screenshots from the final 2.1.0 package'
}

if (Test-Path -LiteralPath $smokeResultsPath) {
  $smokeText = Get-Content -Raw -LiteralPath $smokeResultsPath -Encoding UTF8
  $latestStatus = [regex]::Match($smokeText, '(?im)^Status:\s*([^\r\n]+)')
  if ($latestStatus.Success -and $latestStatus.Groups[1].Value.Trim().TrimEnd('.').ToLowerInvariant() -eq 'passed') {
    Add-Check 'PASS' 'runtime smoke evidence' $smokeResultsPath 'keep screenshots and notes with release artifacts'
  } else {
    Add-Check 'FAIL' 'runtime smoke evidence' 'not passed' 'run the reviewer interaction matrix, then all 56 tools on a HarmonyOS 6.1 API 23/24 device'
  }
} else {
  Add-Check 'FAIL' 'runtime smoke evidence' $smokeResultsPath 'record real smoke results'
}

$signingConfigs = @()
if ($buildProfile.PSObject.Properties.Name -contains 'app' -and
    $buildProfile.app.PSObject.Properties.Name -contains 'signingConfigs') {
  $signingConfigs = @($buildProfile.app.signingConfigs)
}

if ($signingConfigs.Count -eq 0) {
  Add-Check 'WARN' 'release signing config' 'signing material is externalized from source control' 'bind the AGC release profile and local keystore in DevEco/CI only when producing the upload package'
  } else {
    $hasReleaseProfile = $false
    foreach ($config in $signingConfigs) {
      if ($null -eq $config) {
        continue
      }
    $configName = if ([string]::IsNullOrWhiteSpace((Safe-GetProperty -Obj $config -Name 'name'))) { 'unnamed' } else { Safe-GetProperty -Obj $config -Name 'name' }
    $configProfilePath = Get-SigningConfigProfilePath -Config $config
    if ([string]::IsNullOrWhiteSpace($configProfilePath)) {
      Add-Check 'WARN' "release signing config ($configName)" 'profile path missing in build-profile.json5' 'set profile field to AGC Release Profile .p7b'
      continue
    }
    if (-not (Test-Path -LiteralPath $configProfilePath)) {
      Add-Check 'WARN' "release signing config ($configName)" "profile not found: $configProfilePath" 'copy profile from AGC to local secure path and update build-profile.json5'
      continue
    }
    $result = Test-ReleaseProfileMatch -ProfilePath $configProfilePath -ExpectedBundleName $appJson.app.bundleName
    if ($result.status -eq 'PASS') {
      Add-Check 'PASS' ("release signing config ($configName)") $result.evidence $result.nextAction
      $hasReleaseProfile = $true
    } elseif ($result.status -eq 'FAIL' -and $result.summary -eq 'type=debug') {
      Add-Check 'WARN' "release signing config ($configName)" $result.summary 'replace with AGC release profile (.p7b) for submission'
    } else {
      Add-Check $result.status "release signing config ($configName)" $result.summary $result.nextAction
    }
  }
  if (-not $hasReleaseProfile) {
    Add-Check 'WARN' 'release signing config' 'release AGC profile check is not fully passed' 'align build-profile.json5 and keystore/private key with release profile'
  }
}

if ($StrictRelease) {
  if ([string]::IsNullOrWhiteSpace($SignedAppPath)) {
    Add-Check 'FAIL' 'signed APP verification' 'no -SignedAppPath was supplied' `
      'pass the exact formal release-signed .app path; an unsigned or signed HAP is not an AppGallery upload package'
  } else {
    $resolvedHapSignToolPath = Resolve-HapSignToolPath -RequestedPath $HapSignToolPath
    $resolvedJavaPath = Resolve-HarmonyJavaPath -RequestedPath $JavaPath
    if ($null -eq $resolvedHapSignToolPath) {
      Add-Check 'FAIL' 'signed APP verification' 'hap-sign-tool is unavailable' `
        'install DevEco signing tools or pass -HapSignToolPath explicitly'
    } elseif ($null -eq $resolvedJavaPath) {
      Add-Check 'FAIL' 'signed APP verification' 'Java runtime for hap-sign-tool is unavailable' `
        'install DevEco Studio JBR or pass -JavaPath explicitly'
    } else {
      $signedAppResult = Test-HarmonySignedApp -SignedAppPath $SignedAppPath `
        -ExpectedBundleName $appJson.app.bundleName -ExpectedVersionName $appJson.app.versionName `
        -ExpectedVersionCode $appJson.app.versionCode -HapSignToolPath $resolvedHapSignToolPath `
        -JavaPath $resolvedJavaPath
      Add-Check $signedAppResult.status 'signed APP verification' $signedAppResult.summary $signedAppResult.nextAction
    }
  }
} elseif (-not [string]::IsNullOrWhiteSpace($SignedAppPath)) {
  $resolvedHapSignToolPath = Resolve-HapSignToolPath -RequestedPath $HapSignToolPath
  $resolvedJavaPath = Resolve-HarmonyJavaPath -RequestedPath $JavaPath
  if (($null -eq $resolvedHapSignToolPath) -or ($null -eq $resolvedJavaPath)) {
    Add-Check 'FAIL' 'signed APP verification' 'verification tools are unavailable for the supplied APP' `
      'install DevEco signing tools or pass -HapSignToolPath and -JavaPath explicitly'
  } else {
    $signedAppResult = Test-HarmonySignedApp -SignedAppPath $SignedAppPath `
      -ExpectedBundleName $appJson.app.bundleName -ExpectedVersionName $appJson.app.versionName `
      -ExpectedVersionCode $appJson.app.versionCode -HapSignToolPath $resolvedHapSignToolPath `
      -JavaPath $resolvedJavaPath
    Add-Check $signedAppResult.status 'signed APP verification' $signedAppResult.summary $signedAppResult.nextAction
  }
} elseif (Test-Path -LiteralPath $signedHapPath) {
  Add-Check 'WARN' 'package artifact' $signedHapPath `
    'a signed HAP is useful for development, but strict release requires a verified formal .app'
} elseif (Test-Path -LiteralPath $hapPath) {
  Add-Check 'WARN' 'package artifact' $hapPath `
    'unsigned HAP proves build only; strict release requires a verified formal .app'
} else {
  Add-Check 'WARN' 'package artifact' 'no local package artifact' `
    'build for development, or use -StrictRelease -SignedAppPath for the final submission gate'
}

if (Test-Path -LiteralPath $privacyPath) {
  if ((Test-TextHasTodo -Path $privacyPath) -or -not (Test-TextHasHttpLink -Path $privacyPath) -or (Test-TextHasPlaceholderPrivacyUrl -Path $privacyPath)) {
    Add-Check 'FAIL' 'privacy policy' 'draft has placeholders or missing final URL' 'publish final URL and replace with AGC-hosted privacy policy'
  } else {
    Add-Check 'PASS' 'privacy policy' $privacyPath 'confirm the same text is configured in AGC'
  }
} else {
  Add-Check 'FAIL' 'privacy policy' $privacyPath 'add privacy policy draft and AGC configuration record'
}

if (Test-Path -LiteralPath $privacyLabelPath) {
  if (Test-TextHasTodo $privacyLabelPath) {
    Add-Check 'FAIL' 'privacy labels worksheet' 'contains TODO or unconfigured items' 'complete AGC privacy label worksheet'
  } else {
    Add-Check 'PASS' 'privacy labels worksheet' $privacyLabelPath 'copy verified answers into AGC'
  }
} else {
  Add-Check 'FAIL' 'privacy labels worksheet' $privacyLabelPath 'create AGC privacy label worksheet'
}

if (Test-Path -LiteralPath $storeListingPath) {
  if (Test-TextHasTodo $storeListingPath) {
    Add-Check 'WARN' 'store listing draft' 'contains draft markers' 'finalize AGC field text'
  } else {
    Add-Check 'PASS' 'store listing draft' $storeListingPath 'review field lengths in AGC'
  }
} else {
  Add-Check 'FAIL' 'store listing draft' $storeListingPath 'create listing draft'
}

foreach ($requiredDoc in @($officialSourcesPath, $signingPlanPath, $screenshotPlanPath)) {
  if (Test-Path -LiteralPath $requiredDoc) {
    Add-Check 'PASS' ('release doc ' + (Split-Path -Leaf $requiredDoc)) $requiredDoc 'keep synced with official AGC requirements'
  } else {
    Add-Check 'FAIL' ('release doc ' + (Split-Path -Leaf $requiredDoc)) $requiredDoc 'add release-readiness document'
  }
}

$hdcCandidates = @(
  'C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe',
  'C:\Users\13818\Documents\Codex\2026-06-04\d-codex-app\work\ohos-sdk-6.1\sdk\23\toolchains\hdc.exe',
  'C:\Users\13818\HarmonyOS\Sdk\openharmony\23\toolchains\hdc.exe',
  'C:\Users\13818\AppData\Local\Huawei\Sdk\openharmony\23\toolchains\hdc.exe',
  'C:\Users\13818\HarmonyOS\Sdk\openharmony\9\toolchains\hdc.exe',
  'C:\Users\13818\AppData\Local\Huawei\Sdk\openharmony\9\toolchains\hdc.exe'
)
$hdcPath = $null
foreach ($candidate in $hdcCandidates) {
  if (Test-Path -LiteralPath $candidate -PathType Leaf) {
    $hdcPath = $candidate
    break
  }
}

if ($null -ne $hdcPath) {
  $targets = & $hdcPath list targets
  if (($targets -join '').Trim() -eq '[Empty]') {
    Add-Check 'FAIL' 'Previewer/emulator/device smoke' '[Empty]' 'start DevEco Previewer, emulator, or connect device; then smoke all 56 tools'
  } else {
    Add-Check 'PASS' 'Previewer/emulator/device smoke' ($targets -join ', ') 'install and run HAP, save screenshots and smoke evidence'
  }
} else {
  Add-Check 'FAIL' 'hdc tool' ($hdcCandidates -join '; ') 'install or repair HarmonyOS SDK toolchains'
}

$items | Format-Table -AutoSize

$passCount = @($items | Where-Object { $_.status -eq 'PASS' }).Count
$warnCount = @($items | Where-Object { $_.status -eq 'WARN' }).Count
$failCount = @($items | Where-Object { $_.status -eq 'FAIL' }).Count
Write-Output "summary: pass=$passCount warn=$warnCount fail=$failCount"
if ($failCount -gt 0) {
  exit 1
}
