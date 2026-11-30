<#
rea-kit: make this Windows PC a worker that a coordinator (another computer or a VPS) can drive over SSH.
Run it yourself, in PowerShell "Run as administrator". It asks before every change.

  powershell -ExecutionPolicy Bypass -File bootstrap-windows.ps1 -CoordinatorKey "ssh-ed25519 AAAA... coordinator"
      [-Mode Tailscale|Tunnel|Lan] [-VpsHost vps.example.com] [-VpsUser rea] [-TunnelPort 22022] [-AtSignIn]

Tailscale: (default) both machines join your Tailscale network; works on any network, behind home routers.
Lan:       the coordinator is on the same network (quick tests).
Tunnel:    this PC keeps an outgoing SSH tunnel to the VPS; the VPS reaches this PC on 127.0.0.1:<TunnelPort>.
Both Tailscale and Tunnel can be set up; run the script twice with each mode.
Undo everything with release-windows.ps1.
#>
param(
  [Parameter(Mandatory = $true)][string]$CoordinatorKey,
  [ValidateSet("Lan", "Tailscale", "Tunnel")][string]$Mode = "Tailscale",
  [string]$VpsHost = "",
  [string]$VpsUser = "rea",
  [int]$TunnelPort = 22022,
  [switch]$AtSignIn
)
$ErrorActionPreference = "Stop"
$Bridge = "C:\rea-bridge"

function Ask([string]$q) { (Read-Host "$q [y/N]") -match '^(y|yes)$' }
function Step([string]$t) { Write-Host "`n== $t" -ForegroundColor Cyan }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
         ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { throw "Run this in PowerShell as administrator (right-click > Run as administrator)." }
if ($CoordinatorKey -notmatch '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-\S+) [A-Za-z0-9+/=]+') { throw "CoordinatorKey must be one public key line." }
if ($Mode -eq "Tunnel" -and -not $VpsHost) { throw "Tunnel mode needs -VpsHost." }

Step "1. OpenSSH server"
$cap = Get-WindowsCapability -Online -Name "OpenSSH.Server*" | Select-Object -First 1
if ($cap.State -ne "Installed") {
  if (Ask "Install the Windows OpenSSH server (a Windows optional feature)?") { Add-WindowsCapability -Online -Name $cap.Name | Out-Null }
  else { throw "The worker needs the OpenSSH server." }
}
Set-Service sshd -StartupType Automatic
Start-Service sshd
Write-Host "sshd: $((Get-Service sshd).Status), starts automatically"

Step "2. Firewall"
if ($Mode -eq "Tailscale") {
  $rule = Get-NetFirewallRule -Name "rea-ssh-ts" -ErrorAction SilentlyContinue
  if (-not $rule -and (Ask "Allow SSH (port 22) in from Tailscale addresses (100.64.0.0/10) only?")) {
    New-NetFirewallRule -Name "rea-ssh-ts" -DisplayName "rea-kit SSH (Tailscale)" -Direction Inbound -Protocol TCP `
      -LocalPort 22 -RemoteAddress 100.64.0.0/10 -Action Allow -Profile Any | Out-Null
  }
} elseif ($Mode -eq "Lan") {
  $rule = Get-NetFirewallRule -Name "rea-ssh-in" -ErrorAction SilentlyContinue
  if (-not $rule -and (Ask "Allow SSH (port 22) in, on Private networks only?")) {
    New-NetFirewallRule -Name "rea-ssh-in" -DisplayName "rea-kit SSH (Private)" -Direction Inbound -Protocol TCP `
      -LocalPort 22 -Action Allow -Profile Private | Out-Null
  }
  $prof = (Get-NetConnectionProfile | Select-Object -First 1).NetworkCategory
  if ($prof -ne "Private" -and $Mode -eq "Lan") { Write-Warning "This network is '$prof'. Set it to Private in Settings > Network if the coordinator is on it." }
} else { Write-Host "Tunnel mode: no inbound port is opened." }

