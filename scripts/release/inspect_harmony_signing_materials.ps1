param(
  [Parameter(Mandatory=$true)]
  [string]$ProfilePath,

  [string]$ExpectedBundleName = '',

  [string]$ExpectedVersionName = '',

  [int]$ExpectedVersionCode = -1,

  [string]$CertificatePath = '',

  [string]$KeystorePath = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$items = New-Object System.Collections.Generic.List[object]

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
  if ($Obj.PSObject.Properties.Name -contains $Name) {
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
    if ([string]::IsNullOrWhiteSpace($ExpectedVersionName)) {
      $ExpectedVersionName = $appJson.app.versionName
    }
    if ($ExpectedVersionCode -lt 0) {
      $ExpectedVersionCode = [int]$appJson.app.versionCode
    }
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

if ([string]::IsNullOrWhiteSpace($ExpectedVersionName)) {
  Add-Check 'WARN' 'version name match' "profile=$($profile.'version-name'); no expected version supplied" 'pass -ExpectedVersionName or run from the project root'
} elseif ($profile.'version-name' -eq $ExpectedVersionName) {
  Add-Check 'PASS' 'version name match' $profile.'version-name' 'no action'
} else {
  Add-Check 'FAIL' 'version name match' "profile=$($profile.'version-name'); expected=$ExpectedVersionName" 'download the Release Profile for the app version or align AppScope/app.json5 intentionally'
}

if ($ExpectedVersionCode -lt 0) {
  Add-Check 'WARN' 'version code match' "profile=$($profile.'version-code'); no expected version supplied" 'pass -ExpectedVersionCode or run from the project root'
} elseif ([int]$profile.'version-code' -eq $ExpectedVersionCode) {
  Add-Check 'PASS' 'version code match' "$($profile.'version-code')" 'no action'
} else {
  Add-Check 'FAIL' 'version code match' "profile=$($profile.'version-code'); expected=$ExpectedVersionCode" 'download the Release Profile for the app version or align AppScope/app.json5 intentionally'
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
      $providedCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($CertificatePath)
      $chainThumbprints = @($cms.Certificates | ForEach-Object { $_.Thumbprint })
      if ($distributionCert -and ($providedCert.Thumbprint -eq $distributionCert.Thumbprint)) {
        Add-Check 'PASS' 'provided certificate' "matches embedded distribution certificate; thumbprint=$($providedCert.Thumbprint)" 'ensure the matching private key/keystore is available locally'
      } elseif ($chainThumbprints -contains $providedCert.Thumbprint) {
        Add-Check 'PASS' 'provided certificate' "appears in profile signer chain; thumbprint=$($providedCert.Thumbprint)" 'this certificate alone is not the app private signing key'
      } else {
        Add-Check 'FAIL' 'provided certificate' "thumbprint=$($providedCert.Thumbprint) not found in profile payload or signer chain" 'select the AGC certificate that belongs to this profile'
      }
    } catch {
      Add-Check 'FAIL' 'provided certificate' $_.Exception.Message 'select a valid .cer file'
    }
  }
}

if ([string]::IsNullOrWhiteSpace($KeystorePath)) {
  Add-Check 'WARN' 'keystore/private key' 'not provided' 'configure DevEco signing with the private key/keystore that matches the embedded distribution certificate'
} elseif (Test-Path -LiteralPath $KeystorePath) {
  Add-Check 'PASS' 'keystore/private key' $KeystorePath 'do not commit keystores or passwords'
} else {
  Add-Check 'FAIL' 'keystore/private key' $KeystorePath 'select the local keystore/private key generated or imported for this AGC release certificate'
}

$items | Format-Table -AutoSize

$passCount = @($items | Where-Object { $_.status -eq 'PASS' }).Count
$warnCount = @($items | Where-Object { $_.status -eq 'WARN' }).Count
$failCount = @($items | Where-Object { $_.status -eq 'FAIL' }).Count
Write-Output "summary: pass=$passCount warn=$warnCount fail=$failCount"
if ($failCount -gt 0) {
  exit 1
}
