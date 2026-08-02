param(
  [Parameter(Mandatory=$true)]
  [string]$ProfilePath,

  [string]$ExpectedBundleName = '',

  [string]$CertificatePath = '',

  [string]$KeystorePath = '',

  [System.Security.SecureString]$KeystorePassword,

  [switch]$Strict
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$items = New-Object System.Collections.Generic.List[object]
$strictSigningWarnings = New-Object System.Collections.Generic.List[string]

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
  if ($Strict -and ($Status -eq 'WARN') -and (
      ($Item -eq 'distribution type') -or
      ($Item -eq 'bundle match') -or
      ($Item -eq 'embedded distribution certificate') -or
      ($Item -eq 'provided certificate') -or
      ($Item -eq 'keystore/private key'))) {
    $strictSigningWarnings.Add($Item)
  }
}

function Read-Json {
  param([string]$Path)
  return (Get-Content -Raw -LiteralPath $Path -Encoding UTF8 | ConvertFrom-Json)
}

function Get-LocalTimeText {
  param([object]$UnixSeconds)
  return [DateTimeOffset]::FromUnixTimeSeconds([int64]$UnixSeconds).ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss zzz')
}

function Get-PropertyNames {
  param([object]$Object)
  if ($null -eq $Object) {
    return @()
  }
  return @($Object.PSObject.Properties | Select-Object -ExpandProperty Name)
}

function Safe-GetProperty {
  param(
    [Parameter(Mandatory=$true)] [object]$Obj,
    [Parameter(Mandatory=$true)] [string]$Name
  )
  if ($null -eq $Obj) {
    return $null
  }
  $propertyNames = @($Obj.PSObject.Properties | ForEach-Object { $_.Name })
  if ($propertyNames -contains $Name) {
    return $Obj.$Name
  }
  return $null
}

function Get-ArrayCount {
  param([object]$Value)
  if ($null -eq $Value) {
    return 0
  }
  if ($Value -is [System.Collections.ICollection]) {
    return $Value.Count
  }
  return 1
}

if ([string]::IsNullOrWhiteSpace($ExpectedBundleName)) {
  $appJsonPath = Join-Path $root 'AppScope\app.json5'
  if (Test-Path -LiteralPath $appJsonPath) {
    $appJson = Read-Json $appJsonPath
    $ExpectedBundleName = $appJson.app.bundleName
  }
}

function Get-PublicKeyFingerprint {
  param([System.Security.Cryptography.X509Certificates.X509Certificate2]$Certificate)
  $sha = [System.Security.Cryptography.SHA256]::Create()
  try {
    return [Convert]::ToBase64String($sha.ComputeHash($Certificate.GetPublicKey()))
  } finally {
    $sha.Dispose()
  }
}

function Get-CertificateCandidates {
  param([string]$Path)
  $bytes = [System.IO.File]::ReadAllBytes($Path)
  $ascii = [System.Text.Encoding]::ASCII.GetString($bytes)
  $matches = [regex]::Matches(
    $ascii,
    '-----BEGIN CERTIFICATE-----\s*(.*?)\s*-----END CERTIFICATE-----',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
  )
  if ($matches.Count -gt 0) {
    $certificates = New-Object System.Collections.Generic.List[System.Security.Cryptography.X509Certificates.X509Certificate2]
    foreach ($match in $matches) {
      $base64 = $match.Groups[1].Value -replace '\s', ''
      $certificates.Add([System.Security.Cryptography.X509Certificates.X509Certificate2]::new([Convert]::FromBase64String($base64)))
    }
    return @($certificates)
  }

  $collection = [System.Security.Cryptography.X509Certificates.X509Certificate2Collection]::new()
  $collection.Import($bytes)
  return @($collection)
}

function Get-PlainPassword {
  param([System.Security.SecureString]$SecureValue)
  $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
  try {
    return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
  } finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
  }
}

