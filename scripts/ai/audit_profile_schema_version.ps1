Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$inspectPath = Join-Path $root 'scripts\release\inspect_harmony_signing_materials.ps1'
$readinessPath = Join-Path $root 'scripts\release\check_appgallery_readiness.ps1'
$verifierPath = Join-Path $root 'scripts\release\HarmonyReleaseVerifier.ps1'
$checklistPath = Join-Path $root 'docs\release\appgallery\APPGALLERY_SUBMISSION_CHECKLIST.md'
$planPath = Join-Path $root 'docs\release\appgallery\SIGNING_AND_PACKAGE_PLAN.md'

$inspect = Get-Content -Raw -LiteralPath $inspectPath -Encoding UTF8
$readiness = Get-Content -Raw -LiteralPath $readinessPath -Encoding UTF8
if (-not (Test-Path -LiteralPath $verifierPath -PathType Leaf)) {
  throw "Missing strict release verifier helper: $verifierPath"
}
$verifier = Get-Content -Raw -LiteralPath $verifierPath -Encoding UTF8
$releaseDocs = (Get-Content -Raw -LiteralPath $checklistPath -Encoding UTF8) + "`n" +
  (Get-Content -Raw -LiteralPath $planPath -Encoding UTF8)

function Assert-Contains([string]$Text, [string]$Needle, [string]$Label) {
  if (-not $Text.Contains($Needle)) { throw "Missing ${Label}: $Needle" }
}

function Assert-NotContains([string]$Text, [string]$Needle, [string]$Label) {
  if ($Text.Contains($Needle)) { throw "Forbidden ${Label}: $Needle" }
}

Assert-Contains $inspect "'profile schema version'" 'schema-version evidence in profile inspection'
Assert-NotContains $inspect 'ExpectedVersionName' 'app version comparison in profile inspection'
Assert-NotContains $inspect 'ExpectedVersionCode' 'app version-code comparison in profile inspection'
Assert-Contains $inspect 'function Get-PublicKeyFingerprint' 'public-key comparison helper'
Assert-Contains $inspect 'function Get-CertificateCandidates' 'PEM certificate-chain parser'
Assert-NotContains $inspect 'appears in profile signer chain' 'root/signer-chain false positive'
Assert-NotContains $inspect "Add-Check 'PASS' 'keystore/private key' `$KeystorePath" 'keystore existence false positive'
Assert-NotContains $readiness "profile.'version-name' -ne" 'app version comparison in readiness gate'
Assert-NotContains $readiness "profile.'version-code' -ne" 'app version-code comparison in readiness gate'
Assert-Contains $releaseDocs 'Profile schema version: `2.0.0 / 2`' 'schema-version explanation in release docs'

Assert-Contains $readiness '[switch]$StrictRelease' 'strict AppGallery release mode'
Assert-Contains $readiness '[string]$SignedAppPath' 'explicit signed APP path'
Assert-Contains $readiness '[string]$HapSignToolPath' 'explicit hap-sign-tool path'
Assert-Contains $readiness 'Test-HarmonySignedApp' 'cryptographic signed APP verification call'
Assert-Contains $readiness '-ExpectedVersionName $appJson.app.versionName' 'AppScope version-name forwarding'
Assert-Contains $readiness '-ExpectedVersionCode $appJson.app.versionCode' 'AppScope version-code forwarding'
Assert-Contains $readiness "if (`$StrictRelease)" 'strict release result handling'
Assert-NotContains $readiness "Add-Check 'PASS' 'package artifact' `$signedHapPath" 'signed-HAP existence release false positive'

