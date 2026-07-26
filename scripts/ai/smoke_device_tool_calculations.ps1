param(
  [Parameter(Mandatory = $true)]
  [string]$Target,
  [ValidateRange(0, 54)]
  [int]$StartIndex = 0,
  [ValidateRange(1, 55)]
  [int]$Limit = 55
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$hdc = 'C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe'
$registryPath = Join-Path $root 'entry\src\main\ets\data\ToolRegistry.ets'
$coverageAuditPath = Join-Path $root 'scripts\ai\audit_tool_coverage.ps1'
$pagesDirectory = Join-Path $root 'entry\src\main\ets\ui\pages'
$workDirectory = Join-Path $root 'artifacts\device-calculation-smoke'

foreach ($requiredPath in @($hdc, $registryPath, $coverageAuditPath, $pagesDirectory)) {
  if (-not (Test-Path -LiteralPath $requiredPath)) {
    throw "Required path not found: $requiredPath"
  }
}

New-Item -ItemType Directory -Path $workDirectory -Force | Out-Null

$textFavorite = [string]([char]0x6536) + [char]0x85CF
$textFavorited = [string]([char]0x5DF2) + $textFavorite
$textOpen = [string]([char]0x6253) + [char]0x5F00
$textBack = [string]([char]0x8FD4) + [char]0x56DE
$textCalculate = [string]([char]0x8BA1) + [char]0x7B97
$textQuery = [string]([char]0x67E5) + [char]0x8BE2
$textFind = [string]([char]0x67E5) + [char]0x627E
$textConvert = [string]([char]0x6362) + [char]0x7B97
$textCheck = [string]([char]0x6821) + [char]0x6838
$textChokedAction = [string]([char]0x5224) + [char]0x65AD + [char]0x963B + [char]0x585E + [char]0x6D41
$textOrificeAction = $textCalculate + [char]0x6D41 + [char]0x91CF
$textFormulaTrace = [string]([char]0x516C) + [char]0x5F0F + [char]0x8FFD + [char]0x8E2A
$textCollapse = [string]([char]0x6536) + [char]0x8D77
$textHomeTitle = [string]([char]0x5DE5) + [char]0x7A0B + [char]0x8BA1 + [char]0x7B97 + [char]0x5DE5 + [char]0x5177 + [char]0x7BB1
$textToolCount = '55 / 55 ' + [char]0x4E2A + [char]0x5DE5 + [char]0x5177
$actionPrefixPattern = '^(' + [regex]::Escape($textCalculate) + '|' + [regex]::Escape($textQuery) + '|' + [regex]::Escape($textFind) + '|' + [regex]::Escape($textConvert) + '|' + [regex]::Escape($textCheck) + ')'

function Invoke-Hdc {
  param([string[]]$Arguments)

  $output = & $hdc -t $Target @Arguments 2>&1 | Out-String
  if ($LASTEXITCODE -ne 0) {
    throw "HDC failed: $($Arguments -join ' ') Output: $output"
  }
  return $output
}

function Find-TextNode {
  param(
    [object]$Node,
    [string]$Text,
    [bool]$VisibleOnly = $false
  )

  if ($null -eq $Node) {
    return $null
  }
  if ($null -ne $Node.attributes -and $Node.attributes.text -eq $Text) {
    if (-not $VisibleOnly -or $Node.attributes.visible -eq 'true') {
      return $Node
    }
  }
  foreach ($child in @($Node.children)) {
    $found = Find-TextNode -Node $child -Text $Text -VisibleOnly $VisibleOnly
    if ($null -ne $found) {
      return $found
    }
  }
  return $null
}

function Dump-Layout {
  param([string]$Name)

  $output = Invoke-Hdc -Arguments @('shell', 'uitest', 'dumpLayout')
  $match = [regex]::Match($output, 'DumpLayout saved to:(\S+)')
  if (-not $match.Success) {
    throw "Unable to locate layout path for $Name Output: $output"
  }

  $destination = Join-Path $workDirectory "$Name.json"
  Invoke-Hdc -Arguments @('file', 'recv', $match.Groups[1].Value, $destination) | Out-Null
  $raw = Get-Content -Raw -Encoding utf8 -LiteralPath $destination
  if (-not $raw.Contains('"bundleName":"engineering.tool.calculationb"')) {
    throw "Foreground app changed while capturing $Name. Keep engineering.tool.calculationb in the foreground."
  }
  return [pscustomobject]@{
    Layout = $raw | ConvertFrom-Json
    Raw = $raw
    Path = $destination
  }
}

function Center-Of {
  param([string]$Bounds)

  $match = [regex]::Match($Bounds, '^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
  if (-not $match.Success) {
    throw "Invalid bounds: $Bounds"
  }
  return @(
    [math]::Floor((([int]$match.Groups[1].Value) + ([int]$match.Groups[3].Value)) / 2),
    [math]::Floor((([int]$match.Groups[2].Value) + ([int]$match.Groups[4].Value)) / 2)
  )
}

function Click-Node {
  param([object]$Node)

  $center = Center-Of -Bounds $Node.attributes.bounds
  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'click', "$($center[0])", "$($center[1])") | Out-Null
}

function Find-VisibleAction {
  param(
    [string]$RunName,
    [string]$ActionText
  )

  $captures = New-Object System.Collections.Generic.List[object]
  for ($attempt = 0; $attempt -le 6; $attempt++) {
    $capture = Dump-Layout -Name "$RunName-action-$attempt"
    $captures.Add($capture)
    $action = Find-TextNode -Node $capture.Layout -Text $ActionText -VisibleOnly $true
    if ($null -ne $action) {
      return [pscustomobject]@{
        Node = $action
        Captures = $captures
      }
    }
    Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'swipe', '630', '2250', '630', '650', '500') | Out-Null
    Start-Sleep -Milliseconds 250
  }
  throw "Primary action '$ActionText' did not become visible for $RunName"
}

