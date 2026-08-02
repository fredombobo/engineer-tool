function New-HarmonyVerificationResult {
  param(
    [Parameter(Mandatory=$true)][string]$Status,
    [Parameter(Mandatory=$true)][string]$Summary,
    [Parameter(Mandatory=$true)][string]$Evidence,
    [Parameter(Mandatory=$true)][string]$NextAction
  )
  return [pscustomobject]@{
    status = $Status
    summary = $Summary
    evidence = $Evidence
    nextAction = $NextAction
  }
}

function Get-HarmonyOptionalProperty {
  param(
    [Parameter(Mandatory=$true)][object]$Object,
    [Parameter(Mandatory=$true)][string]$Name
  )
  if ($null -eq $Object) { return $null }
  if ($Object.PSObject.Properties.Name -contains $Name) { return $Object.$Name }
  return $null
}

function Test-ReleaseProfileMatch {
  param(
    [Parameter(Mandatory=$true)][string]$ProfilePath,
    [Parameter(Mandatory=$true)][string]$ExpectedBundleName
  )
  try {
    Add-Type -AssemblyName System.Security
    $cms = [System.Security.Cryptography.Pkcs.SignedCms]::new()
    $cms.Decode([System.IO.File]::ReadAllBytes($ProfilePath))
    $cms.CheckSignature($true)
    $profile = [System.Text.Encoding]::UTF8.GetString($cms.ContentInfo.Content) | ConvertFrom-Json

    if ($profile.type -ne 'release') {
      return New-HarmonyVerificationResult 'FAIL' "type=$($profile.type)" $ProfilePath `
        'replace with a release AGC profile (.p7b)'
    }

    $distributionType = Get-HarmonyOptionalProperty -Object $profile -Name 'app-distribution-type'
    if ($distributionType -ne 'app_gallery') {
      return New-HarmonyVerificationResult 'FAIL' "app-distribution-type=$($distributionType -join ',')" `
        $ProfilePath 'use an AppGallery distribution profile'
    }

    $bundleInfo = Get-HarmonyOptionalProperty -Object $profile -Name 'bundle-info'
    $bundleName = Get-HarmonyOptionalProperty -Object $bundleInfo -Name 'bundle-name'
    if ($bundleName -ne $ExpectedBundleName) {
      return New-HarmonyVerificationResult 'FAIL' "bundle-name=$bundleName" "expected $ExpectedBundleName" `
        'download matching profile from AGC'
    }

    $validity = Get-HarmonyOptionalProperty -Object $profile -Name 'validity'
    $notBeforeSeconds = Get-HarmonyOptionalProperty -Object $validity -Name 'not-before'
    $notAfterSeconds = Get-HarmonyOptionalProperty -Object $validity -Name 'not-after'
    if (($null -eq $notBeforeSeconds) -or ($null -eq $notAfterSeconds)) {
      return New-HarmonyVerificationResult 'FAIL' 'profile validity is missing' $ProfilePath `
        'download a complete AGC release profile'
    }
    $notBefore = [DateTimeOffset]::FromUnixTimeSeconds([int64]$notBeforeSeconds)
    $notAfter = [DateTimeOffset]::FromUnixTimeSeconds([int64]$notAfterSeconds)
    $now = [DateTimeOffset]::Now
    if (($now -lt $notBefore) -or ($now -gt $notAfter)) {
      return New-HarmonyVerificationResult 'FAIL' `
        "$($notBefore.ToString('yyyy-MM-dd HH:mm:ss zzz')) to $($notAfter.ToString('yyyy-MM-dd HH:mm:ss zzz'))" `
        $ProfilePath 'download a currently valid AGC release profile'
    }

    return New-HarmonyVerificationResult 'PASS' 'release app_gallery profile CMS signature and fields are valid' `
      $ProfilePath 'retain this profile with the verified signed APP evidence'
  } catch {
    return New-HarmonyVerificationResult 'FAIL' $_.Exception.Message $ProfilePath `
      'use an untampered AGC release profile with a valid CMS signature'
  }
}

