@echo off
chcp 65001 >nul
echo Cleaning cache...
cd /d "%~dp0"

echo Deleting build directory...
if exist build rmdir /s /q build

echo Deleting .gradle cache...
if exist .gradle rmdir /s /q .gradle

echo Deleting android/.gradle cache...
if exist android\.gradle rmdir /s /q android\.gradle

echo Cleaning Flutter cache...
call flutter clean

echo Getting dependencies...
call flutter pub get

echo Generating Hive adapters...
call flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo Done! You can now run: flutter run or flutter build apk
pause