Assert-Contains $verifier 'function Test-ReleaseProfileMatch' 'shared release profile verifier'
Assert-Contains $verifier '$cms.CheckSignature($true)' 'CMS cryptographic integrity verification'
Assert-Contains $verifier 'function Test-HarmonySignedApp' 'strict signed APP verifier'
Assert-Contains $verifier '[string]$ExpectedVersionName' 'expected APP version-name parameter'
Assert-Contains $verifier '[int64]$ExpectedVersionCode' 'expected APP version-code parameter'
Assert-Contains $verifier "-ne '.app'" 'strict APP extension rejection'
Assert-Contains $verifier 'verify-app' 'hap-sign-tool verify-app invocation'
Assert-Contains $verifier "'verify[- ]app\s+success'" 'verify-app success output contract'
Assert-Contains $verifier "'Find\s+Hap\s+Signing\s+Block\s+success'" 'actual DevEco signing-block success contract'
Assert-Contains $verifier "'Digest\s+verify\s+result:\s*true'" 'actual DevEco digest success contract'
Assert-Contains $verifier "'pack.info'" 'APP pack.info lookup'
Assert-Contains $verifier 'summary.app.version.name' 'pack.info version-name parsing'
Assert-Contains $verifier 'summary.app.version.code' 'pack.info version-code parsing'
Assert-Contains $verifier 'VERSION_MISMATCH' 'signed APP version mismatch result'
Assert-NotContains $verifier '-outProof' 'unsupported DevEco 6.1 verify-app option'
Assert-NotContains $verifier 'VerificationPassed' 'caller-supplied verification boolean'
Assert-Contains $verifier 'function Test-HarmonyInnerHaps' 'direct inner HAP verifier'
Assert-Contains $verifier 'function Get-HarmonyAppHapEntries' 'safe inner HAP enumeration'
Assert-Contains $verifier 'function Get-HarmonyCanonicalZipEntryName' 'canonical inner HAP entry-name helper'
Assert-Contains $verifier 'DUPLICATE_INNER_HAP_ENTRY' 'duplicate inner HAP rejection contract'
Assert-Contains $verifier 'foreach ($entry in $hapEntries)' 'direct ZipArchiveEntry verification loop'
Assert-Contains $verifier '$entry.Open()' 'direct ZipArchiveEntry extraction'
Assert-NotContains $verifier '$archive.GetEntry(' 'name-based duplicate-entry lookup bypass'
Assert-Contains $verifier '-RequireCodeSign' 'inner HAP codesign requirement'
Assert-Contains $verifier "'verify\s+codesign\s+success'" 'actual inner codesign success contract'
Assert-Contains $verifier '[System.IO.Path]::IsPathRooted' 'rooted ZIP entry rejection'
Assert-Contains $verifier '[System.IO.Path]::GetFullPath' 'canonical extraction path check'
Assert-Contains $verifier 'UNSAFE_INNER_HAP_PATH' 'zip-slip failure contract'
Assert-Contains $verifier 'INNER_HAP_VERIFICATION_FAILED' 'inner verification failure contract'
Assert-Contains $verifier '$innerEvidenceDirectory' 'independent inner evidence directory'

Assert-Contains $inspect '[switch]$Strict' 'strict signing-material inspection mode'
Assert-Contains $inspect '$strictSigningWarnings' 'strict signing warning accounting'
Assert-Contains $inspect "`$Item -eq 'keystore/private key'" 'private-key strict warning classification'
Assert-Contains $inspect '$strictSigningWarnings.Count -gt 0' 'strict warning non-zero exit contract'

. $verifierPath

