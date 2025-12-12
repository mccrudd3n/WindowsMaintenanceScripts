# Windows Maintenance Scripts

Utilities for keeping a Windows 10/11 PC tidy and healthy. The scripts are intended for personal/workstation use (not servers) and assume you run them from an elevated command prompt.

## What’s here
- `Daily-QuickClean.bat` — silent daily cleanup of temp/cache folders and a quick Microsoft Defender scan.
- `Weekly-Maintenance.bat` — logged, safer full pass: restore point creation, Disk Cleanup preset, drive optimization (TRIM/defrag), Windows Update cache clear, and DISM component cleanup.
- `Monthly-WinSxS-Repair.bat` — deep WinSxS servicing: component cleanup/reset, analysis, `sfc /scannow`, and `DISM /RestoreHealth`.
- `Quarterly-HealthReport.bat` — generates `C:\HealthReports\YYYY-MM-DD_HealthReport.txt` with system info, disk health, and SFC/DISM results.
- `quick-fix.bat` — emergency speed-up bundle that chains the daily clean, runs CleanMgr preset `1`, kills heavy processes (>500 MB), flushes DNS, resets Winsock/IP, and restarts Explorer. A reboot is recommended afterward.

## Requirements and safety
- Run from an elevated Command Prompt/PowerShell. Most steps (DISM, CleanMgr preset writes, Winsock reset) require admin rights.
- PowerShell must be available (checked in the weekly script).
- The weekly script defaults to `D:\Scripts` and `D:\Scripts\Logs`; adjust those paths if `D:` is absent or read-only.
- Network resets (`netsh winsock reset` / `netsh int ip reset`) will briefly disrupt connectivity until reboot.
- `DISM /ResetBase` in the weekly/monthly scripts removes superseded component backups (reduces size but makes uninstalling some updates impossible).

## Usage
1) Open Command Prompt or PowerShell **as Administrator**.  
2) Run the script you need by name from this folder, e.g.:
```
cd <path-to>\WindowsMaintenanceScripts
Weekly-Maintenance.bat
```
3) For recurring runs, schedule tasks:
   - Daily: `Daily-QuickClean.bat`
   - Weekly: `Weekly-Maintenance.bat`
   - Monthly: `Monthly-WinSxS-Repair.bat`
   - Quarterly: `Quarterly-HealthReport.bat`

## Output and logs
- Weekly log: `D:\Scripts\Logs\MaintenanceLog.log` (created automatically).
- Quarterly report: `C:\HealthReports\YYYY-MM-DD_HealthReport.txt` opens after completion.
- Other scripts are mostly silent; `quick-fix.bat` pauses at the end with status.

## Customization tips
- Update `SCRIPT_DIR`/`LOG_DIR` in `Weekly-Maintenance.bat` to a valid drive/folder.
- If you prefer not to reset network stacks, remove the `netsh` lines in `quick-fix.bat`.
- To tweak CleanMgr contents, edit the `StateFlags0001` registry entries set in the weekly script, then re-run CleanMgr once manually to verify selections.
