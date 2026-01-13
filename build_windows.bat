@echo off
chcp 65001 >nul
echo ========================================
echo WooCommerce Manager - Windows Build Script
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
echo [2/4] Checking Windows desktop support...
flutter doctor -v | findstr "Visual Studio"
if errorlevel 1 (
    echo Error: Visual Studio not found or Windows desktop not enabled
    echo Please install Visual Studio with "Desktop development with C++" workload
    echo Or run: flutter config --enable-windows-desktop
    pause
    exit /b 1
)

echo.
echo [3/4] Getting dependencies...
flutter pub get
if errorlevel 1 (
    echo Error: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo [4/4] Generating Hive adapters...
flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo ========================================
echo Build options:
echo ========================================
echo 1. Run on Windows (Debug)
echo 2. Run on Windows (Release)
echo 3. Build Windows executable (Release)
echo.
set /p choice="Enter option (1/2/3): "

if "%choice%"=="1" (
    echo.
    echo Running on Windows (Debug mode)...
    flutter run -d windows
) else if "%choice%"=="2" (
    echo.
    echo Running on Windows (Release mode)...
    flutter run -d windows --release
) else if "%choice%"=="3" (
    echo.
    echo Building Windows executable (Release)...
    flutter build windows --release
    if not errorlevel 1 (
        echo.
        echo Build successful!
        echo Executable location: build\windows\x64\runner\Release\woo_manager_app.exe
        echo.
        echo You can also find the installer at: build\windows\x64\runner\Release\
    )
) else (
    echo Invalid option
)

echo.
pause