Step "3. The coordinator's key"
# sshd reads administrators' keys from ProgramData only while sshd_config has "Match Group administrators" active.
$adminKeys = "C:\ProgramData\ssh\administrators_authorized_keys"
$userKeys = "$env:USERPROFILE\.ssh\authorized_keys"
$cfg = "C:\ProgramData\ssh\sshd_config"
$useAdminFile = $admin -and (Test-Path $cfg) -and (Select-String -Path $cfg -Pattern '^\s*Match Group administrators' -Quiet)
if ($useAdminFile) { $keys = $adminKeys } else { $keys = $userKeys }
$keyBody = ($CoordinatorKey -split '\s+')[1]                    # compare the key itself, not its comment
$present = (Test-Path $keys) -and (Select-String -Path $keys -SimpleMatch $keyBody -Quiet)
if ($present) {
  Write-Host "The coordinator's key is already allowed."
} elseif (Ask "Allow the coordinator's key to sign in to this PC as $env:USERNAME?") {
  $dir = Split-Path $keys
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  if (Test-Path $keys) { Copy-Item -Path $keys -Destination "$keys.rea-backup" -Force }   # never truncate: append only
  Add-Content -Path $keys -Value $CoordinatorKey
  if ($keys -eq $adminKeys) { icacls $keys /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F" | Out-Null }
} else { throw "Without the key the coordinator cannot connect." }
Write-Host "key file sshd uses for $($env:USERNAME): $keys"

Step "4. Python"
function Find-Python { $c = Get-Command py -ErrorAction SilentlyContinue; if (-not $c) { $c = Get-Command python -ErrorAction SilentlyContinue }; $c }
$py = Find-Python
if (-not $py) {
  if (Ask "Python 3 is missing. Install it with winget (Python.Python.3.12)?") {
    winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "User") + ";" + [Environment]::GetEnvironmentVariable("Path", "Machine")
    $py = Find-Python
  }
  if (-not $py) { throw "Install Python 3 (python.org) and run this script again." }
}
$pyexe = (& $py.Source -c "import sys;print(sys.executable)").Trim()
$pyw = Join-Path (Split-Path $pyexe) "pythonw.exe"
Write-Host "python: $pyexe"
& $pyexe -c "import PIL" 2>$null
if ($LASTEXITCODE -ne 0) {
  if (Ask "Install Pillow (used only for screenshots) with pip for this user?") { & $pyexe -m pip install --user --quiet pillow }
}

Step "5. Worker folder and task"
foreach ($d in "in", "out", "actions", "files", "logs") { New-Item -ItemType Directory -Force -Path "$Bridge\$d" | Out-Null }
$action = New-ScheduledTaskAction -Execute $pyw -Argument "$Bridge\worker.py"
$triggers = @(New-ScheduledTaskTrigger -Once -At (Get-Date "2099-01-01"))       # on demand: never fires by itself
if ($AtSignIn) { $triggers += New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME }
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive
Register-ScheduledTask -TaskName "REA worker" -Action $action -Trigger $triggers -Principal $principal -Force | Out-Null
Write-Host "task 'REA worker' registered (on demand$(if ($AtSignIn) {', and at sign-in'})). The coordinator installs worker.py and starts it."

if ($Mode -eq "Tailscale") {
  Step "6. Tailscale"
  $ts = Get-Command tailscale -ErrorAction SilentlyContinue
  if (-not $ts -and (Ask "Install Tailscale with winget (Tailscale.Tailscale)?")) {
    winget install -e --id Tailscale.Tailscale --accept-package-agreements --accept-source-agreements
  }
  $tsx = "C:\Program Files\Tailscale\tailscale.exe"
  if (Test-Path $tsx) { Write-Host "This PC on Tailscale: $(& $tsx ip -4 2>$null)  (name: $env:COMPUTERNAME, lower-case in tailscale status)" }
  Write-Host "If not signed in yet: sign in from the Tailscale tray icon with the same account as the coordinator."
}

if ($Mode -eq "Tunnel") {
  Step "6. Reverse SSH tunnel to $VpsHost"
  $tkey = "$Bridge\tunnel_key"
  if (-not (Test-Path $tkey)) { cmd /c "ssh-keygen -t ed25519 -N `"`" -C rea-tunnel-$env:COMPUTERNAME -f `"$tkey`"" | Out-Null }
  icacls $tkey /inheritance:r /grant "$($env:USERNAME):F" | Out-Null
  $loop = @"
@echo off
:loop
ssh -N -i "$tkey" -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes -o StrictHostKeyChecking=accept-new -R 127.0.0.1:$($TunnelPort):localhost:22 $VpsUser@$VpsHost
timeout /t 15 /nobreak >nul
goto loop
"@
  Set-Content -Path "$Bridge\tunnel.cmd" -Value $loop -Encoding ascii
  $ta = New-ScheduledTaskAction -Execute "conhost.exe" -Argument "--headless cmd /c `"$Bridge\tunnel.cmd`""
  $tt = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
  Register-ScheduledTask -TaskName "REA tunnel" -Action $ta -Trigger $tt -Principal $principal -Force | Out-Null
  Write-Host "Add this line to ~$VpsUser/.ssh/authorized_keys on the VPS (it may only open the tunnel):"
  Write-Host ("restrict,port-forwarding,permitlisten=`"127.0.0.1:$TunnelPort`",command=`"/bin/false`" " + (Get-Content "$tkey.pub")) -ForegroundColor Yellow
  Write-Host "Then start the tunnel: schtasks /run /tn `"REA tunnel`""
}

Step "Done"
$ips = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254*" }).IPAddress -join ", "
Write-Host "user: $env:USERNAME   computer: $env:COMPUTERNAME   addresses: $ips"
Write-Host "Keep Windows signed in while the coordinator works (the worker needs the desktop)."
Write-Host "On the coordinator: put HOST/OS/PORT in .rea/machines/<name>.env, then: rea-remote.sh <name> ping"
