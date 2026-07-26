param(
  [Parameter(Mandatory = $true)]
  [datetime]$NotBeforeUtc
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$reportDirectory = Join-Path $root '.hvigor\report'
$coveragePath = Join-Path $root 'entry\.test\default\outputs\test\reports\coverageReport.json'
$deadline = [datetime]::UtcNow.AddSeconds(90)

while ([datetime]::UtcNow -lt $deadline) {
  if (Test-Path -LiteralPath $coveragePath) {
    $coverageWriteTime = (Get-Item -LiteralPath $coveragePath).LastWriteTimeUtc
    if ($coverageWriteTime -gt $NotBeforeUtc) {
      Start-Sleep -Seconds 2
      $latestReport = Get-ChildItem -LiteralPath $reportDirectory -Filter 'report-*.json' |
        Where-Object { $_.LastWriteTimeUtc -gt $NotBeforeUtc } |
        Sort-Object LastWriteTimeUtc -Descending |
        Select-Object -First 1
      if ($null -eq $latestReport) {
        Start-Sleep -Seconds 1
        continue
      }

      $reportText = Get-Content -Raw -LiteralPath $latestReport.FullName
      if ($reportText -match 'AssertException|Error in ') {
        throw "Hypium regression failure recorded in $($latestReport.Name)"
      }
      if ($reportText -notmatch 'Finished :entry:default@GenerateUnitTestResult') {
        Start-Sleep -Seconds 1
        continue
      }

      $coverage = Get-Content -Raw -LiteralPath $coveragePath | ConvertFrom-Json
      Write-Output "Hypium regression passed: lines=$($coverage.summary.lines.pct)% functions=$($coverage.summary.functions.pct)% branches=$($coverage.summary.branches.pct)%"
      exit 0
    }
  }
  Start-Sleep -Seconds 1
}

throw 'Timed out waiting for Hypium regression report'