function Resolve-HapSignToolPath {
  param([string]$RequestedPath = '')
  if (-not [string]::IsNullOrWhiteSpace($RequestedPath)) {
    if (Test-Path -LiteralPath $RequestedPath -PathType Leaf) {
      return (Resolve-Path -LiteralPath $RequestedPath).Path
    }
    return $null
  }

  $candidates = New-Object System.Collections.Generic.List[string]
  if (-not [string]::IsNullOrWhiteSpace($env:DEVECO_SDK_HOME)) {
    $candidates.Add((Join-Path $env:DEVECO_SDK_HOME 'default\openharmony\toolchains\lib\hap-sign-tool.jar'))
  }
  $candidates.Add('C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\lib\hap-sign-tool.jar')

  $localSdkRoot = Join-Path $env:LOCALAPPDATA 'Huawei\Sdk\openharmony'
  if (Test-Path -LiteralPath $localSdkRoot -PathType Container) {
    Get-ChildItem -LiteralPath $localSdkRoot -Directory -ErrorAction SilentlyContinue |
      Sort-Object Name -Descending |
      ForEach-Object {
        $candidates.Add((Join-Path $_.FullName 'toolchains\lib\hap-sign-tool.jar'))
      }
  }

  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return (Resolve-Path -LiteralPath $candidate).Path
    }
  }
  return $null
}

function Resolve-HarmonyJavaPath {
  param([string]$RequestedPath = '')
  if (-not [string]::IsNullOrWhiteSpace($RequestedPath)) {
    if (Test-Path -LiteralPath $RequestedPath -PathType Leaf) {
      return (Resolve-Path -LiteralPath $RequestedPath).Path
    }
    return $null
  }

  $candidates = New-Object System.Collections.Generic.List[string]
  $candidates.Add('C:\Program Files\Huawei\DevEco Studio\jbr\bin\java.exe')
  if (-not [string]::IsNullOrWhiteSpace($env:JAVA_HOME)) {
    $candidates.Add((Join-Path $env:JAVA_HOME 'bin\java.exe'))
  }
  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return (Resolve-Path -LiteralPath $candidate).Path
    }
  }

  $javaCommand = Get-Command java.exe -ErrorAction SilentlyContinue
  if ($null -ne $javaCommand) { return $javaCommand.Source }
  return $null
}

function Invoke-HapSignToolVerifyApp {
  param(
    [Parameter(Mandatory=$true)][string]$PackagePath,
    [Parameter(Mandatory=$true)][string]$ExpectedBundleName,
    [Parameter(Mandatory=$true)][string]$HapSignToolPath,
    [Parameter(Mandatory=$true)][string]$JavaPath,
    [Parameter(Mandatory=$true)][string]$OutputDirectory,
    [switch]$ZipInput,
    [switch]$RequireCodeSign
  )
  $safeName = [System.IO.Path]::GetFileNameWithoutExtension($PackagePath) -replace '[^A-Za-z0-9_.-]', '_'
  $outCertificate = Join-Path $OutputDirectory ($safeName + '-certificate.cer')
  $outProfile = Join-Path $OutputDirectory ($safeName + '-profile.p7b')
  $arguments = @(
    '-jar', $HapSignToolPath, 'verify-app',
    '-inFile', $PackagePath,
    '-outCertChain', $outCertificate,
    '-outProfile', $outProfile
  )
  if ($ZipInput) { $arguments += @('-inForm', 'zip') }

  $oldErrorActionPreference = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $toolOutput = @(& $JavaPath @arguments 2>&1 | ForEach-Object { "$_" })
    $toolExitCode = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $oldErrorActionPreference
  }
  $toolText = $toolOutput -join "`n"
  $requiredPatterns = @(
    'Find\s+Hap\s+Signing\s+Block\s+success',
    'Digest\s+verify\s+result:\s*true',
    'verify[- ]app\s+success'
  )
  if ($RequireCodeSign) { $requiredPatterns += 'verify\s+codesign\s+success' }
  $missingMarkers = @($requiredPatterns | Where-Object {
    -not [regex]::IsMatch($toolText, $_, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
  })

  if ($toolExitCode -ne 0) {
    return New-HarmonyVerificationResult 'FAIL' "hap-sign-tool verify-app exit=$toolExitCode" $PackagePath `
      'sign the package with the matching AppGallery release certificate/profile and retry verification'
  }
  if ($missingMarkers.Count -gt 0) {
    return New-HarmonyVerificationResult 'FAIL' `
      ('hap-sign-tool output omitted required signing-block/digest success markers: ' + ($missingMarkers -join ', ')) `
      $PackagePath 'use a supported hap-sign-tool and retain its complete verify-app output'
  }
  if (-not (Test-Path -LiteralPath $outCertificate -PathType Leaf) -or
      -not (Test-Path -LiteralPath $outProfile -PathType Leaf)) {
    return New-HarmonyVerificationResult 'FAIL' 'hap-sign-tool did not extract certificate/profile evidence' `
      $PackagePath 'rerun verify-app with writable evidence paths'
  }

  $profileResult = Test-ReleaseProfileMatch -ProfilePath $outProfile -ExpectedBundleName $ExpectedBundleName
  if ($profileResult.status -ne 'PASS') { return $profileResult }
  return New-HarmonyVerificationResult 'PASS' `
    'hap-sign-tool confirmed signing block and package digest; extracted release/app_gallery profile CMS is valid' `
    $PackagePath 'retain package SHA-256 and verify-app evidence with the release record'
}