if (-not (Test-Path -LiteralPath $ProfilePath)) {
  Add-Check 'FAIL' 'profile file' $ProfilePath 'download or select the AGC Release Profile .p7b'
  $items | Format-Table -AutoSize
  Write-Output 'summary: pass=0 warn=0 fail=1'
  exit 1
}

try {
  Add-Type -AssemblyName System.Security
  $profileBytes = [System.IO.File]::ReadAllBytes($ProfilePath)
  $cms = [System.Security.Cryptography.Pkcs.SignedCms]::new()
  $cms.Decode($profileBytes)
  $content = [System.Text.Encoding]::UTF8.GetString($cms.ContentInfo.Content)
  $profile = $content | ConvertFrom-Json
  Add-Check 'PASS' 'profile format' 'PKCS7 signed JSON payload' 'no action'
} catch {
  Add-Check 'FAIL' 'profile format' $_.Exception.Message 'select a valid HarmonyOS AGC Release Profile .p7b'
  $items | Format-Table -AutoSize
  Write-Output 'summary: pass=0 warn=0 fail=1'
  exit 1
}

try {
  $cms.CheckSignature($true)
  Add-Check 'PASS' 'profile CMS signature' 'cryptographic signature valid' 'verify certificate chain in DevEco/AGC during signing setup'
} catch {
  Add-Check 'FAIL' 'profile CMS signature' $_.Exception.Message 'download the Release Profile again from AGC'
}

if ($profile.type -eq 'release') {
  Add-Check 'PASS' 'profile type' $profile.type 'no action'
} else {
  Add-Check 'FAIL' 'profile type' $profile.type 'use a release profile, not a debug profile'
}

if ((Safe-GetProperty -Obj $profile -Name 'app-distribution-type') -eq 'app_gallery') {
  Add-Check 'PASS' 'distribution type' $profile.'app-distribution-type' 'no action'
} elseif ((Safe-GetProperty -Obj $profile -Name 'type') -eq 'debug') {
  Add-Check 'WARN' 'distribution type' 'debug profile has no AppGallery distribution-type field; this profile is likely for development' 'use a release profile for AppGallery submission'
} else {
  Add-Check 'FAIL' 'distribution type' (Safe-GetProperty -Obj $profile -Name 'app-distribution-type') 'use an AppGallery distribution profile'
}

if (($profile.'version-name' -eq '2.0.0') -and ([int]$profile.'version-code' -eq 2)) {
  Add-Check 'PASS' 'profile schema version' "$($profile.'version-name') / $($profile.'version-code')" 'this is the Provision Profile format version, not the application version'
} else {
  Add-Check 'WARN' 'profile schema version' "$($profile.'version-name') / $($profile.'version-code')" 'confirm the Profile schema with the current Huawei signing tools; do not compare it to AppScope versionName/versionCode'
}

$bundleInfo = $profile.'bundle-info'
$profileBundleName = $bundleInfo.'bundle-name'
if ([string]::IsNullOrWhiteSpace($profileBundleName)) {
  $profileBundleName = Safe-GetProperty -Obj $bundleInfo -Name 'bundle-name'
}
if ([string]::IsNullOrWhiteSpace($ExpectedBundleName)) {
  Add-Check 'WARN' 'bundle match' "profile bundle=$profileBundleName; no expected bundle supplied" 'pass -ExpectedBundleName or run from the project root'
} elseif ($profileBundleName -eq $ExpectedBundleName) {
  Add-Check 'PASS' 'bundle match' $profileBundleName 'no action'
} else {
  Add-Check 'FAIL' 'bundle match' "profile=$profileBundleName; expected=$ExpectedBundleName" 'download the Release Profile for the same bundle name or intentionally change the project bundle'
}

