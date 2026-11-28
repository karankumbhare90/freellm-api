@echo off
setlocal EnableExtensions EnableDelayedExpansion
title FreeLLMAPI Gateway

:: Always run from the repository root where this script lives
cd /d "%~dp0"

:: Resolve Node.js / npm dynamically if not already in PATH
where node >nul 2>&1
if errorlevel 1 call :find_node

where node >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js ^(^>=20.18.0 ^<25.0.0^) was not found in PATH or standard nvm/nodejs folders.
    echo Please install Node.js or activate a version with nvm/fnm and try again.
    pause
    exit /b 1
)

where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm was not found alongside Node.js.
    pause
    exit /b 1
)

:: Bootstrap .env from .env.example on first run
if not exist ".env" if exist ".env.example" (
    echo Creating .env from .env.example ...
    copy /y ".env.example" ".env" >nul
)

:: Install dependencies automatically if node_modules is missing
if not exist "node_modules" (
    echo node_modules not found. Running npm install ...
    call npm install
    if errorlevel 1 (
        echo [ERROR] npm install failed.
        pause
        exit /b 1
    )
)

:: Read PORT from .env if set (default: 3001)
set "APP_PORT=3001"
if exist ".env" (
    for /f "usebackq tokens=1,* delims==" %%A in (".env") do (
        if /i "%%~A"=="PORT" if not "%%~B"=="" set "APP_PORT=%%~B"
    )
)

echo Starting FreeLLMAPI on http://localhost:%APP_PORT% ...
call npm run dev %*
pause
exit /b %errorlevel%

:find_node
if exist "%ProgramFiles%\nodejs\node.exe" (
    set "PATH=%ProgramFiles%\nodejs;%PATH%"
    goto :eof
)
if defined NVM_SYMLINK if exist "%NVM_SYMLINK%\node.exe" (
    set "PATH=%NVM_SYMLINK%;%PATH%"
    goto :eof
)
for %%B in ("%NVM_HOME%" "%LOCALAPPDATA%\nvm") do (
    if exist "%%~B" (
        for %%M in (22 24 20) do (
            for /f "delims=" %%D in ('dir /b /ad /o-n "%%~B\v%%M.*" 2^>nul') do (
                if exist "%%~B\%%D\node.exe" (
                    set "PATH=%%~B\%%D;%PATH%"
                    goto :eof
                )
            )
        )
    )
)
goto :eof
