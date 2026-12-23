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
set /p devid="Device id (cek: flutter devices): "
adb reverse tcp:8000 tcp:8000
flutter run -d "%devid%" --dart-define=API_BASE_URL=http://localhost:8000
goto selesai

:selesai
pause
