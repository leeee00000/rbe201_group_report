param([switch]$DetailsOnly)
# Run in PowerShell 7 on Windows. Rectangles use source pixels, origin at top left.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$src = Join-Path $PSScriptRoot 'assets'
$out = Join-Path $PSScriptRoot 'figures'
[void][System.IO.Directory]::CreateDirectory($out)
function Save-MechanicalCrop($inputName,$outputName,[int]$x,[int]$y,[int]$width,[int]$height) {
    $original = [Drawing.Bitmap]::new((Join-Path $src $inputName))
    try {
        if ($x -lt 0 -or $y -lt 0 -or $x+$width -gt $original.Width -or $y+$height -gt $original.Height) { throw $inputName }
        $cut = $original.Clone([Drawing.Rectangle]::new($x,$y,$width,$height),[Drawing.Imaging.PixelFormat]::Format24bppRgb)
        try {
            $dest = Join-Path $out $outputName
            if ($outputName.EndsWith('.jpg')) {
                $scale = [Math]::Min(1.0, 1400.0 / [Math]::Max($width,$height))
                $small = [Drawing.Bitmap]::new([int]($width*$scale),[int]($height*$scale))
                $g = [Drawing.Graphics]::FromImage($small)
                $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g.DrawImage($cut,0,0,$small.Width,$small.Height)
                $g.Dispose()
                $codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
                $options = [Drawing.Imaging.EncoderParameters]::new(1)
                $options.Param[0] = [Drawing.Imaging.EncoderParameter]::new([Drawing.Imaging.Encoder]::Quality,[long]90)
                $small.Save($dest,$codec,$options)
                $small.Dispose()
                $options.Dispose()
            } else { $cut.Save($dest,[Drawing.Imaging.ImageFormat]::Png) }
        } finally { $cut.Dispose() }
    } finally { $original.Dispose() }
}
Save-MechanicalCrop 'cad/小车装配 工图.JPG' 'end-view.png' 676 349 238 295
Save-MechanicalCrop 'cad/小车装配 工图.JPG' 'underside.png' 496 675 420 393
Save-MechanicalCrop 'cad/底盘气泡.png' 'coupler.png' 583 310 136 112
if ($DetailsOnly) { return }
Save-MechanicalCrop 'photos/无壳.jpg' 'open.jpg' 452 120 3050 2928
Save-MechanicalCrop 'photos/带提手.jpg' 'handle.jpg' 785 0 3050 2928
Save-MechanicalCrop 'photos/带壳关闭.jpg' 'closed.jpg' 552 64 3050 2928
Save-MechanicalCrop 'photos/无壳俯视.jpg' 'plan.jpg' 1180 640 1540 1320
Save-MechanicalCrop 'cad/基本组件气泡.png' 'layout.png' 42 0 1520 992
Save-MechanicalCrop 'cad/底盘气泡.png' 'drive.png' 20 28 1572 910
Save-MechanicalCrop 'cad/小车装配 工图.JPG' 'side.png' 1140 680 284 390
Save-MechanicalCrop 'cad/滑轨气泡.png' 'guide.png' 51 10 1703 865
Save-MechanicalCrop 'photos/无壳正视.jpg' 'front.jpg' 1340 1270 1510 1460
Save-MechanicalCrop 'cad/提手连接示意.png' 'pins.png' 123 442 888 481
Save-MechanicalCrop 'photos/手提示意.jpg' 'lift.jpg' 1120 78 2220 2780
Save-MechanicalCrop 'cad/欧翼开启后视.png' 'pivot.png' 80 40 920 1000
Save-MechanicalCrop 'photos/后壳开启 后视.jpg' 'access.jpg' 1120 20 2160 2640
