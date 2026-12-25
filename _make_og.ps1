Add-Type -AssemblyName System.Drawing

$W = 1200; $H = 630
$dir = "C:\Users\Johno\OneDrive\GIGSCOUT\freelancegighub"
$out = Join-Path $dir "assets\og-card.png"

$ink      = [System.Drawing.ColorTranslator]::FromHtml("#181008")
$gold     = [System.Drawing.ColorTranslator]::FromHtml("#B8922A")
$goldPale = [System.Drawing.ColorTranslator]::FromHtml("#EFE2BE")
$white    = [System.Drawing.Color]::White

$bmp = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

# background
$g.Clear($ink)

# warm glow behind the screenshot side
$glowRect = New-Object System.Drawing.Rectangle(620, -120, 700, 880)
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddEllipse($glowRect)
$brushGlow = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
$brushGlow.CenterColor = [System.Drawing.Color]::FromArgb(48, 184, 146, 42)
$brushGlow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 24, 16, 8))
$g.FillPath($brushGlow, $path)
$brushGlow.Dispose(); $path.Dispose()

# gold rule down the left edge
$brushGold = New-Object System.Drawing.SolidBrush($gold)
$g.FillRectangle($brushGold, 0, 0, 10, $H)

# --- text column -----------------------------------------------------------
$fLabel = New-Object System.Drawing.Font("Segoe UI Semibold", 17, [System.Drawing.FontStyle]::Bold)
$fHead  = New-Object System.Drawing.Font("Segoe UI", 55, [System.Drawing.FontStyle]::Bold)
$fSub   = New-Object System.Drawing.Font("Segoe UI", 21, [System.Drawing.FontStyle]::Regular)
$fUrl   = New-Object System.Drawing.Font("Segoe UI Semibold", 19, [System.Drawing.FontStyle]::Bold)

$brushWhite = New-Object System.Drawing.SolidBrush($white)
$brushPale  = New-Object System.Drawing.SolidBrush($goldPale)

$x = 64
$g.DrawString("LIVE ON LINKEDIN & X", $fLabel, $brushGold, $x, 70)

$g.DrawString("Real hiring posts.",   $fHead, $brushWhite, ($x - 6), 116)
$g.DrawString("On your phone.",       $fHead, $brushWhite, ($x - 6), 192)

$g.DrawString("Telegram alerts the moment someone", $fSub, $brushPale, $x, 300)
$g.DrawString("posts that they are hiring.",        $fSub, $brushPale, $x, 336)

$g.DrawString("No bidding. No Connects. No commission.", $fSub, $brushPale, $x, 392)

# pill with the domain
$pillW = 290; $pillH = 54; $pillX = $x; $pillY = 470
$pill = New-Object System.Drawing.Drawing2D.GraphicsPath
$r = 27
$pill.AddArc($pillX, $pillY, $r*2, $pillH, 90, 180)
$pill.AddArc(($pillX + $pillW - $r*2), $pillY, $r*2, $pillH, 270, 180)
$pill.CloseFigure()
$g.FillPath($brushGold, $pill)
$brushInk = New-Object System.Drawing.SolidBrush($ink)
$g.DrawString("gigscout.online", $fUrl, $brushInk, ($pillX + 34), ($pillY + 14))
$pill.Dispose()

# --- screenshot ------------------------------------------------------------
$shotPath = Join-Path $dir "assets\alert-web-developer.png"
if (Test-Path $shotPath) {
    $shot = [System.Drawing.Image]::FromFile($shotPath)
    $targetH = 500
    $scale = $targetH / $shot.Height
    $targetW = [int]($shot.Width * $scale)
    $sx = 780; $sy = 65

    # soft shadow
    $brushShadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 0, 0, 0))
    $g.FillRectangle($brushShadow, ($sx + 10), ($sy + 12), $targetW, $targetH)
    $brushShadow.Dispose()

    $g.DrawImage($shot, $sx, $sy, $targetW, $targetH)

    $penGold = New-Object System.Drawing.Pen($gold, 3)
    $g.DrawRectangle($penGold, $sx, $sy, $targetW, $targetH)
    $penGold.Dispose()
    $shot.Dispose()
}

$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose(); $bmp.Dispose()
$fLabel.Dispose(); $fHead.Dispose(); $fSub.Dispose(); $fUrl.Dispose()
$brushWhite.Dispose(); $brushPale.Dispose(); $brushGold.Dispose(); $brushInk.Dispose()

$fi = Get-Item $out
Write-Output ("created: {0}  ({1} KB)" -f $fi.Name, [math]::Round($fi.Length/1KB))
