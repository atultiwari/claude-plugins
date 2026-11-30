<#
rea-kit: release this Windows PC after a study. Run it yourself in PowerShell "Run as administrator".
It stops the worker and the tunnel and removes their tasks. It asks before removing the SSH key, the worker
folder or the OpenSSH server, so you can keep the connection for later studies.
#>
$ErrorActionPreference = "Continue"
$Bridge = "C:\rea-bridge"
function Ask([string]$q) { (Read-Host "$q [y/N]") -match '^(y|yes)$' }

Get-CimInstance Win32_Process -Filter "Name like 'python%'" | Where-Object { $_.CommandLine -match 'rea-bridge\\worker.py' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host "stopped worker pid $($_.ProcessId)" }
Get-CimInstance Win32_Process -Filter "Name='ssh.exe'" | Where-Object { $_.CommandLine -match 'rea-bridge\\tunnel_key' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host "stopped tunnel pid $($_.ProcessId)" }
foreach ($t in "REA worker", "REA tunnel") {
  if (Get-ScheduledTask -TaskName $t -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName $t -Confirm:$false; Write-Host "removed task '$t'" }
}
Remove-Item "$Bridge\worker.lock" -ErrorAction SilentlyContinue

if (Ask "Remove the coordinator's key, so it can no longer sign in?") {
  foreach ($k in "C:\ProgramData\ssh\administrators_authorized_keys", "$env:USERPROFILE\.ssh\authorized_keys") {
    if (Test-Path $k) { Write-Host "Edit $k and delete the coordinator's line (opening it in Notepad)."; notepad $k }
  }
}
if (Ask "Delete the worker folder $Bridge (captures already copied to the coordinator)?") { Remove-Item -Recurse -Force $Bridge }
foreach ($r in "rea-ssh-in", "rea-ssh-ts") {
  if (Get-NetFirewallRule -Name $r -ErrorAction SilentlyContinue) {
    if (Ask "Remove the firewall rule '$r'?") { Remove-NetFirewallRule -Name $r }
  }
}
if (Ask "Stop and remove the OpenSSH server too (only if nothing else uses it)?") {
  Stop-Service sshd; Set-Service sshd -StartupType Disabled
  Get-WindowsCapability -Online -Name "OpenSSH.Server*" | Remove-WindowsCapability -Online | Out-Null
}
Write-Host "Released."