function Find-ByteSequence {
  param([byte[]]$Haystack, [byte[]]$Needle)
  for ($index = 0; $index -le $Haystack.Length - $Needle.Length; $index += 1) {
    $matches = $true
    for ($offset = 0; $offset -lt $Needle.Length; $offset += 1) {
      if ($Haystack[$index + $offset] -ne $Needle[$offset]) {
        $matches = $false
        break
      }
    }
    if ($matches) { return $index }
  }
  return -1
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('engineering-tool-release-audit-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $tempRoot)
$certificate = $null
$rsa = $null
try {
  Add-Type -AssemblyName System.Security
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem

  $now = [DateTimeOffset]::UtcNow
  $rsa = [System.Security.Cryptography.RSA]::Create(2048)
  $request = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new(
    'CN=Engineering Tool Release Audit',
    $rsa,
    [System.Security.Cryptography.HashAlgorithmName]::SHA256,
    [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
  )
  $certificate = $request.CreateSelfSigned($now.AddDays(-1), $now.AddDays(1))
  $certificateBase64 = [Convert]::ToBase64String(
    $certificate.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert)
  )
  $certificateLines = New-Object System.Collections.Generic.List[string]
  for ($offset = 0; $offset -lt $certificateBase64.Length; $offset += 64) {
    $length = [Math]::Min(64, $certificateBase64.Length - $offset)
    $certificateLines.Add($certificateBase64.Substring($offset, $length))
  }
  $certificatePem = "-----BEGIN CERTIFICATE-----`n$($certificateLines -join "`n")`n-----END CERTIFICATE-----"
  $profilePayload = [ordered]@{
    type = 'release'
    'app-distribution-type' = 'app_gallery'
    'version-name' = '2.0.0'
    'version-code' = 2
    'bundle-info' = [ordered]@{
      'bundle-name' = 'engineering.tool.calculationb'
      'distribution-certificate' = $certificatePem
    }
    validity = [ordered]@{
      'not-before' = $now.AddHours(-1).ToUnixTimeSeconds()
      'not-after' = $now.AddHours(1).ToUnixTimeSeconds()
    }
    permissions = [ordered]@{}
    acls = [ordered]@{ 'allowed-acls' = @() }
    'app-privilege-capabilities' = @()
  } | ConvertTo-Json -Depth 6 -Compress

  $contentInfo = [System.Security.Cryptography.Pkcs.ContentInfo]::new(
    [System.Text.Encoding]::UTF8.GetBytes($profilePayload)
  )
  $signedCms = [System.Security.Cryptography.Pkcs.SignedCms]::new($contentInfo, $false)
  $signedCms.ComputeSignature([System.Security.Cryptography.Pkcs.CmsSigner]::new($certificate))
  $validProfileBytes = $signedCms.Encode()
  $validProfilePath = Join-Path $tempRoot 'valid-release-profile.p7b'
  [System.IO.File]::WriteAllBytes($validProfilePath, $validProfileBytes)

  $validResult = Test-ReleaseProfileMatch -ProfilePath $validProfilePath -ExpectedBundleName 'engineering.tool.calculationb'
  if ($validResult.status -ne 'PASS') {
    throw "Generated signed release profile should pass: $($validResult.summary)"
  }

  $tamperedProfileBytes = [byte[]]$validProfileBytes.Clone()
  $payloadNeedle = [System.Text.Encoding]::UTF8.GetBytes('engineering.tool.calculationb')
  $payloadOffset = Find-ByteSequence -Haystack $tamperedProfileBytes -Needle $payloadNeedle
  if ($payloadOffset -lt 0) { throw 'Could not locate CMS payload for tamper regression' }
  $tamperedProfileBytes[$payloadOffset] = $tamperedProfileBytes[$payloadOffset] -bxor 1
  $tamperedProfilePath = Join-Path $tempRoot 'tampered-release-profile.p7b'
  [System.IO.File]::WriteAllBytes($tamperedProfilePath, $tamperedProfileBytes)
  $tamperedResult = Test-ReleaseProfileMatch -ProfilePath $tamperedProfilePath -ExpectedBundleName 'engineering.tool.calculationb'
  if ($tamperedResult.status -ne 'FAIL') {
    throw 'Tampered CMS profile was not rejected'
  }

  $oldErrorActionPreference = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $nonStrictInspectorOutput = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $inspectPath `
      -ProfilePath $validProfilePath -ExpectedBundleName 'engineering.tool.calculationb' 2>&1 | ForEach-Object { "$_" })
    $nonStrictInspectorExit = $LASTEXITCODE
    $strictInspectorOutput = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $inspectPath `
      -ProfilePath $validProfilePath -ExpectedBundleName 'engineering.tool.calculationb' -Strict 2>&1 | ForEach-Object { "$_" })
    $strictInspectorExit = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $oldErrorActionPreference
  }
  if ($nonStrictInspectorExit -ne 0) {
    throw "Non-strict inspector should allow a missing keystore as WARN: $($nonStrictInspectorOutput -join '; ')"
  }
  if ($strictInspectorExit -eq 0) {
    throw 'Strict inspector accepted an unverified/missing private key'
  }
  if (($strictInspectorOutput -join "`n") -notmatch 'strict signing blockers:\s*[1-9]') {
    throw 'Strict inspector did not report its critical signing warning blocker count'
  }

  $fakeAppPath = Join-Path $tempRoot 'unsigned-fake.app'
  $fakeStream = [System.IO.File]::Open($fakeAppPath, [System.IO.FileMode]::CreateNew)
  try {
    $archive = [System.IO.Compression.ZipArchive]::new($fakeStream, [System.IO.Compression.ZipArchiveMode]::Create, $true)
    try {
      $packInfoEntry = $archive.CreateEntry('pack.info')
      $packInfoStream = $packInfoEntry.Open()
      try {
        $packInfoPayload = [ordered]@{
          summary = [ordered]@{
            app = [ordered]@{
              bundleName = 'engineering.tool.calculationb'
              version = [ordered]@{ name = '2.1.0'; code = 3 }
            }
          }
        } | ConvertTo-Json -Depth 5 -Compress
        $packInfoBytes = [System.Text.Encoding]::UTF8.GetBytes($packInfoPayload)
        $packInfoStream.Write($packInfoBytes, 0, $packInfoBytes.Length)
      } finally {
        $packInfoStream.Dispose()
      }
      $entry = $archive.CreateEntry('entry.hap')
      $entryStream = $entry.Open()
      try {
        $fakeHapBytes = [System.Text.Encoding]::UTF8.GetBytes('unsigned test package')
        $entryStream.Write($fakeHapBytes, 0, $fakeHapBytes.Length)
      } finally {
        $entryStream.Dispose()
      }
    } finally {
      $archive.Dispose()
    }
  } finally {
    $fakeStream.Dispose()
  }

  $toolPath = Resolve-HapSignToolPath -RequestedPath ''
  $javaPath = Resolve-HarmonyJavaPath -RequestedPath ''
  if (($null -ne $toolPath) -and ($null -ne $javaPath)) {
    $fakeAppResult = Test-HarmonySignedApp -SignedAppPath $fakeAppPath `
      -ExpectedBundleName 'engineering.tool.calculationb' -ExpectedVersionName '2.1.0' -ExpectedVersionCode 3 `
      -HapSignToolPath $toolPath -JavaPath $javaPath
    if (($fakeAppResult.status -ne 'FAIL') -or
        ($fakeAppResult.summary -notmatch '^outer APP verification failed: hap-sign-tool verify-app exit=')) {
      throw "Unsigned/fake APP did not reach and fail real hap-sign-tool verification: $($fakeAppResult.summary)"
    }

    $fakeInnerWorkingDirectory = Join-Path $tempRoot 'fake-inner-verification'
    [void](New-Item -ItemType Directory -Path $fakeInnerWorkingDirectory)
    $fakeInnerResult = Test-HarmonyInnerHaps -SignedAppPath $fakeAppPath `
      -ExpectedBundleName 'engineering.tool.calculationb' -HapSignToolPath $toolPath -JavaPath $javaPath `
      -WorkingDirectory $fakeInnerWorkingDirectory
    if (($fakeInnerResult.status -ne 'FAIL') -or
        ($fakeInnerResult.summary -notmatch '^INNER_HAP_VERIFICATION_FAILED ')) {
      throw "Unsigned inner HAP was not rejected by direct inner verification: $($fakeInnerResult.summary)"
    }

    $duplicateAppPath = Join-Path $tempRoot 'duplicate-inner-name.app'
    $duplicateStream = [System.IO.File]::Open($duplicateAppPath, [System.IO.FileMode]::CreateNew)
    try {
      $duplicateArchive = [System.IO.Compression.ZipArchive]::new(
        $duplicateStream,
        [System.IO.Compression.ZipArchiveMode]::Create,
        $true
      )
      try {
        foreach ($payload in @('first HAP placeholder', 'unsigned duplicate HAP')) {
          $duplicateEntry = $duplicateArchive.CreateEntry('entry.hap')
          $duplicateEntryStream = $duplicateEntry.Open()
          try {
            $duplicateBytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
            $duplicateEntryStream.Write($duplicateBytes, 0, $duplicateBytes.Length)
          } finally {
            $duplicateEntryStream.Dispose()
          }
        }
      } finally {
        $duplicateArchive.Dispose()
      }
    } finally {
      $duplicateStream.Dispose()
    }
    $duplicateWorkingDirectory = Join-Path $tempRoot 'duplicate-inner-verification'
    [void](New-Item -ItemType Directory -Path $duplicateWorkingDirectory)
    $duplicateResult = Test-HarmonyInnerHaps -SignedAppPath $duplicateAppPath `
      -ExpectedBundleName 'engineering.tool.calculationb' -HapSignToolPath $toolPath -JavaPath $javaPath `
      -WorkingDirectory $duplicateWorkingDirectory
    if (($duplicateResult.status -ne 'FAIL') -or
        ($duplicateResult.summary -notmatch '^DUPLICATE_INNER_HAP_ENTRY ')) {
      throw "Duplicate inner HAP full name was not rejected before verification: $($duplicateResult.summary)"
    }

    $equivalentNameAppPath = Join-Path $tempRoot 'equivalent-inner-name.app'
    $equivalentNameStream = [System.IO.File]::Open($equivalentNameAppPath, [System.IO.FileMode]::CreateNew)
    try {
      $equivalentNameArchive = [System.IO.Compression.ZipArchive]::new(
        $equivalentNameStream,
        [System.IO.Compression.ZipArchiveMode]::Create,
        $true
      )
      try {
        foreach ($entryName in @('modules\entry.hap', 'MODULES/ENTRY.HAP')) {
          $equivalentNameEntry = $equivalentNameArchive.CreateEntry($entryName)
          $equivalentNameEntryStream = $equivalentNameEntry.Open()
          try {
            $equivalentNameBytes = [System.Text.Encoding]::UTF8.GetBytes('duplicate after Windows normalization')
            $equivalentNameEntryStream.Write($equivalentNameBytes, 0, $equivalentNameBytes.Length)
          } finally {
            $equivalentNameEntryStream.Dispose()
          }
        }
      } finally {
        $equivalentNameArchive.Dispose()
      }
    } finally {
      $equivalentNameStream.Dispose()
    }
    $equivalentNameWorkingDirectory = Join-Path $tempRoot 'equivalent-inner-verification'
    [void](New-Item -ItemType Directory -Path $equivalentNameWorkingDirectory)
    $equivalentNameResult = Test-HarmonyInnerHaps -SignedAppPath $equivalentNameAppPath `
      -ExpectedBundleName 'engineering.tool.calculationb' -HapSignToolPath $toolPath -JavaPath $javaPath `
      -WorkingDirectory $equivalentNameWorkingDirectory
    if (($equivalentNameResult.status -ne 'FAIL') -or
        ($equivalentNameResult.summary -notmatch '^DUPLICATE_INNER_HAP_ENTRY ')) {
      throw "Case/separator-equivalent inner HAP names were not rejected: $($equivalentNameResult.summary)"
    }

    $zipSlipAppPath = Join-Path $tempRoot 'zip-slip.app'
    $zipSlipStream = [System.IO.File]::Open($zipSlipAppPath, [System.IO.FileMode]::CreateNew)
    try {
      $zipSlipArchive = [System.IO.Compression.ZipArchive]::new(
        $zipSlipStream,
        [System.IO.Compression.ZipArchiveMode]::Create,
        $true
      )
      try {
        $zipSlipEntry = $zipSlipArchive.CreateEntry('../escaped.hap')
        $zipSlipEntryStream = $zipSlipEntry.Open()
        try {
          $zipSlipBytes = [System.Text.Encoding]::UTF8.GetBytes('must not be extracted')
          $zipSlipEntryStream.Write($zipSlipBytes, 0, $zipSlipBytes.Length)
        } finally {
          $zipSlipEntryStream.Dispose()
        }
      } finally {
        $zipSlipArchive.Dispose()
      }
    } finally {
      $zipSlipStream.Dispose()
    }
    $zipSlipWorkingDirectory = Join-Path $tempRoot 'zip-slip-verification'
    [void](New-Item -ItemType Directory -Path $zipSlipWorkingDirectory)
    $zipSlipResult = Test-HarmonyInnerHaps -SignedAppPath $zipSlipAppPath `
      -ExpectedBundleName 'engineering.tool.calculationb' -HapSignToolPath $toolPath -JavaPath $javaPath `
      -WorkingDirectory $zipSlipWorkingDirectory
    if (($zipSlipResult.status -ne 'FAIL') -or ($zipSlipResult.summary -notmatch '^UNSAFE_INNER_HAP_PATH ')) {
      throw "Zip-slip inner HAP entry was not rejected: $($zipSlipResult.summary)"
    }
  }
} finally {
  if ($null -ne $certificate) { $certificate.Dispose() }
  if ($null -ne $rsa) { $rsa.Dispose() }
  Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Output 'Profile schema-version audit passed: strict release, CMS tamper rejection, signed APP verification, and inspector strict mode locked'
