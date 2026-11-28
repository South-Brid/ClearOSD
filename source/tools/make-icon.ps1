# Renders the ClearOSD gauge icon at every Explorer size, packs the results
# into a multi-image PNG-compressed app.ico (next to app.rc), and writes a
# preview strip to $env:TEMP\clearosd-icon-preview.png.
# Requires Windows PowerShell 5.1 (System.Drawing / GDI+).
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$icoPath = Join-Path $PSScriptRoot "..\app.ico"
$previewPath = Join-Path $env:TEMP "clearosd-icon-preview.png"

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

function Add-RoundRect($path, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
}

function New-RoundPen([System.Drawing.Color]$color, [float]$width) {
    $pen = New-Object System.Drawing.Pen $color, $width
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    return $pen
}

function New-IconBitmap([int]$size) {
    $small = $size -le 24
    $k = 4                        # supersample factor
    $s = [float]$size             # geometry is expressed in final px
    $rs = $size * $k
    $bmp = New-Object System.Drawing.Bitmap $rs, $rs
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    # background rounded square, ~3% inset, 22% corner radius, vertical gradient
    $inset = [Math]::Round($s * 0.03, 2)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    Add-RoundRect $path ($inset * $k) ($inset * $k) (($s - 2 * $inset) * $k) (($s - 2 * $inset) * $k) ($s * 0.22 * $k)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF 0, ([single]($inset * $k))),
        (New-Object System.Drawing.PointF 0, ([single](($s - $inset) * $k))),
        (C "#1c283b"), (C "#0e141e"))
    $g.FillPath($brush, $path)
    $brush.Dispose()
    if ($size -ge 48) {
        $pen = New-Object System.Drawing.Pen (C "#2c3d57"), ([single]([Math]::Max(1, $s / 128) * $k))
        $g.DrawPath($pen, $path)
        $pen.Dispose()
    }
    $path.Dispose()

    # gauge: 240-degree arc symmetric around the top (150 deg -> 30 deg in GDI+ coords)
    $cx = $s * 0.5 * $k
    $cy = $s * 0.58 * $k
    $r = $s * 0.30 * $k
    $startAngle = [single]150.0
    $sweep = [single]240.0
    $activeSweep = [single]($sweep * 0.7)

    $arcW = $s * 0.10
    if ($small) { $arcW = [Math]::Round($s * 0.13 * 2) / 2 }   # snap to .5 px
    if (-not $small) {
        $pen = New-RoundPen (C "#2c3d57") ($arcW * $k)
        $g.DrawArc($pen, [single]($cx - $r), [single]($cy - $r), [single]($r * 2), [single]($r * 2), $startAngle, $sweep)
        $pen.Dispose()
    }
    $pen = New-RoundPen (C "#8ee3b2") ($arcW * $k)
    $g.DrawArc($pen, [single]($cx - $r), [single]($cy - $r), [single]($r * 2), [single]($r * 2), $startAngle, $activeSweep)
    $pen.Dispose()

    # needle toward the end of the active sweep
    $rad = ($startAngle + $activeSweep) * [Math]::PI / 180.0
    $needleW = $s * 0.075
    if ($small) { $needleW = [Math]::Round($s * 0.10 * 2) / 2 }
    $pen = New-RoundPen (C "#eaf7f0") ($needleW * $k)
    $g.DrawLine($pen, [single]$cx, [single]$cy,
        [single]($cx + [Math]::Cos($rad) * $s * 0.26 * $k),
        [single]($cy + [Math]::Sin($rad) * $s * 0.26 * $k))
    $pen.Dispose()

    # hub
    $hr = $s * 0.07 * $k
    $hub = New-Object System.Drawing.SolidBrush (C "#8ee3b2")
    $g.FillEllipse($hub, [single]($cx - $hr), [single]($cy - $hr), [single]($hr * 2), [single]($hr * 2))
    $hub.Dispose()
    $g.Dispose()

    $final = New-Object System.Drawing.Bitmap $size, $size
    $fg = [System.Drawing.Graphics]::FromImage($final)
    $fg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $fg.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $fg.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $fg.DrawImage($bmp, 0, 0, $size, $size)
    $fg.Dispose()
    $bmp.Dispose()
    return $final
}

# render every size once; reuse for the ICO and the preview
$bitmaps = @{}
$pngs = @()
foreach ($size in $sizes) {
    $bmp = New-IconBitmap $size
    $bitmaps[$size] = $bmp
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $pngs += ,([PSCustomObject]@{ Size = $size; Bytes = $ms.ToArray() })
    $ms.Dispose()
}

# multi-image ICO: ICONDIR + ICONDIRENTRY[] + PNG payloads (0 = 256px)
$ms = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter $ms
$bw.Write([uint16]0)
$bw.Write([uint16]1)
$bw.Write([uint16]$pngs.Count)
$offset = 6 + 16 * $pngs.Count
foreach ($p in $pngs) {
    $b = $p.Size; if ($b -ge 256) { $b = 0 }
    $bw.Write([byte]$b)                    # width
    $bw.Write([byte]$b)                    # height
    $bw.Write([byte]0)                     # palette
    $bw.Write([byte]0)                     # reserved
    $bw.Write([uint16]1)                   # planes
    $bw.Write([uint16]32)                  # bpp
    $bw.Write([uint32]$p.Bytes.Length)
    $bw.Write([uint32]$offset)
    $offset += $p.Bytes.Length
}
foreach ($p in $pngs) { $bw.Write($p.Bytes) }
$bw.Flush()
[System.IO.File]::WriteAllBytes($icoPath, $ms.ToArray())
$bw.Dispose()

# preview: all sizes on mid-gray, plus the 256 render on white underneath
$pad = 16
$labelH = 18
$stripW = ($sizes | Measure-Object -Sum).Sum + $pad * ($sizes.Count + 1)
$stripH = 256 + $labelH + 2 * $pad
$bottomH = 256 + 2 * $pad
$pw = [int]([Math]::Max($stripW, 256 + 2 * $pad))
$ph = [int]($stripH + $bottomH)
$preview = New-Object System.Drawing.Bitmap $pw, $ph
$pg = [System.Drawing.Graphics]::FromImage($preview)
$pg.Clear([System.Drawing.Color]::FromArgb(128, 128, 128))
$pg.FillRectangle([System.Drawing.Brushes]::White, 0, $stripH, $pw, $bottomH)
$pg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$font = New-Object System.Drawing.Font "Segoe UI", 8
$labelBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$x = $pad
foreach ($size in $sizes) {
    $y = $pad + [int]((256 - $size) / 2)
    $pg.DrawImage($bitmaps[$size], $x, $y, $size, $size)
    $pg.DrawString("$size", $font, $labelBrush, $x, $pad + 256 + 2)
    $x += $size + $pad
}
$pg.DrawImage($bitmaps[256], [int](($pw - 256) / 2), $stripH + $pad, 256, 256)
$preview.Save($previewPath, [System.Drawing.Imaging.ImageFormat]::Png)

$font.Dispose(); $labelBrush.Dispose(); $pg.Dispose(); $preview.Dispose()
foreach ($bmp in $bitmaps.Values) { $bmp.Dispose() }

Write-Host "Wrote $icoPath ($([IO.FileInfo]::new($icoPath).Length) bytes)"
Write-Host "Wrote $previewPath"
