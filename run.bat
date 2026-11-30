@echo off
setlocal

set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend"
set "FRONTEND=%ROOT%frontend"
set "PYTHON=%BACKEND%\venv\Scripts\python.exe"

if not exist "%PYTHON%" (
    echo Backend environment not found. Complete the one-time setup in README.md first.
    exit /b 1
)

if not exist "%FRONTEND%\node_modules\vite\bin\vite.js" (
    echo Frontend dependencies not found. Run npm install in the frontend folder first.
    exit /b 1
)

if not exist "%BACKEND%\ecommerce.db" (
    echo Creating sample database...
    pushd "%BACKEND%"
    "%PYTHON%" database\setup_db.py
    if errorlevel 1 (
        popd
        exit /b 1
    )
    popd
)

where npm >nul 2>nul
if errorlevel 1 (
    if exist "%ProgramFiles%\nodejs\npm.cmd" (
        set "PATH=%ProgramFiles%\nodejs;%PATH%"
    ) else (
        echo Node.js and npm were not found. Install Node.js, then try again.
        exit /b 1
    )
)

powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8000/docs' -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
    start "agent-sql Backend" /D "%BACKEND%" "%PYTHON%" main.py
) else (
    echo Backend is already running.
)

powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:5173' -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
    start "agent-sql Frontend" /D "%FRONTEND%" cmd /k npm run dev
) else (
    echo Frontend is already running.
)

echo Opening agent-sql in your browser...
start "" "http://localhost:5173/app/workspace"
endlocal
git config --global user.name "Your Name"
git config --global user.email "you@example.com"