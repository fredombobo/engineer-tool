Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$iconDir = Join-Path $root 'assets\appgallery\icons'
$markPath = Join-Path $iconDir 'app_icon_mark_source.png'
New-Item -ItemType Directory -Force -Path $iconDir | Out-Null

if (-not (Test-Path -LiteralPath $markPath)) {
  throw "Generated transparent icon mark is missing: $markPath"
}

Add-Type -AssemblyName System.Drawing

function New-Canvas {
  param([Parameter(Mandatory=$true)][int]$Size)

  $bitmap = New-Object System.Drawing.Bitmap $Size, $Size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $bitmap.SetResolution(96, 96)
  return $bitmap
}

function Set-HighQualityGraphics {
  param([Parameter(Mandatory=$true)][System.Drawing.Graphics]$Graphics)

  $Graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $Graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $Graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $Graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
}

function New-IndustrialBackground {
  param([Parameter(Mandatory=$true)][int]$Size)

  $bitmap = New-Canvas -Size $Size
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  Set-HighQualityGraphics -Graphics $graphics

  $deepBerry = [System.Drawing.ColorTranslator]::FromHtml('#5A153A')
  $rose = [System.Drawing.ColorTranslator]::FromHtml('#D94F8A')
  $gradient = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    [System.Drawing.Rectangle]::new(0, 0, $Size, $Size),
    $deepBerry,
    $rose,
    42.0
  )
  $graphics.FillRectangle($gradient, 0, 0, $Size, $Size)

  $glowBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(52, 255, 181, 211))
  $graphics.FillEllipse($glowBrush, [int]($Size * 0.13), [int]($Size * 0.08), [int]($Size * 0.78), [int]($Size * 0.78))

  $gridPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(28, 255, 220, 235), [float][Math]::Max(1, $Size / 1024))
  $gridStep = [int]($Size / 8)
  for ($offset = $gridStep; $offset -lt $Size; $offset += $gridStep) {
    $graphics.DrawLine($gridPen, $offset, 0, $offset, $Size)
    $graphics.DrawLine($gridPen, 0, $offset, $Size, $offset)
  }

  $finePen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(12, 255, 220, 235), [float][Math]::Max(1, $Size / 2048))
  $fineStep = [int]($Size / 32)
  for ($offset = $fineStep; $offset -lt $Size; $offset += $fineStep) {
    if (($offset % $gridStep) -ne 0) {
      $graphics.DrawLine($finePen, $offset, 0, $offset, $Size)
      $graphics.DrawLine($finePen, 0, $offset, $Size, $offset)
    }
  }

  $finePen.Dispose()
  $gridPen.Dispose()
  $glowBrush.Dispose()
  $gradient.Dispose()
  $graphics.Dispose()
  return $bitmap
}

function New-IconForeground {
  param(
    [Parameter(Mandatory=$true)][int]$Size,
    [Parameter(Mandatory=$true)][string]$SourcePath
  )

  $bitmap = New-Canvas -Size $Size
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  Set-HighQualityGraphics -Graphics $graphics
  $graphics.Clear([System.Drawing.Color]::Transparent)

  $source = [System.Drawing.Image]::FromFile($SourcePath)
  try {
    $targetHeight = [int]($Size * 0.70)
    $targetWidth = [int]($targetHeight * $source.Width / $source.Height)
    $targetX = [int](($Size - $targetWidth) / 2)
    $targetY = [int](($Size - $targetHeight) / 2)
    $destination = [System.Drawing.Rectangle]::new($targetX, $targetY, $targetWidth, $targetHeight)
    $graphics.DrawImage($source, $destination)
  } finally {
    $source.Dispose()
    $graphics.Dispose()
  }
  return $bitmap
}

function Save-Png {
  param(
    [Parameter(Mandatory=$true)][System.Drawing.Bitmap]$Bitmap,
    [Parameter(Mandatory=$true)][string]$Path
  )

  $Bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
}

function Save-ResizedPng {
  param(
    [Parameter(Mandatory=$true)][System.Drawing.Bitmap]$Source,
    [Parameter(Mandatory=$true)][int]$Size,
    [Parameter(Mandatory=$true)][string]$Path
  )

  $bitmap = New-Canvas -Size $Size
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  Set-HighQualityGraphics -Graphics $graphics
  $graphics.DrawImage($Source, [System.Drawing.Rectangle]::new(0, 0, $Size, $Size))
  $graphics.Dispose()
  Save-Png -Bitmap $bitmap -Path $Path
  $bitmap.Dispose()
}

$background = New-IndustrialBackground -Size 1024
$foreground = New-IconForeground -Size 1024 -SourcePath $markPath
$composite = New-Canvas -Size 1024
$compositeGraphics = [System.Drawing.Graphics]::FromImage($composite)
Set-HighQualityGraphics -Graphics $compositeGraphics
$compositeGraphics.DrawImage($background, 0, 0)
$compositeGraphics.DrawImage($foreground, 0, 0)
$compositeGraphics.Dispose()

Save-Png -Bitmap $background -Path (Join-Path $iconDir 'app_icon_background_1024.png')
Save-Png -Bitmap $foreground -Path (Join-Path $iconDir 'app_icon_foreground_1024.png')
Save-Png -Bitmap $composite -Path (Join-Path $iconDir 'app_icon_1024.png')
Save-ResizedPng -Source $composite -Size 216 -Path (Join-Path $iconDir 'app_icon_216.png')

$background.Dispose()
$foreground.Dispose()
$composite.Dispose()

Write-Output "Generated premium layered AppGallery icon assets in $iconDir"
