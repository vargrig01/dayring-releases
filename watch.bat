@echo off
setlocal
title Install Marzank on your watch
set "DIR=%LOCALAPPDATA%\MarzankWatchSetup"
if not exist "%DIR%" mkdir "%DIR%"
cd /d "%DIR%" || goto fail
echo.
echo  This puts Marzank on your Galaxy Watch. Your PC and watch must be on the same Wi-Fi.
echo.
if not exist "platform-tools\adb.exe" (
  echo  Getting Google's Android tools...
  curl.exe -fL --retry 6 --retry-delay 5 -o tools.zip https://dl.google.com/android/repository/platform-tools-latest-windows.zip || goto fail
  tar.exe -xf tools.zip || goto fail
)
echo  Getting Marzank for the watch...
curl.exe -fL --retry 6 --retry-delay 5 -o marzank-watch.apk https://raw.githubusercontent.com/vargrig01/dayring-releases/main/marzank-watch-0.9.0.apk || goto fail
certutil -hashfile marzank-watch.apk SHA256 | findstr /i "9476651988e29766be43dd811fd3d0a254681447ef9e122ff8fd38140d71bff9" >nul || (echo  The download does not match. Stopping. & goto fail)
set "ADB=%DIR%\platform-tools\adb.exe"
echo.
echo  On the watch: Settings, Developer options, Wireless debugging, Pair new device.
echo  Keep that screen open. It shows an address like 192.168.1.20:37123 and a 6-digit code.
echo.
set /p "PAIR=  Type the address with its port: "
set /p "CODE=  Type the 6-digit code: "
"%ADB%" pair %PAIR% %CODE% || goto fail
echo.
echo  Now go back one screen on the watch. The port shown there is different.
echo.
set /p "CONN=  Type that address with its port: "
"%ADB%" connect %CONN%
"%ADB%" -s %CONN% install -r marzank-watch.apk || goto fail
rem Lets Marzank install its own updates on the watch, still only ones signed with the same key.
"%ADB%" -s %CONN% shell appops set app.dayring REQUEST_INSTALL_PACKAGES allow
"%ADB%" disconnect >nul
"%ADB%" kill-server >nul 2>&1
echo.
echo  Done. Open Marzank on your watch. You can turn Wireless debugging off again.
echo.
pause
exit /b 0
:fail
echo.
echo  That did not work. Take a picture of this window and send it to Claude.
echo.
pause
exit /b 1
