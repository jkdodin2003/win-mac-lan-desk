<#
.SYNOPSIS
  One-click Windows setup for win-mac-lan-desk (Deskflow + SyncClipboard).

.DESCRIPTION
  1. Optionally installs Deskflow (latest or pinned) and SyncClipboard from GitHub Releases.
  2. Generates a random username/password (or accepts custom values).
  3. Writes SyncClipboard.json with built-in LAN server (default port 5033),
     Proxy.Type = None, CheckUpdateOnStartUp = false, 100 MB max file size.
  4. Adds a LAN-only Windows Firewall inbound rule (TCP 5033, RemoteAddress LocalSubnet).
  5. Disables Deskflow clipboard sharing to prevent dual-clipboard conflicts.
  6. Starts SyncClipboard detached via explorer.exe so it stays alive after script exit.

.EXAMPLE
  Set-ExecutionPolicy -Scope Process Bypass -Force
  .\scripts\setup-windows.ps1
#>

param(
  [string]$Port = '5033',
  [string]$UserName = 'lanclip',
  [string]$Password = '',
  [int]$MaxFileMB = 100,
  [switch]$SkipInstall,
  [switch]$SkipFirewall
)

$ErrorActionPreference = 'Stop'

function New-RandomPassword([int]$Length = 16) {
  $chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  $bytes = New-Object byte[] $Length
  [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
}

function Get-PrimaryLanIPv4 {
  $route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
    Where-Object { $_.InterfaceAlias -notmatch 'Mihomo|Clash|Meta|Tailscale|WireGuard|TAP|TUN|VMware|vEthernet|WSL|Loopback' } |
    Sort-Object RouteMetric |
    Select-Object -First 1
  if ($route) {
    $ip = Get-NetIPAddress -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
      Where-Object { $_.IPAddress -notlike '169.254.*' } |
      Select-Object -First 1
    if ($ip) { return $ip.IPAddress }
  }
  $fallback = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object {
      $_.IPAddress -match '^(192\.168\.|10\.|172\.(1[6-9]|2\d|3[0-1])\.)' -and
      $_.InterfaceAlias -notmatch 'VMware|vEthernet|WSL|Virtual'
    } | Select-Object -First 1
  if ($fallback) { return $fallback.IPAddress }
  return '<WINDOWS_LAN_IP>'
}

if ([string]::IsNullOrWhiteSpace($Password)) {
  $Password = New-RandomPassword -Length 16
}

$portNum = [int]$Port
$maxBytes = [uint64]$MaxFileMB * 1024 * 1024
$lanIP = Get-PrimaryLanIPv4

Write-Host "=== win-mac-lan-desk Windows Setup ===" -ForegroundColor Cyan
Write-Host "Detected LAN IP : $lanIP"
Write-Host "Computer Name   : $env:COMPUTERNAME"

# 1. Install Deskflow & SyncClipboard if missing
$deskflowExe = 'C:\Program Files\Deskflow\deskflow.exe'
$syncExeCandidates = @(
  "$env:LOCALAPPDATA\Programs\SyncClipboard\SyncClipboard.exe",
  "$env:LOCALAPPDATA\SyncClipboard\SyncClipboard.exe",
  'C:\Program Files\SyncClipboard\SyncClipboard.exe'
)
$syncExe = $syncExeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $SkipInstall) {
  if (-not (Test-Path $deskflowExe)) {
    Write-Host "[1/5] Downloading Deskflow from GitHub Releases..." -ForegroundColor Yellow
    $dfRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/deskflow/deskflow/releases/latest' -Headers @{ 'User-Agent' = 'PowerShell' } -TimeoutSec 20
    $dfPattern = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'win-arm64\.msi$' } else { 'win-x64\.msi$' }
    $dfAsset = $dfRel.assets | Where-Object { $_.name -match $dfPattern } | Select-Object -First 1
    if (-not $dfAsset) { throw "Could not find Deskflow MSI asset matching $dfPattern" }
    $dfPath = Join-Path $env:TEMP $dfAsset.name
    & curl.exe -sSL -o $dfPath $dfAsset.browser_download_url
    if ($LASTEXITCODE -ne 0) { throw "Deskflow download failed ($LASTEXITCODE)" }
    Write-Host "Installing $($dfAsset.name) (approve UAC if prompted)..."
    $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/i', "`"$dfPath`"", '/passive', '/norestart') -Wait -PassThru
    if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) { throw "Deskflow installer exited with $($p.ExitCode)" }
  } else {
    Write-Host "[1/5] Deskflow already installed." -ForegroundColor Green
  }

  if (-not $syncExe) {
    Write-Host "[2/5] Downloading SyncClipboard from GitHub Releases..." -ForegroundColor Yellow
    $scRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/Jeric-X/SyncClipboard/releases/latest' -Headers @{ 'User-Agent' = 'PowerShell' } -TimeoutSec 20
    $scPattern = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'win_arm64_installer\.exe$' } else { 'win_x64_installer\.exe$' }
    $scAsset = $scRel.assets | Where-Object { $_.name -match $scPattern } | Select-Object -First 1
    if (-not $scAsset) { throw "Could not find SyncClipboard installer matching $scPattern" }
    $scPath = Join-Path $env:TEMP $scAsset.name
    & curl.exe -sSL -o $scPath $scAsset.browser_download_url
    if ($LASTEXITCODE -ne 0) { throw "SyncClipboard download failed ($LASTEXITCODE)" }
    Write-Host "Installing $($scAsset.name)..."
    $p = Start-Process -FilePath $scPath -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/CURRENTUSER') -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "SyncClipboard installer exited with $($p.ExitCode)" }
    $syncExe = $syncExeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  } else {
    Write-Host "[2/5] SyncClipboard already installed." -ForegroundColor Green
  }
} else {
  Write-Host "[1-2/5] Skipped installation (-SkipInstall)." -ForegroundColor DarkGray
}

