$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$pages = Join-Path $root 'entry\src\main\ets\ui\pages'
$component = Join-Path $root 'entry\src\main\ets\ui\components\UnitInput.ets'
$uiRoot = Join-Path $root 'entry\src\main\ets\ui'

function Assert-MatchCount([string]$path, [string]$pattern, [int]$expected, [string]$name) {
  $content = Get-Content -Raw -LiteralPath $path
  $actual = [regex]::Matches($content, $pattern).Count
  if ($actual -ne $expected) {
    throw "$name expected $expected numeric input controls, found $actual in $path"
  }
}

$genericPattern = 'TextInput\(\{ text: valueText, placeholder: unit \}\)\s*\.type\(InputType\.(?:Number|NUMBER_DECIMAL)\)'
$genericActual = 0
Get-ChildItem -LiteralPath $pages -Filter '*Page.ets' | ForEach-Object {
  $content = Get-Content -Raw -LiteralPath $_.FullName
  $genericActual += [regex]::Matches($content, $genericPattern).Count
}
if ($genericActual -ne 49) {
  throw "Expected 49 generic numeric input controls, found $genericActual"
}

Assert-MatchCount $component 'TextInput\(\{ text: this\.valueText, placeholder: .+? \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)' 1 'UnitInput'
Assert-MatchCount (Join-Path $pages 'HeadPressurePage.ets') 'TextInput\(\{ text: this\.(valueText|densityText), placeholder: .+? \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)' 2 'HeadPressurePage'
Assert-MatchCount (Join-Path $pages 'PipeDiameterPage.ets') 'TextInput\(\{ text: this\.(flowText|diameterText|velocityText), placeholder: .+? \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)' 3 'PipeDiameterPage'
Assert-MatchCount (Join-Path $pages 'ReynoldsNumberPage.ets') 'TextInput\(\{ text: valueText, placeholder: unit \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)' 1 'ReynoldsNumberPage shared decimal builder'
Assert-MatchCount (Join-Path $pages 'StandardDNPage.ets') 'TextInput\(\{ text: this\.(calculatedIdText|flowText), placeholder: .+? \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)' 2 'StandardDNPage'
Assert-MatchCount (Join-Path $pages 'FittingResistancePage.ets') 'TextInput\(\{ text: (?:this\.)?quantityText, placeholder: .+? \}\)\s*\.type\(InputType\.Number\)' 1 'FittingResistancePage'

$steamDecimalPattern = 'TextInput\(\{ text: valueText, placeholder: unit \}\)\s*\.type\(InputType\.NUMBER_DECIMAL\)'
@('SaturatedSteamPage.ets', 'SuperheatedSteamPage.ets', 'SteamConsumptionPage.ets', 'CondensateLoadPage.ets') | ForEach-Object {
  Assert-MatchCount (Join-Path $pages $_) $steamDecimalPattern 1 $_
}

$uiText = (Get-ChildItem -LiteralPath $uiRoot -Recurse -Filter '*.ets' |
  ForEach-Object { Get-Content -Raw -LiteralPath $_.FullName -Encoding UTF8 }) -join "`n"
$textInputCount = [regex]::Matches($uiText, 'TextInput\(').Count
$inputFontCount = [regex]::Matches($uiText, '\.placeholderColor\(AppColors\.textTertiary\)').Count
if ($textInputCount -ne $inputFontCount) {
  throw "Every TextInput must define a theme-aware placeholder color: inputs=$textInputCount themed=$inputFontCount"
}

$selectCount = [regex]::Matches($uiText, '(?m)^\s*Select\(').Count
foreach ($stylePattern in @(
  '\.selectedOptionFontColor\(AppColors\.textPrimary\)',
  '\.optionFontColor\(AppColors\.textPrimary\)',
  '\.selectedOptionBgColor\(AppColors\.accentSurface\)',
  '\.optionBgColor\(AppColors\.surface\)',
  '\.menuBackgroundColor\(AppColors\.surface\)',
  '\.arrowModifier\(getSelectArrowModifier\(\)\)'
)) {
  $styleCount = [regex]::Matches($uiText, $stylePattern).Count
  if ($selectCount -ne $styleCount) {
    throw "Every Select must define complete theme-aware menu colors: selects=$selectCount matched=$styleCount pattern=$stylePattern"
  }
}

Write-Output "numeric input control audit passed: $genericActual generic numeric controls, $textInputCount themed text inputs, $selectCount themed selects"
