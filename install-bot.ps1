# MahSurat Stream Bot installer (Windows PowerShell)
param([string]$InstallDir = "", [switch]$Telegram)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

$Repo = "__REPO__"
$Base = "https://github.com/$Repo/releases/download/bot-latest"
if (-not $InstallDir) { $InstallDir = Join-Path $env:LOCALAPPDATA "Programs\MovieBox-TgBot\bin" }
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

$tmp = Join-Path $env:TEMP "moviebox-tgbot.zip"
Write-Host "  > Downloading bot"
Invoke-WebRequest "$Base/MovieBoxBot_Windows_x64.zip" -OutFile $tmp
Expand-Archive -Path $tmp -DestinationPath $InstallDir -Force
Remove-Item $tmp -Force

# cloudflared (free tunnel) is only needed when you run the bot inside Telegram:
#   $env:MOVIEBOX_TELEGRAM = 1   (before the install command)   or   -Telegram
$cf = Join-Path $InstallDir "cloudflared.exe"
if (($Telegram -or $env:MOVIEBOX_TELEGRAM) -and -not (Test-Path $cf)) {
    Write-Host "  > Downloading cloudflared (free tunnel for the in-Telegram player)"
    try { Invoke-WebRequest "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile $cf }
    catch { Write-Host "  ! could not download cloudflared (player buttons will be disabled)" -ForegroundColor Yellow }
}

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (($userPath -split ";") -notcontains $InstallDir) {
    [Environment]::SetEnvironmentVariable("Path", ($userPath.TrimEnd(";") + ";" + $InstallDir), "User")
    $env:Path += ";$InstallDir"
}
Write-Host ""
Write-Host "  + Installed to $InstallDir" -ForegroundColor Green
Write-Host ""
Write-Host "  Start the app any time with:  moviebox-tgbot"
Write-Host "  It opens in your browser. No Telegram and no bot token needed."
Write-Host "  (To run it as a Telegram bot instead:  moviebox-tgbot --token YOUR_BOT_TOKEN)"
if (-not $env:MOVIEBOX_NOSTART) {
    $exe = Join-Path $InstallDir "moviebox-tgbot.exe"
    if (Test-Path $exe) {
        Write-Host ""
        Write-Host "  Starting it now..." -ForegroundColor Green
        Start-Process -FilePath $exe
    }
}