if (-not $syncExe) {
  throw "SyncClipboard.exe not found. Run without -SkipInstall or install SyncClipboard manually."
}

# 3. Write SyncClipboard.json (built-in server + local client + no proxy + no auto-update)
Write-Host "[3/5] Writing SyncClipboard configuration..." -ForegroundColor Yellow
Get-Process -Name 'SyncClipboard' -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 1

$scDir = "$env:APPDATA\SyncClipboard"
New-Item -ItemType Directory -Force -Path $scDir | Out-Null
$scJsonPath = Join-Path $scDir 'SyncClipboard.json'

$cfgObj = [ordered]@{
  ConfigVersion = 3
  ServerService = [ordered]@{
    SwitchOn = $true
    Port = $portNum
    UserName = $UserName
    Password = $Password
    EnableHttps = $false
    MaxHistoryCount = 500
    HistoryRetentionMinutes = 0
  }
  Account = [ordered]@{
    AccountId = '1'
    AccountType = 'SyncClipboard'
  }
  SavedAccounts = [ordered]@{
    SyncClipboard = [ordered]@{
      '1' = [ordered]@{
        RemoteURL = "http://127.0.0.1:$portNum/"
        UserName = $UserName
        Password = $Password
        DeletePreviousFilesOnPush = $true
        CustomName = 'Local-LAN-Server'
      }
    }
  }
  SyncService = [ordered]@{
    SyncSwitchOn = $true
    PullSwitchOn = $true
    PushSwitchOn = $true
    EnableUploadText = $true
    EnableUploadImage = $true
    EnableUploadSingleFile = $true
    EnableUploadMultiFile = $true
    NotifyOnDownloaded = $false
    NotifyFileSyncProgress = $true
    MaxFileByte = $maxBytes
    IntervalTime = 1
    RetryTimes = 3
    TimeOut = 100
  }
  Proxy = [ordered]@{
    Type = 'None'
    Address = ''
  }
  Program = [ordered]@{
    CheckUpdateOnStartUp = $false
    CheckUpdateForBeta = $false
    AutoDownloadUpdate = $false
    HideWindowOnStartup = $false
  }
}

[System.IO.File]::WriteAllText($scJsonPath, ($cfgObj | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))

# 4. Disable Deskflow clipboard sharing to avoid dual-clipboard conflict
Write-Host "[4/5] Disabling Deskflow clipboard sharing to prevent conflicts..." -ForegroundColor Yellow
$dfConf = "$env:APPDATA\Deskflow\Deskflow.conf"
if (Test-Path $dfConf) {
  $raw = Get-Content $dfConf -Raw -Encoding UTF8
  if ($raw -match 'enableClipboard=true') {
    $raw = $raw -replace 'enableClipboard=true', 'enableClipboard=false'
    [System.IO.File]::WriteAllText($dfConf, $raw, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  Updated $dfConf (enableClipboard=false)"
  }
}

$dfSrv = 'C:\ProgramData\Deskflow\deskflow-server.conf'
if (Test-Path $dfSrv) {
  try {
    $srvRaw = Get-Content $dfSrv -Raw -Encoding UTF8
    if ($srvRaw -notmatch 'clipboardSharing') {
      $srvRaw = $srvRaw -replace '(?m)^section:\s*options\s*$', "section: options`r`n`tclipboardSharing = false"
      [System.IO.File]::WriteAllText($dfSrv, $srvRaw, [System.Text.UTF8Encoding]::new($false))
      Write-Host "  Updated $dfSrv (clipboardSharing = false)"
    }
  } catch {
    Write-Host "  Note: Run as Administrator if $dfSrv needs clipboardSharing = false." -ForegroundColor DarkYellow
  }
}

# 5. Add LAN-only firewall rule for SyncClipboard port
if (-not $SkipFirewall) {
  Write-Host "[5/5] Adding LAN-only firewall rule for TCP $portNum (approve UAC if prompted)..." -ForegroundColor Yellow
  $fwScript = @"
Get-NetFirewallRule -DisplayName 'syncclipboard.exe' -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
Get-NetFirewallRule -DisplayName 'SyncClipboard LAN $portNum' -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
New-NetFirewallRule -DisplayName 'SyncClipboard LAN $portNum' -Direction Inbound -Action Allow -Protocol TCP -LocalPort $portNum -RemoteAddress LocalSubnet -Profile Any -Program '$syncExe' | Out-Null
Restart-Service -Name 'Deskflow' -Force -ErrorAction SilentlyContinue
"@
  $fwPath = Join-Path $env:TEMP 'win_mac_lan_desk_fw.ps1'
  [System.IO.File]::WriteAllText($fwPath, $fwScript, [System.Text.UTF8Encoding]::new($false))
  $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if ($isAdmin) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $fwPath
  } else {
    Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $fwPath) -Verb RunAs -Wait | Out-Null
  }
} else {
  Write-Host "[5/5] Skipped firewall configuration (-SkipFirewall)." -ForegroundColor DarkGray
}

# Launch SyncClipboard detached via explorer.exe so it persists after shell exits
explorer.exe $syncExe
Start-Sleep -Seconds 4

Write-Host ""
Write-Host "=== DONE! Run this on your Mac ===" -ForegroundColor Green
Write-Host "./scripts/setup-macos.sh --server-ip $lanIP --port $portNum --user $UserName --password $Password"
Write-Host ""
Write-Host "Security Reminder:" -ForegroundColor DarkYellow
Write-Host "  - Keep this password private (do not commit SyncClipboard.json)."
Write-Host "  - Deskflow clipboard is disabled; click Reload in Deskflow GUI after Mac connects."
