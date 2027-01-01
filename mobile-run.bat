@echo off
cd /d "%~dp0mobile"
echo.
echo  [1] Web (Edge)
echo  [2] Emulator Android
echo  [3] HP lewat kabel
echo.
set /p pilih="Pilih [1/2/3]: "

if "%pilih%"=="1" goto web
if "%pilih%"=="2" goto emu
if "%pilih%"=="3" goto kabel
echo Pilihan tidak valid.
pause
exit /b

:web
flutter run -d edge
goto selesai

:emu
flutter run
goto selesai

:kabel
set "ADB=adb"
where adb >nul 2>nul
if errorlevel 1 (
  if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
    set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
  ) else (
    echo [ERROR] adb tidak ditemukan di PATH maupun Android SDK platform-tools.
    pause
    exit /b 1
  )
)
"%ADB%" devices
set /p devid="Device id (lihat daftar di atas): "
"%ADB%" -s "%devid%" reverse tcp:8000 tcp:8000
if errorlevel 1 (
  echo [ERROR] Gagal mengaktifkan adb reverse tcp:8000. Pastikan USB debugging aktif.
  pause
  exit /b 1
)
flutter run -d "%devid%" --dart-define=API_BASE_URL=http://localhost:8000
goto selesai

:selesai
pause
