Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$iconDir = Join-Path $root 'assets\appgallery\icons'
New-Item -ItemType Directory -Force -Path $iconDir | Out-Null

Add-Type -AssemblyName System.Drawing

function New-IconBitmap {
  param(
    [Parameter(Mandatory=$true)][int]$Size,
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$false)][switch]$TransparentForeground,
    [Parameter(Mandatory=$false)][switch]$BackgroundOnly
  )

  $bitmap = New-Object System.Drawing.Bitmap $Size, $Size
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.Clear([System.Drawing.Color]::Transparent)

  $brand = [System.Drawing.ColorTranslator]::FromHtml('#A51482')
  $gold = [System.Drawing.ColorTranslator]::FromHtml('#FFD166')
  $white = [System.Drawing.Color]::White

  if (-not $TransparentForeground) {
    $graphics.Clear($brand)
  }

  if (-not $BackgroundOnly) {
    $scale = $Size / 108.0
    $brush = New-Object System.Drawing.SolidBrush $white
    $goldBrush = New-Object System.Drawing.SolidBrush $gold
    $graphics.FillRectangle($brush, [float](27*$scale), [float](31*$scale), [float](54*$scale), [float](10*$scale))
    $graphics.FillRectangle($brush, [float](27*$scale), [float](49*$scale), [float](54*$scale), [float](10*$scale))
    $graphics.FillRectangle($brush, [float](27*$scale), [float](67*$scale), [float](32*$scale), [float](10*$scale))
    $graphics.FillEllipse($goldBrush, [float](64*$scale), [float](63*$scale), [float](18*$scale), [float](18*$scale))
    $brush.Dispose()
    $goldBrush.Dispose()
  }

  $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose()
  $bitmap.Dispose()
}

New-IconBitmap -Size 1024 -Path (Join-Path $iconDir 'app_icon_1024.png')
New-IconBitmap -Size 216 -Path (Join-Path $iconDir 'app_icon_216.png')
New-IconBitmap -Size 1024 -Path (Join-Path $iconDir 'app_icon_foreground_1024.png') -TransparentForeground
New-IconBitmap -Size 1024 -Path (Join-Path $iconDir 'app_icon_background_1024.png') -BackgroundOnly

Write-Output "Generated AppGallery icon assets in $iconDir"
