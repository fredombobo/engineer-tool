Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$profilePath = Join-Path $root 'entry\src\main\ets\ui\pages\ProfilePage.ets'
$legalPath = Join-Path $root 'entry\src\main\ets\ui\pages\LegalDocumentPage.ets'
$appShellPath = Join-Path $root 'entry\src\main\ets\ui\pages\AppShell.ets'

foreach ($path in @($profilePath, $legalPath, $appShellPath)) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "missing legal UI source: $path"
  }
}

$profileText = Get-Content -Raw -LiteralPath $profilePath -Encoding UTF8
$legalText = Get-Content -Raw -LiteralPath $legalPath -Encoding UTF8
$appShellText = Get-Content -Raw -LiteralPath $appShellPath -Encoding UTF8

$profileRequirements = @(
  'LegalDocumentPage',
  'legalDocument',
  'privacy',
  'disclaimer'
)

foreach ($requirement in $profileRequirements) {
  if (-not $profileText.Contains($requirement)) {
    throw "ProfilePage missing legal document requirement: $requirement"
  }
}

$themeMutationIndex = $profileText.LastIndexOf('applyAppTheme(themeId);')
$themeRenderIndex = $profileText.LastIndexOf('this.selectedTheme = themeId;')
if ($themeMutationIndex -lt 0 -or $themeRenderIndex -lt 0 -or $themeMutationIndex -gt $themeRenderIndex) {
  throw 'ProfilePage must update shared theme colors before triggering its reactive theme render'
}

$legalRequirements = @(
  'PrivacyPolicyContent',
  'EngineeringDisclaimerContent',
  'Section',
  'this.onBack',
  'AppColors'
)

foreach ($requirement in $legalRequirements) {
  if (-not $legalText.Contains($requirement)) {
    throw "LegalDocumentPage missing required section: $requirement"
  }
}

$initialConsentRequirements = @(
  'LegalDocumentPage',
  'showInitialPrivacyPolicy',
  "documentType: 'privacy'"
)

foreach ($requirement in $initialConsentRequirements) {
  if (-not $appShellText.Contains($requirement)) {
    throw "AppShell missing initial privacy policy requirement: $requirement"
  }
}

$themeAwareTabRequirements = @(
  'SubTabBarStyle.of(',
  'selectedColor: getAppThemeColors(this.activeTheme).brand',
  'unselectedColor: getAppThemeColors(this.activeTheme).textSecondary',
  '.barBackgroundColor(getAppThemeColors(this.activeTheme).surface)'
)

foreach ($requirement in $themeAwareTabRequirements) {
  if (-not $appShellText.Contains($requirement)) {
    throw "AppShell missing theme-aware bottom tab requirement: $requirement"
  }
}

if ([regex]::Matches($appShellText, [regex]::Escape('SubTabBarStyle.of(')).Count -ne 4) {
  throw 'AppShell must define exactly four theme-aware bottom tab styles'
}

Write-Output 'legal document audit passed: policy entry points and theme-aware bottom tabs present'
