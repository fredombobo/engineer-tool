Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$appShellPath = Join-Path $root 'entry\src\main\ets\ui\pages\AppShell.ets'
$profilePath = Join-Path $root 'entry\src\main\ets\ui\pages\ProfilePage.ets'
$stateStorePath = Join-Path $root 'entry\src\main\ets\storage\AppStateStore.ets'
$selectionButtonPath = Join-Path $root 'entry\src\main\ets\ui\components\SelectionButton.ets'
$stateToggleButtonPath = Join-Path $root 'entry\src\main\ets\ui\components\StateToggleButton.ets'
$iconPath = Join-Path $root 'entry\src\main\resources\base\media\app_icon.json'
$iconForegroundPath = Join-Path $root 'entry\src\main\resources\base\media\app_icon_foreground.png'
$iconBackgroundPath = Join-Path $root 'entry\src\main\resources\base\media\app_icon_background.png'

$requiredPaths = @(
  $appShellPath,
  $profilePath,
  $stateStorePath,
  $selectionButtonPath,
  $stateToggleButtonPath,
  $iconPath,
  $iconForegroundPath,
  $iconBackgroundPath
)

foreach ($path in $requiredPaths) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "missing AppGallery review fix artifact: $path"
  }
}

$appShellText = Get-Content -Raw -LiteralPath $appShellPath -Encoding UTF8
$profileText = Get-Content -Raw -LiteralPath $profilePath -Encoding UTF8
$stateStoreText = Get-Content -Raw -LiteralPath $stateStorePath -Encoding UTF8
$selectionButtonText = Get-Content -Raw -LiteralPath $selectionButtonPath -Encoding UTF8
$stateToggleButtonText = Get-Content -Raw -LiteralPath $stateToggleButtonPath -Encoding UTF8
$iconText = Get-Content -Raw -LiteralPath $iconPath -Encoding UTF8

Add-Type -AssemblyName System.Drawing

function Assert-PngSize {
  param(
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)][int]$Width,
    [Parameter(Mandatory=$true)][int]$Height,
    [Parameter(Mandatory=$true)][string]$Label
  )

  $image = [System.Drawing.Image]::FromFile($Path)
  try {
    if ($image.Width -ne $Width -or $image.Height -ne $Height) {
      throw "$Label must be ${Width}x${Height}px, got $($image.Width)x$($image.Height): $Path"
    }
  } finally {
    $image.Dispose()
  }
}

$forbiddenFirstLaunchConsent = @(
  'else if (!this.appState.disclaimerAccepted)',
  'showInitialPrivacyPolicy',
  'acceptDisclaimer()'
)

foreach ($forbidden in $forbiddenFirstLaunchConsent) {
  if ($appShellText.Contains($forbidden)) {
    throw "custom first-launch privacy gate remains in AppShell: $forbidden"
  }
}

if (-not $appShellText.Contains('this.renderTabs()')) {
  throw 'AppShell must render the main tabs directly when no tool page is active'
}

foreach ($required in @('LegalDocumentPage', "'privacy'", "'disclaimer'")) {
  if (-not $profileText.Contains($required)) {
    throw "ProfilePage must retain an in-app legal document entry: $required"
  }
}

foreach ($forbidden in @('disclaimerAccepted', 'onAcceptDisclaimer')) {
  if ($profileText.Contains($forbidden)) {
    throw "ProfilePage still exposes obsolete local consent state: $forbidden"
  }
}

foreach ($forbidden in @('disclaimerAccepted', 'acceptDisclaimer')) {
  if ($stateStoreText.Contains($forbidden)) {
    throw "obsolete local consent state remains in AppStateStore: $forbidden"
  }
}

foreach ($required in @("@Component", "@Prop selected: boolean", 'this.selected', 'AppColors.brand')) {
  if (-not $selectionButtonText.Contains($required)) {
    throw "SelectionButton is not a reactive selected-state component: $required"
  }
}

foreach ($required in @("@Component", "@Prop isEnabled: boolean", 'this.isEnabled', 'enabledLabel', 'disabledLabel')) {
  if (-not $stateToggleButtonText.Contains($required)) {
    throw "StateToggleButton is not a reactive enabled-state component: $required"
  }
}

$selectionPages = @(
  'PipeSpecLookupPage.ets',
  'HydraulicGradientPage.ets',
  'PipeSeriesParallelPage.ets'
)

foreach ($pageName in $selectionPages) {
  $pagePath = Join-Path $root "entry\src\main\ets\ui\pages\$pageName"
  $pageText = Get-Content -Raw -LiteralPath $pagePath -Encoding UTF8
  if (-not $pageText.Contains("import { SelectionButton } from '../components/SelectionButton';")) {
    throw "$pageName must import the reactive SelectionButton"
  }
  if (-not $pageText.Contains('SelectionButton({')) {
    throw "$pageName must use the reactive SelectionButton"
  }
  if ($pageText.Contains('private toggleButton(')) {
    throw "$pageName still uses the non-reactive boolean @Builder toggle"
  }
}

$fittingPath = Join-Path $root 'entry\src\main\ets\ui\pages\FittingResistancePage.ets'
$fittingText = Get-Content -Raw -LiteralPath $fittingPath -Encoding UTF8
if (-not $fittingText.Contains("import { StateToggleButton } from '../components/StateToggleButton';")) {
  throw 'FittingResistancePage must import StateToggleButton'
}
if ([regex]::Matches($fittingText, [regex]::Escape('StateToggleButton({')).Count -lt 2) {
  throw 'FittingResistancePage must use reactive state toggles for fitting and hydraulic states'
}
if ($fittingText.Contains('Button(enabled ?')) {
  throw 'FittingResistancePage still renders enabled state from a primitive @Builder snapshot'
}

foreach ($required in @('"layered-image"', '"$media:app_icon_background"', '"$media:app_icon_foreground"')) {
  if (-not $iconText.Contains($required)) {
    throw "packaged layered icon descriptor is incomplete: $required"
  }
}

Assert-PngSize -Path $iconForegroundPath -Width 1024 -Height 1024 -Label 'layered icon foreground'
Assert-PngSize -Path $iconBackgroundPath -Width 1024 -Height 1024 -Label 'layered icon background'

Write-Output 'AppGallery review fix audit passed: hosted privacy flow, reactive controls, and 1024px layered berry-pink icon verified'
