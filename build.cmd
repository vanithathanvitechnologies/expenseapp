@echo off
setlocal
echo ========================================================
echo   Thanvibiz Employee Tracker - Build Script
echo ========================================================
echo.
echo Choose build target:
echo   [1] Android Release APK (Recommended for phone testing)
echo   [2] Android App Bundle (.aab for Play Store)
echo   [3] Android Split APKs (Smaller file size)
echo   [4] Windows Desktop App (.exe)
echo   [5] Web App
echo   [6] Exit
echo.

set /p choice="Enter choice [1-6]: "

if "%choice%"=="1" goto build_apk
if "%choice%"=="2" goto build_aab
if "%choice%"=="3" goto build_split_apk
if "%choice%"=="4" goto build_windows
if "%choice%"=="5" goto build_web
if "%choice%"=="6" goto end
goto invalid_choice

:build_apk
echo.
echo Cleaning and getting packages...
call flutter pub get
echo.
echo Building Android Release APK...
call flutter build apk --release
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo SUCCESS! APK location:
    echo build\app\outputs\flutter-apk\app-release.apk
    echo ========================================================
    explorer /select,"%~dp0build\app\outputs\flutter-apk\app-release.apk"
) else (
    echo.
    echo Build failed! Please check error messages above.
)
goto end

:build_aab
echo.
echo Cleaning and getting packages...
call flutter pub get
echo.
echo Building Android App Bundle (AAB)...
call flutter build appbundle --release
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo SUCCESS! AAB location:
    echo build\app\outputs\bundle\release\app-release.aab
    echo ========================================================
    explorer /select,"%~dp0build\app\outputs\bundle\release\app-release.aab"
) else (
    echo.
    echo Build failed! Please check error messages above.
)
goto end

:build_split_apk
echo.
echo Cleaning and getting packages...
call flutter pub get
echo.
echo Building Android Split APKs...
call flutter build apk --split-per-abi
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo SUCCESS! Split APKs location:
    echo build\app\outputs\flutter-apk\
    echo ========================================================
    explorer "%~dp0build\app\outputs\flutter-apk\"
) else (
    echo.
    echo Build failed! Please check error messages above.
)
goto end

:build_windows
echo.
echo Cleaning and getting packages...
call flutter pub get
echo.
echo Building Windows Desktop Application...
call flutter build windows --release
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo SUCCESS! Windows build location:
    echo build\windows\x64\runner\Release\
    echo ========================================================
    explorer "%~dp0build\windows\x64\runner\Release\"
) else (
    echo.
    echo Build failed! Please check error messages above.
)
goto end

:build_web
echo.
echo Cleaning and getting packages...
call flutter pub get
echo.
echo Building Web App...
call flutter build web --release
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo SUCCESS! Web build location:
    echo build\web\
    echo ========================================================
    explorer "%~dp0build\web\"
) else (
    echo.
    echo Build failed! Please check error messages above.
)
goto end

:invalid_choice
echo Invalid choice. Exiting.
goto end

:end
echo.
pause