$notBeforeText = Get-LocalTimeText $profile.validity.'not-before'
$notAfterText = Get-LocalTimeText $profile.validity.'not-after'
$now = [DateTimeOffset]::Now
$notBefore = [DateTimeOffset]::FromUnixTimeSeconds([int64]$profile.validity.'not-before')
$notAfter = [DateTimeOffset]::FromUnixTimeSeconds([int64]$profile.validity.'not-after')
if ($now -lt $notBefore) {
  Add-Check 'FAIL' 'profile validity' "$notBeforeText to $notAfterText" 'wait until profile validity starts or download a currently valid profile'
} elseif ($now -gt $notAfter) {
  Add-Check 'FAIL' 'profile validity' "$notBeforeText to $notAfterText" 'download a new Release Profile from AGC'
} else {
  Add-Check 'PASS' 'profile validity' "$notBeforeText to $notAfterText" 'no action'
}

$distributionCert = $null
try {
$distributionCertPem = Safe-GetProperty -Obj $bundleInfo -Name 'distribution-certificate'
if ([string]::IsNullOrWhiteSpace($distributionCertPem)) {
  $distributionCertPem = Safe-GetProperty -Obj $bundleInfo -Name 'development-certificate'
}
  if ([string]::IsNullOrWhiteSpace($distributionCertPem)) {
    if ($profile.type -eq 'debug') {
      Add-Check 'WARN' 'embedded distribution certificate' 'debug profile may omit distribution-certificate field' 'use the matching release profile for AppGallery submission'
    } else {
      Add-Check 'FAIL' 'embedded distribution certificate' 'distribution-certificate missing' 'download a valid Release Profile from AGC'
    }
  } else {
    $distributionCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
      [System.Text.Encoding]::ASCII.GetBytes($distributionCertPem)
    )
    Add-Check 'PASS' 'embedded distribution certificate' "$($distributionCert.Subject); thumbprint=$($distributionCert.Thumbprint)" 'ensure the matching private key/keystore is available locally'
  }
} catch {
  Add-Check 'FAIL' 'embedded distribution certificate' $_.Exception.Message 'download a valid Release Profile from AGC'
}

$permissionKeys = @(Get-PropertyNames $profile.permissions)
if ($permissionKeys.Count -eq 0) {
  Add-Check 'PASS' 'profile permissions' 'no permissions declared in profile payload' 'keep AGC privacy labels aligned with module permissions'
} else {
  Add-Check 'WARN' 'profile permissions' ($permissionKeys -join ', ') 'review profile permissions against module.json5 and privacy labels'
}

$allowedAcls = Safe-GetProperty -Obj (Safe-GetProperty -Obj $profile -Name 'acls') -Name 'allowed-acls'
$privilegeCapabilities = Safe-GetProperty -Obj $profile -Name 'app-privilege-capabilities'
$aclCount = Get-ArrayCount $allowedAcls
$privilegeCount = Get-ArrayCount $privilegeCapabilities
if (($aclCount -eq 0) -and ($privilegeCount -eq 0)) {
  Add-Check 'PASS' 'profile ACL/capabilities' 'no ACLs or privilege capabilities' 'no action'
} else {
  Add-Check 'WARN' 'profile ACL/capabilities' "acls=$aclCount; capabilities=$privilegeCount" 'review privileged capability approval in AGC'
}

