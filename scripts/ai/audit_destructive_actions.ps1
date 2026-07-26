Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$helperPath = Join-Path $root 'entry\src\main\ets\ui\components\DestructiveActionDialog.ets'
$pagesPath = Join-Path $root 'entry\src\main\ets\ui\pages'

if (-not (Test-Path -LiteralPath $helperPath)) {
  throw 'missing shared destructive action confirmation helper'
}

$helperText = Get-Content -Raw -LiteralPath $helperPath -Encoding UTF8
if ($helperText -notmatch 'getPromptAction\(\)\.showDialog' -or
    $helperText -notmatch 'buttons:\s*\[' -or
    $helperText -notmatch 'response\.index\s*===\s*1' -or
    $helperText -notmatch 'onConfirm\(\)') {
  throw 'destructive action helper must show an explicit confirmation dialog'
}

$pageFiles = @(Get-ChildItem -LiteralPath $pagesPath -File -Filter '*.ets')
$unguardedActions = New-Object System.Collections.Generic.List[string]
$confirmationCalls = 0

foreach ($pageFile in $pageFiles) {
  $text = Get-Content -Raw -LiteralPath $pageFile.FullName -Encoding UTF8
  $confirmationCalls += [regex]::Matches($text, 'confirmDestructiveAction\s*\(').Count

  $matches = [regex]::Matches(
    $text,
    '\.onClick\(\(\)\s*=>\s*(?:appStateStore\.)?(?:clearHistory|clearFavorites|clearRecentTools|clearAllLocalData)\s*\('
  )
  foreach ($match in $matches) {
    $unguardedActions.Add("$($pageFile.Name): $($match.Value)")
  }
}

if ($confirmationCalls -lt 7) {
  throw "expected at least 7 destructive action confirmation call sites, found $confirmationCalls"
}

if ($unguardedActions.Count -gt 0) {
  throw ('unguarded destructive actions found:' + [Environment]::NewLine + ($unguardedActions -join [Environment]::NewLine))
}

Write-Output "destructive action audit passed: $confirmationCalls confirmation call sites"