function Get-HarmonyAppPackageMetadata {
  param([Parameter(Mandatory=$true)][string]$SignedAppPath)
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $archive = [System.IO.Compression.ZipFile]::OpenRead($SignedAppPath)
  try {
    $packInfoEntry = $archive.Entries | Where-Object {
      $_.FullName.Equals('pack.info', [System.StringComparison]::OrdinalIgnoreCase)
    } | Select-Object -First 1
    if ($null -eq $packInfoEntry) { throw 'APP pack.info is missing' }
    $hapEntries = @($archive.Entries | Where-Object {
      -not [string]::IsNullOrWhiteSpace($_.Name) -and $_.FullName.EndsWith('.hap', [System.StringComparison]::OrdinalIgnoreCase)
    })
    if ($hapEntries.Count -eq 0) { throw 'APP contains no HAP modules' }

    $reader = [System.IO.StreamReader]::new($packInfoEntry.Open(), [System.Text.Encoding]::UTF8)
    try {
      $packInfo = $reader.ReadToEnd() | ConvertFrom-Json
    } finally {
      $reader.Dispose()
    }
    $bundleName = [string]$packInfo.summary.app.bundleName
    $versionName = [string]$packInfo.summary.app.version.name
    $versionCode = [int64]$packInfo.summary.app.version.code
    if ([string]::IsNullOrWhiteSpace($bundleName) -or [string]::IsNullOrWhiteSpace($versionName)) {
      throw 'APP pack.info bundle/version fields are incomplete'
    }
    return [pscustomobject]@{
      bundleName = $bundleName
      versionName = $versionName
      versionCode = $versionCode
      hapCount = $hapEntries.Count
    }
  } finally {
    $archive.Dispose()
  }
}

