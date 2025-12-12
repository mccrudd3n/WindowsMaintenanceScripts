@echo off
:: Daily silent cleanup – safe to run every day
powershell -NoProfile -Command ^
  "Remove-Item -Path \"$env:TEMP\*\" -Recurse -Force -ErrorAction SilentlyContinue; ^
   Remove-Item -Path \"$env:LOCALAPPDATA\Temp\*\" -Recurse -Force -ErrorAction SilentlyContinue; ^
   Remove-Item -Path \"$env:LOCALAPPDATA\Microsoft\Windows\INetCache\*\" -Recurse -Force -ErrorAction SilentlyContinue; ^
   Get-ChildItem \"$env:USERPROFILE\Downloads\*\" -Include *.tmp,*.temp -Recurse | Remove-Item -Force -ErrorAction SilentlyContinue; ^
   Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
:: Storage Sense one-liner (Win10 1809+ / Win11)
powershell -NoProfile -Command "Start-MpScan -ScanType QuickScan" 2>nul
exit /b