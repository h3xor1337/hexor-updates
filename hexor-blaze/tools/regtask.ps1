# regtask.ps1 — register/repair the HexorBlazeGuardian scheduled task.
# Triggers: at logon + every 30 minutes. Hidden, no stacking, 10-min cap.
# Run:  powershell -ExecutionPolicy Bypass -File regtask.ps1
# Optional target:  -Install 'D:\SomeOther\HEXOR-BLAZE'

param(
  [string]$Install = 'C:\Users\Administrator\Desktop\HEXOR-BLAZE'
)

$ErrorActionPreference = 'Stop'
$script = Join-Path $Install 'branding\guardian.ps1'
$wd = Join-Path $Install 'branding'
if (-not (Test-Path $script)) { throw "guardian.ps1 not found at $script - pass the right install dir with -Install" }

$argLine = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $script + '"'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $argLine -WorkingDirectory $wd
$logon = New-ScheduledTaskTrigger -AtLogOn
$periodic = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 30) -RepetitionDuration (New-TimeSpan -Hours 1)
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 10)

Register-ScheduledTask -TaskName 'HexorBlazeGuardian' -Action $action -Trigger @($logon, $periodic) -Principal $principal -Settings $settings -Description 'HEXOR BLAZE guardian: fingerprint vendor build, auto-adopt adapter pack from channel, rebrand + overlay, verify state.' -Force | Out-Null

$t = Get-ScheduledTask -TaskName 'HexorBlazeGuardian'
Write-Host ('registered: ' + $t.TaskName + '  state=' + $t.State)

# fire one run now to confirm end-to-end
Start-ScheduledTask -TaskName 'HexorBlazeGuardian'
Start-Sleep -Seconds 6
$info = Get-ScheduledTaskInfo -TaskName 'HexorBlazeGuardian'
Write-Host ('last run: ' + $info.LastRunTime + '  result: ' + $info.LastTaskResult + ' (0 = ok)')
