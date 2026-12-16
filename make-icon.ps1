param([string]$Out = "$PSScriptRoot\server-icon.png")
# Draws the Winter Wonderland server icon (64x64). Drawn big at 256 px, then shrunk for smooth edges.
Add-Type -AssemblyName System.Drawing
$S = 256
$big = New-Object System.Drawing.Bitmap $S, $S
$g = [System.Drawing.Graphics]::FromImage($big)
$g.SmoothingMode = 'AntiAlias'
function C($r, $gg, $b, $a = 255) { [System.Drawing.Color]::FromArgb($a, $r, $gg, $b) }
function Brush($c) { New-Object System.Drawing.SolidBrush $c }
function P($x, $y) { New-Object System.Drawing.PointF $x, $y }

# night sky
$rect = New-Object System.Drawing.Rectangle 0, 0, $S, $S
$sky = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, (C 12 20 58), (C 58 36 110), 90
$g.FillRectangle($sky, $rect)

# snowflakes / stars
$rnd = New-Object System.Random 7
for ($i = 0; $i -lt 55; $i++) {
  $x = $rnd.Next(0, $S); $y = $rnd.Next(0, 190); $r = $rnd.Next(2, 6)
  $g.FillEllipse((Brush (C 255 255 255 ($rnd.Next(120, 255)))), $x, $y, $r, $r)
}

# moon
$g.FillEllipse((Brush (C 255 248 210 60)), 180, 18, 62, 62)
$g.FillEllipse((Brush (C 255 248 215)), 190, 28, 42, 42)

# snow hills
$g.FillEllipse((Brush (C 200 220 245)), -60, 200, 230, 120)
$g.FillEllipse((Brush (C 235 243 255)), 90, 190, 240, 130)
$g.FillRectangle((Brush (C 235 243 255)), 0, 236, $S, 20)

# tree trunk
$g.FillRectangle((Brush (C 110 62 30)), 116, 200, 24, 30)

# tree layers (bottom to top), with snow on each edge
$layers = @(@(208, 92, 150), @(168, 74, 112), @(130, 56, 76), @(94, 40, 42))
foreach ($l in $layers) {
  $base = $l[0]; $half = $l[1]; $top = $l[2]
  $tri = [System.Drawing.PointF[]]@((P 128 $top), (P (128 - $half) $base), (P (128 + $half) $base))
  $g.FillPolygon((Brush (C 22 120 58)), $tri)
  $shade = [System.Drawing.PointF[]]@((P 128 $top), (P 128 $base), (P (128 + $half) $base))
  $g.FillPolygon((Brush (C 14 92 44)), $shade)
  $snowPen = New-Object System.Drawing.Pen (C 245 250 255), 7
  $snowPen.StartCap = 'Round'; $snowPen.EndCap = 'Round'
  $g.DrawLine($snowPen, (128 - $half + 6), ($base - 3), (128 + $half - 6), ($base - 3))
}

# ornaments
$orn = @(@(100, 190, 'r'), @(150, 185, 'y'), @(124, 160, 'b'), @(92, 152, 'y'), @(160, 148, 'r'), @(112, 118, 'r'), @(142, 112, 'b'), @(128, 82, 'y'))
foreach ($o in $orn) {
  $col = switch ($o[2]) { 'r' { C 230 40 50 } 'y' { C 255 205 40 } default { C 70 170 255 } }
  $g.FillEllipse((Brush $col), ($o[0] - 7), ($o[1] - 7), 14, 14)
  $g.FillEllipse((Brush (C 255 255 255 170)), ($o[0] - 4), ($o[1] - 5), 5, 5)
}

# star on top (with glow)
$g.FillEllipse((Brush (C 255 220 80 70)), 100, 10, 56, 56)
$pts = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
for ($k = 0; $k -lt 10; $k++) {
  $ang = -[Math]::PI / 2 + $k * [Math]::PI / 5
  $rad = if ($k % 2 -eq 0) { 24 } else { 10 }
  $pts.Add((P (128 + $rad * [Math]::Cos($ang)) (38 + $rad * [Math]::Sin($ang))))
}
$g.FillPolygon((Brush (C 255 214 50)), $pts.ToArray())
$g.DrawPolygon((New-Object System.Drawing.Pen (C 230 160 20), 2), $pts.ToArray())

# little gifts
$g.FillRectangle((Brush (C 220 40 50)), 58, 214, 30, 24); $g.FillRectangle((Brush (C 255 215 60)), 70, 214, 6, 24)
$g.FillRectangle((Brush (C 60 150 240)), 170, 218, 26, 20); $g.FillRectangle((Brush (C 250 250 250)), 180, 218, 6, 20)

# shrink to 64x64
$small = New-Object System.Drawing.Bitmap 64, 64
$g2 = [System.Drawing.Graphics]::FromImage($small)
$g2.InterpolationMode = 'HighQualityBicubic'; $g2.SmoothingMode = 'AntiAlias'; $g2.PixelOffsetMode = 'HighQuality'
$g2.DrawImage($big, 0, 0, 64, 64)
$small.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$big.Save(($Out -replace '\.png$', '-big.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $g2.Dispose(); $big.Dispose(); $small.Dispose()
"saved $Out"