function Assert-FavoriteToggle {
  param(
    [string]$RunName,
    [object]$InitialLayout
  )

  $favorite = Find-TextNode -Node $InitialLayout -Text $textFavorite -VisibleOnly $true
  $initialText = $textFavorite
  $toggledText = $textFavorited
  if ($null -eq $favorite) {
    $favorite = Find-TextNode -Node $InitialLayout -Text $textFavorited -VisibleOnly $true
    $initialText = $textFavorited
    $toggledText = $textFavorite
  }
  if ($null -eq $favorite) {
    throw "Favorite action missing for $RunName"
  }

  Click-Node -Node $favorite
  Start-Sleep -Milliseconds 250
  $toggled = Dump-Layout -Name "$RunName-favorite-toggled"
  $restore = Find-TextNode -Node $toggled.Layout -Text $toggledText -VisibleOnly $true
  if ($null -eq $restore) {
    throw "Favorite action did not toggle from '$initialText' to '$toggledText' for $RunName"
  }

  Click-Node -Node $restore
  Start-Sleep -Milliseconds 250
  $restored = Dump-Layout -Name "$RunName-favorite-restored"
  if ($null -eq (Find-TextNode -Node $restored.Layout -Text $initialText -VisibleOnly $true)) {
    throw "Favorite action did not restore '$initialText' for $RunName"
  }
}

function Get-PrimaryActions {
  $coverageText = Get-Content -Raw -Encoding utf8 -LiteralPath $coverageAuditPath
  $pageMap = @{}
  foreach ($match in [regex]::Matches($coverageText, "'([^']+)' = '([^']+Page\.ets)'")) {
    $pageMap[$match.Groups[1].Value] = $match.Groups[2].Value
  }

  $actions = @{}
  foreach ($toolId in $pageMap.Keys) {
    $pagePath = Join-Path $pagesDirectory $pageMap[$toolId]
    $pageText = Get-Content -Raw -Encoding utf8 -LiteralPath $pagePath
    $candidates = @([regex]::Matches($pageText, "Button\('([^']+)'\)") |
      ForEach-Object { $_.Groups[1].Value } |
      Where-Object { $_ -match $actionPrefixPattern } |
      Select-Object -Unique)
    if ($candidates.Count -eq 1) {
      $actions[$toolId] = $candidates[0]
    }
  }

  $actions['unit-converter'] = $textCalculate
  $actions['choked-flow'] = $textChokedAction
  $actions['orifice-meter'] = $textOrificeAction
  return $actions
}

$registry = Get-Content -Raw -Encoding utf8 -LiteralPath $registryPath
$allTools = @([regex]::Matches($registry, "tool\('([^']+)', '([^']+)', .*?, true\)") |
  ForEach-Object {
    [pscustomobject]@{
      Id = $_.Groups[1].Value
      Name = $_.Groups[2].Value
    }
  })
$tools = @($allTools | Select-Object -Skip $StartIndex -First $Limit)
if ($tools.Count -ne $Limit) {
  throw "Expected $Limit implemented tools from index $StartIndex, parsed $($tools.Count)"
}

