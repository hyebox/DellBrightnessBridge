@echo off
setlocal EnableExtensions

net session >nul 2>&1
if not "%errorlevel%"=="0" (
  echo Please right-click Install.cmd and choose Run as administrator.
  pause
  exit /b 1
)

set "EXE=%~dp0DellBrightnessBridge.exe"
if not exist "%EXE%" (
  echo DellBrightnessBridge.exe was not found beside this installer.
  echo Please extract the complete build ZIP first.
  pause
  exit /b 1
)

rem Remove an older service entry if one exists.
sc.exe stop DellBrightnessBridge >nul 2>&1
sc.exe delete DellBrightnessBridge >nul 2>&1
timeout /t 2 /nobreak >nul

rem Keep the executable path quoted for folders containing spaces.
sc.exe create DellBrightnessBridge binPath= "%EXE%" start= auto DisplayName= "Dell Brightness Bridge"
if errorlevel 1 (
  echo.
  echo Service creation failed. Windows error code: %errorlevel%
  echo If Windows says the service is marked for deletion, restart Windows and run Install.cmd again.
  pause
  exit /b 1
)

sc.exe description DellBrightnessBridge "Bridges Windows monitor brightness changes to the Dell AIO UART backlight controller."
sc.exe failure DellBrightnessBridge reset= 86400 actions= restart/5000/restart/15000/restart/60000
sc.exe start DellBrightnessBridge

echo.
echo Dell Brightness Bridge installation command completed.
echo Check Event Viewer - Windows Logs - Application for service messages.
pause
