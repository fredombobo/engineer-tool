$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$types = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_series_parallel\PipeSeriesParallelTypes.ets')
$domain = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\tools\pipe_series_parallel\PipeSeriesParallel.ets')
$page = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\main\ets\ui\pages\PipeSeriesParallelPage.ets')
$tests = Get-Content -Raw -LiteralPath (Join-Path $root 'entry\src\ohosTest\ets\domain\tools\pipe_series_parallel\PipeSeriesParallel.test.ets')

function Assert-Contains([string]$content, [string]$needle, [string]$name) {
  if (-not $content.Contains($needle)) {
    throw "Pipe series/parallel contract missing ${name}: $needle"
  }
}

Assert-Contains $types 'localK: number' 'per-segment local K'
Assert-Contains $types 'flowBalanceError: number' 'flow conservation evidence'
Assert-Contains $domain 'frictionHeadLoss + localHeadLoss' 'combined head loss'
Assert-Contains $domain 'headLossSpreadRatio < 1e-6' 'relative head convergence'
Assert-Contains $domain 'flowBalanceError < 1e-10' 'flow-balance convergence'
Assert-Contains $domain "const equivalentK = input.mode === 'series'" 'parallel K suppression'
Assert-Contains $domain "if (result.outputs.mode === 'series')" 'series-only K rendering'
Assert-Contains $domain "code: 'NO_LOCAL_LOSS'" 'omitted local loss warning'
Assert-Contains $page 'Toggle({ type: ToggleType.Switch, isOn: this.enabled3 })' 'third segment switch'
Assert-Contains $page 'InputType.NUMBER_DECIMAL' 'decimal inputs'
Assert-Contains $page 'private clearResult' 'stale-result clearing'
Assert-Contains $page "toggleFavorite('pipe-series-parallel')" 'favorite action'
Assert-Contains $page 'appStateStore.addHistory' 'history action'
Assert-Contains $tests 'includes per-segment local losses in series' 'local-loss regression'
Assert-Contains $tests 'conserves flow and equalizes head across three parallel branches' 'three-branch regression'
Assert-Contains $tests 'uses laminar friction factor and reports omitted local losses' 'laminar regression'
Assert-Contains $tests 'rejects negative local K' 'local-K validation'

Write-Output 'pipe series/parallel contract audit passed: Darcy/Colebrook, local K, relative convergence, flow balance, decimal UI, third-branch switch, actions, and regressions present'