if (-not [string]::IsNullOrWhiteSpace($CertificatePath)) {
  if (-not (Test-Path -LiteralPath $CertificatePath)) {
    Add-Check 'FAIL' 'provided certificate' $CertificatePath 'select an existing .cer file'
  } else {
    try {
      $providedCertificates = @(Get-CertificateCandidates -Path $CertificatePath)
      $exactMatch = @($providedCertificates | Where-Object { $distributionCert -and ($_.Thumbprint -eq $distributionCert.Thumbprint) } | Select-Object -First 1)
      $publicKeyMatch = @($providedCertificates | Where-Object {
        $distributionCert -and ((Get-PublicKeyFingerprint -Certificate $_) -eq (Get-PublicKeyFingerprint -Certificate $distributionCert))
      } | Select-Object -First 1)
      if ($exactMatch.Count -gt 0) {
        Add-Check 'PASS' 'provided certificate' "certificate chain contains the embedded distribution certificate; thumbprint=$($exactMatch[0].Thumbprint)" 'ensure the matching private key/keystore is available locally'
      } elseif ($publicKeyMatch.Count -gt 0) {
        Add-Check 'PASS' 'provided certificate' "certificate chain contains the embedded distribution public key; thumbprint=$($publicKeyMatch[0].Thumbprint)" 'ensure the matching private key/keystore is available locally'
      } else {
        Add-Check 'FAIL' 'provided certificate' "none of $($providedCertificates.Count) certificate(s) match the embedded distribution public key" 'select the AGC application certificate that belongs to this profile, not merely its Huawei root chain'
      }
    } catch {
      Add-Check 'FAIL' 'provided certificate' $_.Exception.Message 'select a valid .cer file'
    }
  }
}

if ([string]::IsNullOrWhiteSpace($KeystorePath)) {
  Add-Check 'WARN' 'keystore/private key' 'not provided' 'configure DevEco signing with the private key/keystore that matches the embedded distribution certificate'
} elseif (Test-Path -LiteralPath $KeystorePath) {
  if ($null -eq $KeystorePassword) {
    Add-Check 'WARN' 'keystore/private key' 'keystore exists; private-key and public-key match not verified because no SecureString password was supplied' 'pass -KeystorePassword securely or verify through DevEco Studio; do not print the password'
  } else {
    $plainPassword = ''
    try {
      $plainPassword = Get-PlainPassword -SecureValue $KeystorePassword
      $keystoreCertificates = [System.Security.Cryptography.X509Certificates.X509Certificate2Collection]::new()
      $keystoreCertificates.Import(
        $KeystorePath,
        $plainPassword,
        [System.Security.Cryptography.X509Certificates.X509KeyStorageFlags]::EphemeralKeySet
      )
      $privateCertificates = @($keystoreCertificates | Where-Object { $_.HasPrivateKey })
      $matchingPrivateKey = @($privateCertificates | Where-Object {
        $distributionCert -and ((Get-PublicKeyFingerprint -Certificate $_) -eq (Get-PublicKeyFingerprint -Certificate $distributionCert))
      } | Select-Object -First 1)
      if ($matchingPrivateKey.Count -gt 0) {
        Add-Check 'PASS' 'keystore/private key' 'keystore contains a private key matching the embedded distribution certificate' 'keep the keystore and password outside Git'
      } elseif ($privateCertificates.Count -eq 0) {
        Add-Check 'FAIL' 'keystore/private key' 'keystore opened but contains no private key' 'select the original P12 generated for the AGC certificate CSR'
      } else {
        Add-Check 'FAIL' 'keystore/private key' 'keystore private key does not match the embedded distribution certificate' 'select the original P12 generated for this AGC certificate CSR'
      }
    } catch {
      Add-Check 'FAIL' 'keystore/private key' $_.Exception.Message 'verify the P12 password and select the matching original keystore'
    } finally {
      $plainPassword = ''
    }
  }
} else {
  Add-Check 'FAIL' 'keystore/private key' $KeystorePath 'select the local keystore/private key generated or imported for this AGC release certificate'
}

$items | Format-Table -AutoSize

$passCount = @($items | Where-Object { $_.status -eq 'PASS' }).Count
$warnCount = @($items | Where-Object { $_.status -eq 'WARN' }).Count
$failCount = @($items | Where-Object { $_.status -eq 'FAIL' }).Count
Write-Output "summary: pass=$passCount warn=$warnCount fail=$failCount"
if ($Strict -and ($strictSigningWarnings.Count -gt 0)) {
  Write-Output "strict signing blockers: $($strictSigningWarnings.Count)"
}
if (($failCount -gt 0) -or ($Strict -and ($strictSigningWarnings.Count -gt 0))) {
  exit 1
}
