@echo off
echo Running deep component store cleanup and repair...
Dism /Online /Cleanup-Image /StartComponentCleanup /ResetBase
Dism /Online /Cleanup-Image /AnalyzeComponentStore
sfc /scannow
Dism /Online /Cleanup-Image /RestoreHealth
echo Monthly deep repair completed.
pause