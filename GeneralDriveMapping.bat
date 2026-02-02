@echo off
setlocal enabledelayedexpansion

REM ========= CONFIG =========
set EXPECTED_SSID= ::EXPECTED_NETWORK_NAME_HERE
set WRONG_SSID=::EXPECTED_INCORRECT_NETWORK_NAME_HERE


set Z_PATH=::IP_AND_FOLDER_PATH1

set Y_PATH=::IP_AND_FOLDER_PATH2

set USER=::MAPPING_USERNAME
set PASSWORD=::MAPPING_PASSWORD
REM ===========================

REM ----- Get current SSID -----
for /f "tokens=2 delims=:" %%a in ('netsh wlan show interfaces ^| findstr "SSID"') do (
    set CURRENT_SSID=%%a
    goto :ssidFound
)
:ssidFound
set CURRENT_SSID=%CURRENT_SSID:~1%

echo Current network: %CURRENT_SSID%

REM ----- Switch network if needed -----
if /i "%CURRENT_SSID%"=="%WRONG_SSID%" (
    echo Switching from %WRONG_SSID% to %EXPECTED_SSID%...
    netsh wlan disconnect >nul 2>&1
    timeout /t 3 >nul
    netsh wlan connect name=%EXPECTED_SSID% >nul 2>&1
    timeout /t 6 >nul
)

REM ----- Re-check SSID -----
for /f "tokens=2 delims=:" %%a in ('netsh wlan show interfaces ^| findstr "SSID"') do (
    set CURRENT_SSID=%%a
    goto :ssidCheckDone
)
:ssidCheckDone
set CURRENT_SSID=%CURRENT_SSID:~1%

REM ----- Final check -----
if /i not "%CURRENT_SSID%"=="%EXPECTED_SSID%" (
    echo ERROR: Not connected to %EXPECTED_SSID%.
    echo Current network: %CURRENT_SSID%
    exit /b 1
)

echo Connected to %EXPECTED_SSID%. Mapping drives...

REM ----- Remove existing mappings (quiet) -----
net use Z: /delete /y >nul 2>&1
net use Y: /delete /y >nul 2>&1

REM ----- Map drives -----
net use Z: "%Z_PATH%" /user:%USER% %PASSWORD% /persistent:yes
net use Y: "%Y_PATH%" /user:%USER% %PASSWORD% /persistent:yes

echo Drives mapped successfully.

pause
