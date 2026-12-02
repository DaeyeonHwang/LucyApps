# 블록 타워 앱 아이콘 만들기 (블록 4개 + 꼭대기 블록 친구). 실행: powershell -File tools\make-block-icons.ps1
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot '..\block-tower\icons'
New-Item -ItemType Directory -Force $out | Out-Null

function C([int]$r,[int]$g,[int]$b){ [System.Drawing.Color]::FromArgb($r,$g,$b) }
function RoundRect([single]$x,[single]$y,[single]$w,[single]$h,[single]$r){
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r*2
  $p.AddArc($x,$y,$d,$d,180,90); $p.AddArc($x+$w-$d,$y,$d,$d,270,90)
  $p.AddArc($x+$w-$d,$y+$h-$d,$d,$d,0,90); $p.AddArc($x,$y+$h-$d,$d,$d,90,90)
  $p.CloseFigure(); return $p
}
function Brick($g,[single]$x,[single]$y,[single]$w,[single]$h,$fill,$dark,$ink,[single]$lw){
  $sw=[single]($w*0.26); $sh=[single]($h*0.2)
  foreach ($sx in @([single]($x+$w*0.14), [single]($x+$w*0.6))) {
    $sp = RoundRect $sx ([single]($y-$sh*0.8)) $sw $sh ([single]($sh*0.3))
    $g.FillPath((New-Object System.Drawing.SolidBrush $fill), $sp); $g.DrawPath((New-Object System.Drawing.Pen $ink, ([single]($lw*0.8))), $sp)
  }
  $bp = RoundRect $x $y $w $h ([single]($w*0.14))
  $g.FillPath((New-Object System.Drawing.SolidBrush $fill), $bp)
  $shade = RoundRect ([single]($x+$w*0.07)) ([single]($y+$h*0.72)) ([single]($w*0.86)) ([single]($h*0.16)) ([single]($h*0.08))
  $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(140,$dark))), $shade)
  $hi = RoundRect ([single]($x+$w*0.12)) ([single]($y+$h*0.14)) ([single]($w*0.28)) ([single]($h*0.11)) ([single]($h*0.05))
  $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(150,255,255,255))), $hi)
  $g.DrawPath((New-Object System.Drawing.Pen $ink, $lw), $bp)
}

function Draw-Icon([int]$size, [string]$path, [bool]$maskable) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $blue = C 47 107 255; $ink = C 30 42 74
  if ($maskable) { $g.Clear($blue) } else {
    $g.Clear([System.Drawing.Color]::Transparent)
    $bg = RoundRect 0 0 ([single]($size-1)) ([single]($size-1)) ([single]($size*0.22))
    $g.FillPath((New-Object System.Drawing.SolidBrush $blue), $bg)
  }
  $scale = if ($maskable) { 0.50 } else { 0.64 }
  $cw = [single]($size*$scale); $lw = [single]($size*0.018)
  $bw = [single]($cw/2 - $size*0.01); $bh = [single]($bw*0.74)
  $x0 = [single](($size-$cw)/2); $gap=[single]($size*0.02)
  $buddy = [single]($bw*0.62)
  $totalH = $buddy + $bh*2 + $gap*2 + $size*0.03
  $y0 = [single](($size-$totalH)/2 + $buddy + $gap)
  # 위층: 보라, 초록 / 아래층: 노랑, 하늘
  Brick $g $x0 $y0 $bw $bh (C 167 123 255) (C 123 79 217) $ink $lw
  Brick $g ([single]($x0+$bw+$size*0.02)) $y0 $bw $bh (C 61 203 122) (C 37 154 87) $ink $lw
  $y1 = [single]($y0+$bh+$gap)
  Brick $g $x0 $y1 $bw $bh (C 255 201 60) (C 217 154 0) $ink $lw
  Brick $g ([single]($x0+$bw+$size*0.02)) $y1 $bw $bh (C 46 196 230) (C 21 146 181) $ink $lw
  # 블록 친구 (빨강, 웃는 얼굴)
  $bx = [single]($size/2 - $buddy/2); $by = [single]($y0 - $buddy - $gap*0.6)
  Brick $g $bx $by $buddy ([single]($buddy*0.92)) (C 255 90 95) (C 201 59 64) $ink $lw
  $er = [single]($buddy*0.08)
  $inkB = New-Object System.Drawing.SolidBrush $ink
  $g.FillEllipse($inkB, [single]($bx+$buddy*0.32-$er), [single]($by+$buddy*0.36-$er), $er*2, $er*2)
  $g.FillEllipse($inkB, [single]($bx+$buddy*0.68-$er), [single]($by+$buddy*0.36-$er), $er*2, $er*2)
  $smile = New-Object System.Drawing.Pen $ink, ([single]($lw*0.9))
  $smile.StartCap = 'Round'; $smile.EndCap = 'Round'
  $g.DrawArc($smile, [single]($bx+$buddy*0.33), [single]($by+$buddy*0.38), [single]($buddy*0.34), [single]($buddy*0.24), 20, 140)
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}

Draw-Icon 192 (Join-Path $out 'icon-192.png') $false
Draw-Icon 512 (Join-Path $out 'icon-512.png') $false
Draw-Icon 512 (Join-Path $out 'maskable-512.png') $true
Draw-Icon 180 (Join-Path $out 'apple-touch-icon.png') $true
"icons done"
