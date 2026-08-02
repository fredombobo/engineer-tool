Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$pageDirectory = Join-Path $PSScriptRoot '..\..\entry\src\main\ets\ui\pages'
$backToken = [regex]::Escape("Button('\u8FD4\u56DE')")
$favoriteToken = [regex]::Escape("Button(this.favorited ? '\u5DF2\u6536\u85CF' : '\u6536\u85CF')")
$backPattern = "$backToken\s*\.height\(34\)\s*\.fontColor\(AppColors\.brandDark\)\s*\.backgroundColor\(AppColors\.surfaceSubtle\)\s*\.border\(\{ width: 1, color: AppColors\.border \}\)\s*\.borderRadius\(6\)"
$favoritePattern = "$favoriteToken\s*\.height\(34\)\s*\.fontColor\(AppColors\.brandDark\)\s*\.backgroundColor\(this\.favorited \? AppColors\.accentSurface : AppColors\.surfaceSubtle\)\s*\.border\(\{ width: 1, color: AppColors\.border \}\)\s*\.borderRadius\(6\)"

$backCount = 0
$favoriteCount = 0
Get-ChildItem -LiteralPath $pageDirectory -Filter '*Page.ets' | ForEach-Object {
  $content = Get-Content -Raw -Encoding utf8 -LiteralPath $_.FullName
  if ($content.Contains("Button('\u8FD4\u56DE')")) {
    if ($content -notmatch $backPattern) {
      throw "unstyled back action: $($_.Name)"
    }
    $backCount += 1
  }
  if ($content.Contains("Button(this.favorited ? '\u5DF2\u6536\u85CF' : '\u6536\u85CF')")) {
    if ($content -notmatch $favoritePattern) {
      throw "unstyled favorite action: $($_.Name)"
    }
    $favoriteCount += 1
  }
}

if ($backCount -ne 55 -or $favoriteCount -ne 55) {
  throw "tool header style coverage mismatch: back=$backCount favorite=$favoriteCount"
}

Write-Output "tool header style audit passed: $backCount back actions, $favoriteCount favorite actions"
