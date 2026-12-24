@echo off
setlocal
cd /d "%~dp0"

where py >nul 2>nul
if errorlevel 1 goto :no_python
py -3 -c "import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)"
if errorlevel 1 goto :old_python

if not exist .venv\Scripts\python.exe (
  echo Creating Python virtual environment...
  py -3 -m venv .venv
  if errorlevel 1 goto :failed
)
call .venv\Scripts\activate.bat
if errorlevel 1 goto :failed

echo Updating pip...
python -m pip install --upgrade pip
if errorlevel 1 goto :failed

echo Installing backend dependencies...
python -m pip install -r requirements.txt
if errorlevel 1 goto :failed

if not exist .env (
  python -c "import secrets,pathlib;pathlib.Path('.env').write_text('ADMIN_USER=admin\nADMIN_PASSWORD=VoucherAdmin2026!\nTOKEN_KEY='+secrets.token_urlsafe(48)+'\nTOKEN_TTL_SECONDS=43200\nAPP_TIMEZONE=Asia/Manila\n',encoding='utf-8')"
  if errorlevel 1 goto :failed
  echo Created first-run account: admin / VoucherAdmin2026!
  echo Change the password after first login. Keep the backend folder private.
) else (
  echo Keeping existing .env credentials.
)

echo Backend dependencies installed successfully.
if /i "%~1"=="/quiet" goto :success
pause
:success
exit /b 0

:no_python
echo Python Launcher not found. Install Python 3.10+ from python.org and enable Add Python to PATH.
goto :failed

:old_python
echo Python 3.12 or newer is required. Install an updated Python Launcher/runtime.
goto :failed

:failed
echo Backend install failed. Check the error above, Python version, disk space, and internet access.
if /i "%~1"=="/quiet" exit /b 1
pause
exit /b 1
