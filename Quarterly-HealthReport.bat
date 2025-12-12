@echo off
mkdir C:\HealthReports 2>nul
set "R=C:\HealthReports\%date:~-4%-%date:~4,2%-%date:~7,2%_HealthReport.txt"

echo === Windows Health Report %date% %time% === > "%R%"
systeminfo >> "%R%" 2>nul
echo. >> "%R%"
echo --- Disk Health --- >> "%R%"
wmic diskdrive get status,model >> "%R%"
echo. >> "%R%"
echo --- SFC / DISM --- >> "%R%"
Dism /Online /Cleanup-Image /ScanHealth >> "%R%" 2>&1
sfc /scannow >> "%R%" 2>&1
echo Report saved to %R%
start "" "%R%"