# Generates the CsvKit package icon: icon.png, 128x128.
# Run from the repository root: pwsh ./dev/generate-icon.ps1
Add-Type -AssemblyName System.Drawing

$size = 128
$out = Join-Path $PSScriptRoot '..\icon.png'

$bitmap = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::Transparent)

# Rounded square background.
$radius = 26
$rect = New-Object System.Drawing.Rectangle 4, 4, 120, 120
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$d = $radius * 2
$path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
$path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
$path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
$path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
$path.CloseFigure()

$background = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, ([System.Drawing.Color]::FromArgb(255, 22, 48, 84)), ([System.Drawing.Color]::FromArgb(255, 15, 33, 58)), 45.0
$g.FillPath($background, $path)

# Three field rows of a CSV, the last one shorter: the comma is the mark.
$field = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 236, 241, 248))
$accent = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 245, 166, 35))
$g.FillRectangle($field, 24, 26, 46, 9)
$g.FillRectangle($accent, 76, 26, 28, 9)
$g.FillRectangle($field, 24, 44, 80, 9)
$g.FillRectangle($field, 24, 62, 34, 9)
$g.FillRectangle($accent, 64, 62, 40, 9)

# Wordmark.
$font = New-Object System.Drawing.Font 'Segoe UI', 27, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
$format = New-Object System.Drawing.StringFormat
$format.Alignment = [System.Drawing.StringAlignment]::Center
$format.LineAlignment = [System.Drawing.StringAlignment]::Center
$g.DrawString('Csv', $font, $field, (New-Object System.Drawing.RectangleF 4, 76, 120, 44), $format)

$g.Dispose()
$bitmap.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()
Write-Host "Wrote $((Resolve-Path $out).Path)"