$actions = Get-PrimaryActions
foreach ($tool in $tools) {
  if (-not $actions.ContainsKey($tool.Id)) {
    throw "Primary action could not be resolved for $($tool.Id)"
  }
}

$expectedMarkers = @{
  'saturated-steam' = @('99.6', '2257.5', '0.59')
  'superheated-steam' = @('151.8', '48.2', '2849.3', '0.4367')
  'steam-consumption' = @('171.9', '154.7')
  'condensate-load' = @('159.5', '239.3')
}

Invoke-Hdc -Arguments @('shell', 'aa', 'force-stop', 'engineering.tool.calculationb') | Out-Null
Invoke-Hdc -Arguments @('shell', 'aa', 'start', '-a', 'EntryAbility', '-b', 'engineering.tool.calculationb') | Out-Null
Start-Sleep -Milliseconds 800

$startup = Dump-Layout -Name 'startup'
if ($null -eq (Find-TextNode -Node $startup.Layout -Text $textHomeTitle) -and
    $null -eq (Find-TextNode -Node $startup.Layout -Text $textToolCount)) {
  throw 'App did not start on Home. Accept the disclaimer before running this smoke test.'
}

$passed = New-Object System.Collections.Generic.List[object]
foreach ($tool in $tools) {
  if ($passed.Count -gt 0) {
    Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'swipe', '70', '1400', '600', '1400', '900') | Out-Null
    Start-Sleep -Milliseconds 450
  }

  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'click', '390', '560') | Out-Null
  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'text', $tool.Id) | Out-Null
  Start-Sleep -Milliseconds 300

  $runIndex = $StartIndex + $passed.Count
  $runName = "$runIndex-$($tool.Id)"
  $searchLayout = Dump-Layout -Name "$runName-search"
  if ($null -eq (Find-TextNode -Node $searchLayout.Layout -Text $tool.Name)) {
    throw "Search result missing for $($tool.Id): $($tool.Name)"
  }
  $open = Find-TextNode -Node $searchLayout.Layout -Text $textOpen -VisibleOnly $true
  if ($null -eq $open) {
    throw "Open action missing for $($tool.Id)"
  }
  Click-Node -Node $open
  Start-Sleep -Milliseconds 350

  $page = $null
  for ($readyAttempt = 0; $readyAttempt -le 3; $readyAttempt++) {
    $candidatePage = Dump-Layout -Name "$runName-page-$readyAttempt"
    if ($null -ne (Find-TextNode -Node $candidatePage.Layout -Text $textBack -VisibleOnly $true)) {
      $page = $candidatePage
      break
    }
    Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'swipe', '630', '650', '630', '2250', '500') | Out-Null
    Start-Sleep -Milliseconds 300
  }
  if ($null -eq $page) {
    throw "Tool page back action missing for $($tool.Id)"
  }
  Assert-FavoriteToggle -RunName $runName -InitialLayout $page.Layout

  $actionResult = Find-VisibleAction -RunName $runName -ActionText $actions[$tool.Id]
  Click-Node -Node $actionResult.Node
  Start-Sleep -Milliseconds 400

  $resultEvidence = New-Object System.Collections.Generic.List[string]
  $formulaFound = $false
  for ($attempt = 0; $attempt -le 7; $attempt++) {
    $result = Dump-Layout -Name "$runName-result-$attempt"
    $resultEvidence.Add($result.Raw)
    if ($null -ne (Find-TextNode -Node $result.Layout -Text $textFormulaTrace -VisibleOnly $true)) {
      if ($null -eq (Find-TextNode -Node $result.Layout -Text $textCollapse -VisibleOnly $true)) {
        throw "Formula trace toggle missing for $($tool.Id)"
      }
      $formulaFound = $true
      break
    }
    Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'swipe', '630', '2250', '630', '650', '500') | Out-Null
    Start-Sleep -Milliseconds 250
  }
  if (-not $formulaFound) {
    throw "Calculation did not render formula trace for $($tool.Id)"
  }

  $combinedEvidence = $resultEvidence -join "`n"
  if ($expectedMarkers.ContainsKey($tool.Id)) {
    foreach ($marker in $expectedMarkers[$tool.Id]) {
      if (-not $combinedEvidence.Contains($marker)) {
        throw "Expected result marker '$marker' missing for $($tool.Id)"
      }
    }
  }

  $passed.Add($tool)
  Write-Output "PASS $($StartIndex + $passed.Count)/$($StartIndex + $Limit) $($tool.Id) action='$($actions[$tool.Id])' result+trace+favorite"
}

Write-Output "Device calculation smoke passed: $($passed.Count)/$Limit tools on $Target"
