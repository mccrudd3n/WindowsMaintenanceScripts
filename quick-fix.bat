@echo off
echo Running emergency speed-up...
:: All the quick wins in one click
call Daily-QuickClean.bat
cleanmgr /sagerun:1
powershell -Command "Get-Process | Where-Object {$_.WorkingSet64 -gt 500MB} | Stop-Process -Force -ErrorAction SilentlyContinue"
ipconfig /flushdns
netsh winsock reset catalog
netsh int ip reset
echo Restarting Explorer...
taskkill /f /im explorer.exe & start explorer.exe
echo Done! Reboot recommended for full effect.
pause