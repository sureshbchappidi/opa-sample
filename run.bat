@echo off
REM OPA Learning Application - Run Script (Windows)
REM This script starts the OPA server and runs the authorization tests

setlocal enabledelayedexpansion

set SCRIPT_DIR=%~dp0
set PROJECT_NAME=OPA Sample
set OPA_IMAGE=openpolicyagent/opa:1.18.2

REM Load OPA_IMAGE from .env if present
if exist "%SCRIPT_DIR%.env" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%SCRIPT_DIR%.env") do (
        if /I "%%~A"=="OPA_IMAGE" set "OPA_IMAGE=%%~B"
    )
)

echo ================================================
echo OPA Learning Application - Starting
echo ================================================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not installed
    echo Please install Docker Desktop from: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo [OK] Docker is installed
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed
    echo Please install Python from: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [OK] Python is installed
echo.

REM Set up Python virtual environment if it doesn't exist
if not exist "%SCRIPT_DIR%.venv" (
    echo Setting up Python virtual environment...
    python -m venv "%SCRIPT_DIR%.venv"
    echo [OK] Virtual environment created
    echo.
)

REM Activate virtual environment
call "%SCRIPT_DIR%.venv\Scripts\activate.bat"
echo [OK] Virtual environment activated
echo.

REM Install/upgrade required packages
echo Installing Python dependencies...
pip install -q requests
echo [OK] Dependencies installed
echo.

REM Check if OPA container is running
docker ps | findstr "opa" >nul 2>&1
if errorlevel 1 (
    echo Starting OPA server...
    REM Remove any existing OPA containers
    docker rm -f opa >nul 2>&1
    
    REM Start OPA with the policy file mounted
    docker run -d ^
        --name opa ^
        -p 8181:8181 ^
        -v "%SCRIPT_DIR%:/policies" ^
        %OPA_IMAGE% ^
        run --server --addr 0.0.0.0:8181 /policies/authz.rego
    
    REM Wait for OPA to start
    timeout /t 2 /nobreak >nul
    
    REM Check if OPA is healthy
    curl -s http://localhost:8181/health >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] OPA server failed to start
        docker logs opa
        pause
        exit /b 1
    )
    echo [OK] OPA server started successfully
) else (
    echo [OK] OPA container is already running
)

echo.
echo ================================================
echo Running Authorization Tests
echo ================================================
echo.

REM Run the Python application
python "%SCRIPT_DIR%app.py"

echo.
echo ================================================
echo [OK] Tests completed successfully!
echo ================================================
echo.
echo To clean up OPA container, run:
echo   docker rm -f opa
echo.
pause