function Get-HarmonyCanonicalZipEntryName {
  param([Parameter(Mandatory=$true)][string]$FullName)
  $separatorNormalized = $FullName.Replace('\', '/')
  if ([System.IO.Path]::IsPathRooted($FullName) -or $separatorNormalized.StartsWith('/')) {
    return $null
  }

  $segments = @($separatorNormalized -split '/+')
  if ($segments -contains '..') { return $null }
  $canonicalSegments = @($segments | Where-Object {
    -not [string]::IsNullOrWhiteSpace($_) -and $_ -ne '.'
  } | ForEach-Object {
    $_.TrimEnd([char[]]@(' ', '.'))
  })
  if (($canonicalSegments.Count -eq 0) -or
      (@($canonicalSegments | Where-Object { [string]::IsNullOrWhiteSpace($_) }).Count -gt 0)) {
    return $null
  }
  return ($canonicalSegments -join '/').ToLowerInvariant()
}

function Get-HarmonyAppHapEntries {
  param([Parameter(Mandatory=$true)][System.IO.Compression.ZipArchive]$Archive)
  return @($Archive.Entries | Where-Object {
    -not [string]::IsNullOrWhiteSpace($_.FullName) -and
      -not $_.FullName.EndsWith('/') -and
      -not $_.FullName.EndsWith('\') -and
      $_.FullName.EndsWith('.hap', [System.StringComparison]::OrdinalIgnoreCase)
  })
}

function Test-HarmonyInnerHaps {
  param(
    [Parameter(Mandatory=$true)][string]$SignedAppPath,
    [Parameter(Mandatory=$true)][string]$ExpectedBundleName,
    [Parameter(Mandatory=$true)][string]$HapSignToolPath,
    [Parameter(Mandatory=$true)][string]$JavaPath,
    [Parameter(Mandatory=$true)][string]$WorkingDirectory
  )
  try {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($SignedAppPath)
    try {
      $hapEntries = @(Get-HarmonyAppHapEntries -Archive $archive)
      if ($hapEntries.Count -eq 0) {
        return New-HarmonyVerificationResult 'FAIL' 'INNER_HAP_MISSING APP contains no HAP modules' `
          $SignedAppPath 'build a complete APP containing at least one signed HAP'
      }

      $seenEntryNames = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase
      )
      $index = 0
      foreach ($entry in $hapEntries) {
        $canonicalEntryName = Get-HarmonyCanonicalZipEntryName -FullName $entry.FullName
        if ([string]::IsNullOrWhiteSpace($canonicalEntryName)) {
          return New-HarmonyVerificationResult 'FAIL' `
            "UNSAFE_INNER_HAP_PATH index=$index" $SignedAppPath `
            'rebuild the APP without rooted or parent-traversal ZIP entries'
        }
        if (-not $seenEntryNames.Add($canonicalEntryName)) {
          return New-HarmonyVerificationResult 'FAIL' `
            "DUPLICATE_INNER_HAP_ENTRY index=$index" $SignedAppPath `
            'rebuild the APP with one unambiguous ZIP entry for each HAP module'
        }
        $index += 1
      }

      if (-not (Test-Path -LiteralPath $WorkingDirectory -PathType Container)) {
        [void](New-Item -ItemType Directory -Path $WorkingDirectory)
      }
      $extractionRoot = Join-Path $WorkingDirectory ('inner-haps-' + [guid]::NewGuid().ToString('N'))
      [void](New-Item -ItemType Directory -Path $extractionRoot)
      $resolvedExtractionRoot = [System.IO.Path]::GetFullPath($extractionRoot).TrimEnd(
        [System.IO.Path]::DirectorySeparatorChar,
        [System.IO.Path]::AltDirectorySeparatorChar
      )
      $extractionPrefix = $resolvedExtractionRoot + [System.IO.Path]::DirectorySeparatorChar

      $index = 0
      foreach ($entry in $hapEntries) {
        $normalizedEntryName = $entry.FullName.Replace('\', '/')
        $extractedHapPath = [System.IO.Path]::GetFullPath(
          (Join-Path $resolvedExtractionRoot ("inner-$index-$([guid]::NewGuid().ToString('N')).hap"))
        )
        if (-not $extractedHapPath.StartsWith($extractionPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
          return New-HarmonyVerificationResult 'FAIL' `
            "UNSAFE_INNER_HAP_PATH index=$index" $SignedAppPath `
            'use a safe temporary extraction directory'
        }

        $inputStream = $entry.Open()
        $outputStream = [System.IO.File]::Open($extractedHapPath, [System.IO.FileMode]::CreateNew)
        try {
          $inputStream.CopyTo($outputStream)
        } finally {
          $outputStream.Dispose()
          $inputStream.Dispose()
        }

        $innerEvidenceDirectory = Join-Path $WorkingDirectory `
          ("inner-evidence-$index-$([guid]::NewGuid().ToString('N'))")
        [void](New-Item -ItemType Directory -Path $innerEvidenceDirectory)
        $innerResult = Invoke-HapSignToolVerifyApp -PackagePath $extractedHapPath `
          -ExpectedBundleName $ExpectedBundleName -HapSignToolPath $HapSignToolPath -JavaPath $JavaPath `
          -OutputDirectory $innerEvidenceDirectory -RequireCodeSign
        if ($innerResult.status -ne 'PASS') {
          $safeEntryName = [System.IO.Path]::GetFileName($normalizedEntryName)
          return New-HarmonyVerificationResult 'FAIL' `
            "INNER_HAP_VERIFICATION_FAILED index=$index name=$safeEntryName reason=$($innerResult.summary)" `
            $SignedAppPath 'rebuild and release-sign every HAP module before signing the outer APP'
        }
        $index += 1
      }
    } finally {
      $archive.Dispose()
    }

    return New-HarmonyVerificationResult 'PASS' `
      "verified $($hapEntries.Count) inner HAP module(s): codesign, digest, release/app_gallery profile, and bundle" `
      $SignedAppPath 'retain independent certificate/profile evidence for every inner HAP'
  } catch {
    return New-HarmonyVerificationResult 'FAIL' `
      "INNER_HAP_VERIFICATION_FAILED reason=$($_.Exception.Message)" $SignedAppPath `
      'use an intact APP whose every HAP module is release-signed'
  }
}

function Test-HarmonySignedApp {
  param(
    [Parameter(Mandatory=$true)][string]$SignedAppPath,
    [Parameter(Mandatory=$true)][string]$ExpectedBundleName,
    [Parameter(Mandatory=$true)][string]$ExpectedVersionName,
    [Parameter(Mandatory=$true)][int64]$ExpectedVersionCode,
    [Parameter(Mandatory=$true)][string]$HapSignToolPath,
    [Parameter(Mandatory=$true)][string]$JavaPath
  )
  if (-not (Test-Path -LiteralPath $SignedAppPath -PathType Leaf)) {
    return New-HarmonyVerificationResult 'FAIL' 'formal signed APP is missing' $SignedAppPath `
      'build the release-signed .app and pass its exact path with -SignedAppPath'
  }
  if ([System.IO.Path]::GetExtension($SignedAppPath).ToLowerInvariant() -ne '.app') {
    return New-HarmonyVerificationResult 'FAIL' 'strict release requires a formal .app, not a HAP or renamed artifact' `
      $SignedAppPath 'build the AppGallery APP package and pass that .app path'
  }
  if (-not (Test-Path -LiteralPath $HapSignToolPath -PathType Leaf)) {
    return New-HarmonyVerificationResult 'FAIL' 'hap-sign-tool is unavailable' $HapSignToolPath `
      'install DevEco signing tools or pass -HapSignToolPath explicitly'
  }
  if (-not (Test-Path -LiteralPath $JavaPath -PathType Leaf)) {
    return New-HarmonyVerificationResult 'FAIL' 'Java runtime for hap-sign-tool is unavailable' $JavaPath `
      'install DevEco Studio JBR or pass -JavaPath explicitly'
  }

  $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('harmony-release-verify-' + [guid]::NewGuid().ToString('N'))
  [void](New-Item -ItemType Directory -Path $tempRoot)
  try {
    $metadata = Get-HarmonyAppPackageMetadata -SignedAppPath $SignedAppPath
    $outerResult = Invoke-HapSignToolVerifyApp -PackagePath $SignedAppPath `
      -ExpectedBundleName $ExpectedBundleName -HapSignToolPath $HapSignToolPath -JavaPath $JavaPath `
      -OutputDirectory $tempRoot -ZipInput
    if ($outerResult.status -ne 'PASS') {
      return New-HarmonyVerificationResult 'FAIL' ("outer APP verification failed: $($outerResult.summary)") `
        $SignedAppPath $outerResult.nextAction
    }

    if ($metadata.bundleName -ne $ExpectedBundleName) {
      return New-HarmonyVerificationResult 'FAIL' `
        "BUNDLE_MISMATCH expected=$ExpectedBundleName actual=$($metadata.bundleName)" `
        $SignedAppPath 'use the signed APP built for the configured AppScope bundle name'
    }
    if (($metadata.versionName -ne $ExpectedVersionName) -or ($metadata.versionCode -ne $ExpectedVersionCode)) {
      return New-HarmonyVerificationResult 'FAIL' `
        "VERSION_MISMATCH expected=$ExpectedVersionName/$ExpectedVersionCode actual=$($metadata.versionName)/$($metadata.versionCode)" `
        $SignedAppPath 'build and sign the exact AppScope release version before submission'
    }

    $innerResult = Test-HarmonyInnerHaps -SignedAppPath $SignedAppPath `
      -ExpectedBundleName $ExpectedBundleName -HapSignToolPath $HapSignToolPath -JavaPath $JavaPath `
      -WorkingDirectory $tempRoot
    if ($innerResult.status -ne 'PASS') { return $innerResult }

    return New-HarmonyVerificationResult 'PASS' `
      "formal APP and $($metadata.hapCount) inner HAP module(s) passed signing-block/codesign/digest/profile verification; bundle=$($metadata.bundleName); version=$($metadata.versionName)/$($metadata.versionCode)" `
      $SignedAppPath 'retain the exact APP path, SHA-256, and verify-app evidence for submission'
  } catch {
    return New-HarmonyVerificationResult 'FAIL' $_.Exception.Message $SignedAppPath `
      'use an intact release-signed AppGallery APP package'
  } finally {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}
