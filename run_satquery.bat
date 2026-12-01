@echo off
setlocal
title SatQuery AI - Local Server
cd /d "%~dp0"

echo =====================================================================
echo               SatQuery AI - Remote Sensing Studio
echo =====================================================================
echo.

set "PORT_NUM=%PORT%"
if "%PORT_NUM%"=="" set "PORT_NUM=8000"

powershell -NoProfile -Command "try { $t = New-Object System.Net.Sockets.TcpClient('127.0.0.1', %PORT_NUM%); $t.Close(); exit 0 } catch { exit 1 }"
if not errorlevel 1 (
    echo SatQuery AI server is already running on http://127.0.0.1:%PORT_NUM% .
    echo Opening in your browser...
    start "" "http://127.0.0.1:%PORT_NUM%"
    pause
    exit /b 0
)

set "PYTHON_EXE=python"
if exist ".venv\Scripts\python.exe" set "PYTHON_EXE=.venv\Scripts\python.exe"

if not exist "%PYTHON_EXE%" (
    where %PYTHON_EXE% >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Python was not found on PATH. Please install Python 3.11+ and retry.
        pause
        exit /b 1
    )
)

echo Starting SatQuery AI server on http://127.0.0.1:%PORT_NUM% ...
echo Your browser will open automatically once the server is ready (~10-20s).
echo Press Ctrl+C in this window anytime to stop the server.
echo.

start "" /b powershell -NoProfile -WindowStyle Hidden -Command "for ($i=0; $i -lt 90; $i++) { try { $tcp = New-Object System.Net.Sockets.TcpClient('127.0.0.1', %PORT_NUM%); $tcp.Close(); Start-Process 'http://127.0.0.1:%PORT_NUM%'; break } catch { Start-Sleep -Seconds 1 } }"

"%PYTHON_EXE%" app.py
echo.
echo Server stopped.
pause
