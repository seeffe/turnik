# Снимок экрана телефона (adb) в tools/out/<Name>.png и уменьшенная копия <Name>-s.png.
# Пример: .	ools\shot.ps1 warm1 "go('home')"  — сначала выполнит JS во вкладке, потом снимет экран.
param([string]$Name = 'ph', [string]$Js = '')
$sp = Split-Path $MyInvocation.MyCommand.Path
$out = Join-Path $sp 'out'; New-Item -ItemType Directory -Force $out | Out-Null
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
if ($Js) { node "$sp\phone.mjs" $Js; Start-Sleep -Milliseconds 700 }
& $adb shell screencap -p /sdcard/t.png
& $adb pull /sdcard/t.png "$out\$Name.png" | Out-Null
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile("$out\$Name.png")
$w = 540; $h = [int]($img.Height * $w / $img.Width)
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($img, 0, 0, $w, $h)
$img.Dispose(); $bmp.Save("$out\$Name-s.png"); $g.Dispose(); $bmp.Dispose()
"$out\$Name-s.png"
