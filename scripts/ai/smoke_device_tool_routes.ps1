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
$workDirectory = Join-Path $root 'artifacts\device-route-smoke'

if (-not (Test-Path -LiteralPath $hdc)) {
  throw "HDC not found: $hdc"
}
if (-not (Test-Path -LiteralPath $registryPath)) {
  throw "Tool registry not found: $registryPath"
}

New-Item -ItemType Directory -Path $workDirectory -Force | Out-Null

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
    [string]$Text
  )

  if ($null -eq $Node) {
    return $null
  }
  if ($null -ne $Node.attributes -and $Node.attributes.text -eq $Text) {
    return $Node
  }
  foreach ($child in @($Node.children)) {
    $found = Find-TextNode -Node $child -Text $Text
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
  return Get-Content -Raw -Encoding utf8 -LiteralPath $destination | ConvertFrom-Json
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

$registry = Get-Content -Raw -Encoding utf8 -LiteralPath $registryPath
$openText = [string]([char]0x6253) + [char]0x5F00
$backText = [string]([char]0x8FD4) + [char]0x56DE
$favoriteText = [string]([char]0x6536) + [char]0x85CF
$favoritedText = [string]([char]0x5DF2) + $favoriteText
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

Invoke-Hdc -Arguments @('shell', 'aa', 'force-stop', 'engineering.tool.calculationb') | Out-Null
Invoke-Hdc -Arguments @('shell', 'aa', 'start', '-a', 'EntryAbility', '-b', 'engineering.tool.calculationb') | Out-Null
Start-Sleep -Milliseconds 800

$passed = @()
foreach ($tool in $tools) {
  if ($passed.Count -gt 0) {
    Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'click', '120', '175') | Out-Null
    Start-Sleep -Milliseconds 300
  }

  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'click', '390', '560') | Out-Null
  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'text', $tool.Id) | Out-Null
  Start-Sleep -Milliseconds 300

  $runIndex = $StartIndex + $passed.Count
  $homeLayout = Dump-Layout -Name "$runIndex-$($tool.Id)-search"
  if ($null -eq (Find-TextNode -Node $homeLayout -Text $tool.Name)) {
    throw "Search result missing for $($tool.Id): $($tool.Name)"
  }
  $openButton = Find-TextNode -Node $homeLayout -Text $openText
  if ($null -eq $openButton) {
    throw "Open action missing for $($tool.Id)"
  }
  $openCenter = Center-Of -Bounds $openButton.attributes.bounds
  Invoke-Hdc -Arguments @('shell', 'uitest', 'uiInput', 'click', "$($openCenter[0])", "$($openCenter[1])") | Out-Null
  Start-Sleep -Milliseconds 350

  $toolLayout = Dump-Layout -Name "$runIndex-$($tool.Id)-page"
  if ($null -eq (Find-TextNode -Node $toolLayout -Text $backText)) {
    throw "Tool page back action missing for $($tool.Id)"
  }
  $favoriteAction = Find-TextNode -Node $toolLayout -Text $favoriteText
  if ($null -eq $favoriteAction) {
    $favoriteAction = Find-TextNode -Node $toolLayout -Text $favoritedText
  }
  if ($null -eq $favoriteAction) {
    throw "Tool page favorite action missing for $($tool.Id)"
  }
  $passed += $tool
  Write-Output "PASS $($StartIndex + $passed.Count)/$($StartIndex + $Limit) $($tool.Id) $($tool.Name)"
}

Write-Output "Device route smoke passed: $($passed.Count)/$Limit tools on $Target"
