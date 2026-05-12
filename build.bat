@echo off
REM Spring OAuth2 Demo - Build and Run Script
REM This script helps with common development tasks

setlocal enabledelayedexpansion

if "%1"=="" goto show_help
if "%1"=="build" goto build
if "%1"=="run" goto run
if "%1"=="test" goto test
if "%1"=="clean" goto clean
if "%1"=="help" goto show_help
if "%1"=="all" goto build_and_run

echo Unknown command: %1
goto show_help

:build
echo Building Spring OAuth2 Demo Application...
call gradlew clean build
goto end

:run
echo Running Spring OAuth2 Demo Application...
call gradlew bootRun
goto end

:test
echo Running tests...
call gradlew test
goto end

:clean
echo Cleaning build artifacts...
call gradlew clean
goto end

:build_and_run
echo Building and Running Spring OAuth2 Demo Application...
call gradlew clean build
if !errorlevel! equ 0 (
    echo.
    echo Build successful! Starting application...
    echo Server will be available at: https://localhost:8443
    echo.
    call gradlew bootRun
) else (
    echo Build failed!
)
goto end

:show_help
echo.
echo Spring OAuth2 Demo - Build Helper Script
echo.
echo Usage: build.bat [COMMAND]
echo.
echo Commands:
echo   build       - Build the application
echo   run         - Run the application
echo   test        - Run tests
echo   clean       - Clean build artifacts
echo   all         - Build and run the application
echo   help        - Show this help message
echo.
echo Examples:
echo   build.bat build           - Compile the project
echo   build.bat run             - Run the OAuth2 server
echo   build.bat test            - Execute unit tests
echo   build.bat all             - Build and start the server
echo.
echo After starting the server, test the health endpoint:
echo   curl -k https://localhost:8443/oauth/health
echo.

:end
endlocal

