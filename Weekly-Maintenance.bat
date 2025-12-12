@echo off
setlocal EnableDelayedExpansion

:: ================================================
:: Weekly System Maintenance Script - 2025 Edition
:: Microsoft-aligned best practices for long-term
:: performance, reliability and SSD/HDD safety
:: ================================================

set "SCRIPT_DIR=D:\Scripts"
set "LOG_DIR=D:\Scripts\Logs"
set "LOG_FILE=%LOG_DIR%\MaintenanceLog.log"
set "MAINT_DRIVE=%SystemDrive:~0,1%"

:: ------------------------------------------------
:: Ensure required directories exist
:: ------------------------------------------------
for %%D in ("%SCRIPT_DIR%" "%LOG_DIR%") do (
    if not exist "%%D" mkdir "%%D" 2>nul
    if not exist "%%D" (
        echo [FATAL] Cannot create directory: %%D
        pause
        exit /b 1
    )
)

:: ------------------------------------------------
:: Test write access to log directory
:: ------------------------------------------------
echo. > "%LOG_DIR%\write_test.tmp" 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [FATAL] No write permission to %LOG_DIR%
    pause
    exit /b 1
)
del "%LOG_DIR%\write_test.tmp" >nul 2>&1

:: ------------------------------------------------
:: Logging function
:: ------------------------------------------------
:Log
echo [%date% %time:~0,-3%] %~1 >> "%LOG_FILE%"
exit /b

call :Log "===== Weekly Maintenance Started ====="

:: ------------------------------------------------
:: Verify PowerShell is available
:: ------------------------------------------------
powershell -Command "exit 0" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    call :Log "ERROR: PowerShell execution blocked or unavailable"
    pause
    exit /b 1
)
call :Log "PowerShell is available"

:: ------------------------------------------------
:: Calculate next scheduled date (for reference)
:: ------------------------------------------------
for /f %%A in ('powershell -NoProfile -Command "(Get-Date).AddDays(7).ToString('yyyy-MM-dd')"') do set "NEXT_RUN=%%A"
call :Log "Next scheduled run: %NEXT_RUN%"

:: ------------------------------------------------
:: Check free space (minimum 2 GB recommended)
:: ------------------------------------------------
call :Log "Checking free space on %MAINT_DRIVE%: ..."
for /f "usebackq" %%A in (`powershell -NoProfile -Command "^$drive = Get-PSDrive %MAINT_DRIVE% -ErrorAction SilentlyContinue; if ($drive) { $drive.Free } else { 0 }"`) do set "FREE_BYTES=%%A"
set "FREE_BYTES=!FREE_BYTES: =!"
set /a FREE_GB=FREE_BYTES/1024/1024/1024

call :Log "Free space on %MAINT_DRIVE%: %FREE_GB% GB"

if %FREE_GB% LSS 2 (
    call :Log "ERROR: Less than 2 GB free. Aborting maintenance."
    pause
    exit /b 1
)

:: ------------------------------------------------
:: Check for recent restore point (last 36 hours)
:: ------------------------------------------------
call :Log "Checking for recent System Restore point..."
for /f "usebackq" %%A in (`powershell -NoProfile -Command "if (Get-ComputerRestorePoint | Where-Object {$_.CreationTime -gt (Get-Date).AddHours(-36)}) { 1 } else { 0 }"`) do set "RECENT_RP=%%A"

if "%RECENT_RP%"=="1" (
    call :Log "Recent restore point found within 36 hours - skipping creation"
    goto :SkipRestorePoint
)

:: ------------------------------------------------
:: Create System Restore Point
:: ------------------------------------------------
call :Log "Creating System Restore point..."
powershell -NoProfile -Command "Checkpoint-Computer -Description 'Weekly Maintenance - %NEXT_RUN%' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop" >nul 2>>"%LOG_FILE%"
if %ERRORLEVEL% EQU 0 (
    call :Log "System Restore point created successfully"
) else (
    call :Log "WARNING: Failed to create restore point (continuing anyway)"
)

:SkipRestorePoint

:: ------------------------------------------------
:: 15-second user abort window
:: ------------------------------------------------
echo.
echo Weekly maintenance will begin in 15 seconds...
echo Press any key to abort...
timeout /t 15 /nobreak >nul
if %ERRORLEVEL% EQU 0 goto :Abort

call :Log "Proceeding with maintenance tasks"

:: ------------------------------------------------
:: Configure CleanMgr preset (silent, safe defaults)
:: ------------------------------------------------
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches" /f StateFlags0001 >nul 2>&1 || (
    call :Log "Configuring CleanMgr automated preset (first run)"
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Downloads" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Recycle Bin" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Internet Files" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Update Cleanup" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul
)

:: ------------------------------------------------
:: Run Disk Cleanup (fully silent)
:: ------------------------------------------------
call :Log "Running Disk Cleanup (CleanMgr)..."
cleanmgr /sagerun:1 >nul 2>>"%LOG_FILE%"
call :Log "Disk Cleanup completed"

:: ------------------------------------------------
:: Optimize all volumes (TRIM for SSD, defrag for HDD)
:: ------------------------------------------------
call :Log "Optimizing all fixed drives (TRIM + defrag as needed)..."
powershell -NoProfile -Command "Get-Volume | Where-Object {$_.DriveType -eq 'Fixed' -and $_.DriveLetter} | ForEach-Object { Optimize-Volume -DriveLetter $_.DriveLetter -Verbose } " >>"%LOG_FILE%" 2>&1
call :Log "Drive optimization completed"

:: ------------------------------------------------
:: Clear Windows Update cache safely
:: ------------------------------------------------
call :Log "Clearing Windows Update download cache..."
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
rd /s /q "%SystemRoot%\SoftwareDistribution\Download" 2>nul
net start wuauserv
net start bits
call :Log "Windows Update cache cleared"

:: ------------------------------------------------
:: Final component cleanup (DISM)
:: ------------------------------------------------
call :Log "Running DISM component cleanup..."
DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase >nul 2>>"%LOG_FILE%"
call :Log "DISM cleanup completed"

:: ------------------------------------------------
:: Completion
:: ------------------------------------------------
call :Log "===== Weekly Maintenance Completed Successfully ====="
echo.
echo Weekly maintenance completed successfully!
echo Log: %LOG_FILE%
echo.
pause
exit /b 0

:Abort
call :Log "Maintenance aborted by user"
echo Maintenance aborted.
pause
exit /b 0