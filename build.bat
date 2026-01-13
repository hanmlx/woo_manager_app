@echo off
chcp 65001 >nul
echo ========================================
echo WooCommerce Manager - APK Build Script
echo ========================================
echo.

cd /d "%~dp0"

echo [1/4] Checking Flutter environment...
flutter --version
if errorlevel 1 (
    echo Error: Flutter not found
    pause
    exit /b 1
)

echo.
echo [2/4] Getting dependencies...
flutter pub get
if errorlevel 1 (
    echo Error: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo [3/4] Generating Hive adapters...
flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo [4/4] Building APK...
echo.
echo Choose build type:
echo 1. Debug version (for testing)
echo 2. Release version (for distribution)
echo.
set /p choice="Enter option (1/2): "

if "%choice%"=="1" (
    echo.
    echo Building Debug APK...
    flutter build apk --debug
    if not errorlevel 1 (
        echo.
        echo Build successful!
        echo APK location: build\app\outputs\flutter-apk\app-debug.apk
    )
) else if "%choice%"=="2" (
    echo.
    echo Building Release APK...
    echo Note: For signing, configure key.properties first
    flutter build apk --release
    if not errorlevel 1 (
        echo.
        echo Build successful!
        echo APK location: build\app\outputs\flutter-apk\app-release.apk
    )
) else (
    echo Invalid option
)

echo.
pause
