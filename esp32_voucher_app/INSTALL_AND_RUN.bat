@echo off
setlocal

echo === ESP32 Voucher Backend Setup ===
call "%~dp0backend\install_backend.bat" /quiet
if errorlevel 1 goto :install_failed

echo.
echo Starting backend at http://0.0.0.0:8080
call "%~dp0backend\run_backend.bat"
exit /b %errorlevel%

:install_failed
echo Backend installation failed. See the error above; no server was started.
pause
exit /b 1
