@echo off

setlocal enabledelayedexpansion

set dataSource=%1

if "%dataSource%"=="" (
    echo Error: please provide the data source name.
    echo Usage: query.cmd ^<data source^> [json file]
    exit /b 1
)

call ".\env.bat"

set DEFAULT_JSON_FILE=jdbc-schema.json

if "%2"=="" (
    set JSON_FILE=%DEFAULT_JSON_FILE%
) else (
    set JSON_FILE=%2
)

if NOT exist "%JAVA_HOME%\lib" (
    echo The JRE was not found in current directory ^(JAVA_HOME^)
    echo Please edit your environment and set the JAVA_HOME variable.
    pause
    exit /b 1
)

"%JAVA_HOME%\bin\java" -jar jdbc-tester.jar "%dataSource%" "%JSON_FILE%"

:exit