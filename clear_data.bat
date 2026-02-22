@echo off
echo Stopping Flutter processes...
taskkill /F /IM flutter.exe >nul 2>&1
taskkill /F /IM woo_manager_app.exe >nul 2>&1

echo Waiting for processes to stop...
timeout /t 2 /nobreak >nul

echo Clearing Hive database files...
del /F /Q "%USERPROFILE%\Documents\config.hive" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\config.lock" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\products.hive" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\products.lock" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\scan_records.hive" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\scan_records.lock" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\stores.hive" >nul 2>&1
del /F /Q "%USERPROFILE%\Documents\stores.lock" >nul 2>&1

echo Removing old product cache files...
for /d %%d in ("%USERPROFILE%\Documents\products_*") do rd /s /q "%%~d" >nul 2>&1

echo Database cleared successfully!
echo.
echo Please run: flutter run
pause
