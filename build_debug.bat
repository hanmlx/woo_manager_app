@echo off
chcp 65001 >nul
echo Building Debug APK...
cd /d "%~dp0"
flutter build apk --debug
if not errorlevel 1 (
    echo.
    echo Build successful!
    echo APK location: build\app\outputs\flutter-apk\app-debug.apk
)
pause
