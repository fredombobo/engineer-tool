Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$sourceDir = Join-Path $root 'assets\appgallery\screenshots\qa-evidence-2.1.0-berry-pink'
$outputDir = Join-Path $root 'assets\appgallery\screenshots\upload-ready-2.1.0-industrial-blue-1080x1920'
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

Add-Type -AssemblyName System.Drawing

$items = @(
  @{ source = '01-home.jpeg'; output = '01-home-56-tools-industrial-blue-1080x1920.jpg' },
  @{ source = '05-gas-reducer-result.jpeg'; output = '02-gas-reducer-result-industrial-blue-1080x1920.jpg' },
  @{ source = '06-pipe-spec-nps-selected.jpeg'; output = '03-pipe-spec-nps-selected-1080x1920.jpg' },
  @{ source = '08-hydraulic-circle-flow-selected.jpeg'; output = '04-hydraulic-gradient-selection-result-1080x1920.jpg' },
  @{ source = '10-parallel-selected.jpeg'; output = '05-pipe-parallel-selected-result-1080x1920.jpg' }
)

function Convert-Screenshot {
  param(
    [Parameter(Mandatory = $true)][string]$SourcePath,
    [Parameter(Mandatory = $true)][string]$OutputPath
  )

  $source = [System.Drawing.Image]::FromFile($SourcePath)
  try {
    # HarmonyOS screenshot_display includes a 127 px status area and a 91 px
    # navigation area on this 1260 x 2720 device. Remove only those system
    # regions, preserve the whole app window, then fit without stretching.
    $cropTop = 127
    $cropBottom = 2629
    if ($source.Width -ne 1260 -or $source.Height -ne 2720) {
      throw "Unexpected source size $($source.Width)x$($source.Height): $SourcePath"
    }

    $cropHeight = $cropBottom - $cropTop
    $canvas = [System.Drawing.Bitmap]::new(1080, 1920, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $canvas.SetResolution(96, 96)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    try {
      $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml('#F6F8FA'))
      $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
      $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
      $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

      $scale = [Math]::Min(1080.0 / $source.Width, 1920.0 / $cropHeight)
      $targetWidth = [int][Math]::Round($source.Width * $scale)
      $targetHeight = [int][Math]::Round($cropHeight * $scale)
      $targetX = [int][Math]::Floor((1080 - $targetWidth) / 2)
      $targetY = [int][Math]::Floor((1920 - $targetHeight) / 2)
      $sourceRect = [System.Drawing.Rectangle]::new(0, $cropTop, $source.Width, $cropHeight)
      $targetRect = [System.Drawing.Rectangle]::new($targetX, $targetY, $targetWidth, $targetHeight)
      $graphics.DrawImage($source, $targetRect, $sourceRect, [System.Drawing.GraphicsUnit]::Pixel)
    } finally {
      $graphics.Dispose()
    }

    try {
      $jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
        Where-Object { $_.MimeType -eq 'image/jpeg' } |
        Select-Object -First 1
      $encoderParams = [System.Drawing.Imaging.EncoderParameters]::new(1)
      $encoderParams.Param[0] = [System.Drawing.Imaging.EncoderParameter]::new(
        [System.Drawing.Imaging.Encoder]::Quality,
        [long]92
      )
      try {
        $canvas.Save($OutputPath, $jpegCodec, $encoderParams)
      } finally {
        $encoderParams.Dispose()
      }
    } finally {
      $canvas.Dispose()
    }
  } finally {
    $source.Dispose()
  }
}

foreach ($item in $items) {
  $sourcePath = Join-Path $sourceDir $item.source
  $outputPath = Join-Path $outputDir $item.output
  if (-not (Test-Path -LiteralPath $sourcePath)) {
    throw "Missing real-device screenshot: $sourcePath"
  }
  Convert-Screenshot -SourcePath $sourcePath -OutputPath $outputPath
}

Write-Output "Prepared $($items.Count) undistorted AppGallery screenshots at $outputDir"
