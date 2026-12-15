@echo off
setlocal
echo ==========================================
echo   Mechanic Developer Environment Setup
echo ==========================================

REM 1. Resolve desktop paths and bundled Lua architecture
echo.
echo [1/5] Detecting bundled Lua architecture...
set "SCRIPT_DIR=%~dp0"
set "DESKTOP_DIR=%SCRIPT_DIR%.."
pushd "%DESKTOP_DIR%"
set "ABS_DESKTOP_DIR=%CD%"
popd

set "LUA_EXE=%ABS_DESKTOP_DIR%\bin\lua.exe"
if not exist "%LUA_EXE%" (
    echo "[ERROR] Bundled lua.exe not found at: %LUA_EXE%"
    exit /b 1
)

set "LUA_ARCH="
for /f "usebackq delims=" %%A in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$fs=[System.IO.File]::OpenRead($env:LUA_EXE); $br=New-Object System.IO.BinaryReader($fs); try { [void]$fs.Seek(0x3C, 'Begin'); $peOffset=$br.ReadInt32(); [void]$fs.Seek($peOffset + 4, 'Begin'); $machine=$br.ReadUInt16(); if ($machine -eq 0x14c) { 'x86' } elseif ($machine -eq 0x8664) { 'x64' } else { 'unknown' } } finally { $br.Close(); $fs.Close() }"`) do set "LUA_ARCH=%%A"

if "%LUA_ARCH%"=="" set "LUA_ARCH=unknown"
if "%LUA_ARCH%"=="unknown" (
    echo "[ERROR] Could not determine Lua architecture from: %LUA_EXE%"
    exit /b 1
)

echo Bundled Lua architecture: %LUA_ARCH%

REM 2. Find matching Visual Studio Build Tools Environment
echo.
echo [2/5] Finding Visual Studio Build Tools...
set "PROBE=%SCRIPT_DIR%setup_probe.ps1"
set "VS_PATH="
for /f "usebackq delims=" %%A in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%PROBE%" -Action vcvars -Arch %LUA_ARCH%`) do set "VS_PATH=%%A"
if not defined VS_PATH goto :no_vs

echo Found at: %VS_PATH%
call "%VS_PATH%" >NUL
where cl >nul 2>nul
if errorlevel 1 goto :vs_init_failed
echo Environment initialized.

REM 3. Verify Directories
echo.
echo [3/5] Verifying Dependencies...

set "LUA_INC=%ABS_DESKTOP_DIR%\include\lua\5.1"
set "LUA_LIB=%ABS_DESKTOP_DIR%\lib"

if not exist "%LUA_INC%\lua.h" goto :no_headers
if not exist "%LUA_LIB%\lua5.1.lib" goto :no_lib

set "LIB_ARCH="
for /f "usebackq delims=" %%A in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%PROBE%" -Action libarch -Path "%LUA_LIB%\lua5.1.lib"`) do set "LIB_ARCH=%%A"
if not defined LIB_ARCH set "LIB_ARCH=unknown"
if /I not "%LIB_ARCH%"=="%LUA_ARCH%" goto :lib_arch_mismatch
echo Dependencies found (lua5.1.lib is %LIB_ARCH%).

REM 4. Configure Luarocks
echo.
echo [4/5] Configuring Luarocks...
where luarocks >nul 2>nul
if errorlevel 1 goto :no_luarocks

REM luarocks may be a .bat launcher: without call, control never returns here.
echo Setting variables.LUA_INCDIR...
call luarocks --lua-version=5.1 config variables.LUA_INCDIR "%LUA_INC%"
if errorlevel 1 goto :luarocks_config_failed
echo Setting variables.LUA_LIBDIR...
call luarocks --lua-version=5.1 config variables.LUA_LIBDIR "%LUA_LIB%"
if errorlevel 1 goto :luarocks_config_failed

REM 5. Install Busted
echo.
echo [5/5] Installing Busted...
call luarocks --lua-version=5.1 install busted
if errorlevel 1 goto :busted_failed

echo.
echo ==========================================
echo   SUCCESS!
echo.
echo   You can now run:
echo     mech call addon.test
echo     mech setup-busted
echo ==========================================
exit /b 0

REM Error exits live outside parenthesized blocks so paths containing
REM parentheses, such as "Program Files (x86)", cannot break parsing.
:no_vs
echo [ERROR] Could not find Visual Studio Build Tools for Lua architecture %LUA_ARCH%.
echo Searched vswhere and every edition under Program Files and Program Files (x86).
echo Please install VS Build Tools with "Desktop development with C++".
exit /b 1

:vs_init_failed
echo [ERROR] %VS_PATH% did not put cl.exe on PATH.
exit /b 1

:no_headers
echo [ERROR] Lua headers not found at: %LUA_INC%
exit /b 1

:no_lib
echo [ERROR] Lua library not found at: %LUA_LIB%\lua5.1.lib
exit /b 1

:lib_arch_mismatch
echo [ERROR] %LUA_LIB%\lua5.1.lib is %LIB_ARCH% but bundled lua.exe is %LUA_ARCH%.
echo Replace lua5.1.lib with the import library from the same Lua build as lua.exe.
exit /b 1

:no_luarocks
echo [ERROR] 'luarocks' command not found. Please install LuaRocks and add to PATH.
echo Download: https://luarocks.org/
exit /b 1

:luarocks_config_failed
echo [ERROR] luarocks config failed with exit code %ERRORLEVEL%.
exit /b 1

:busted_failed
echo [ERROR] luarocks install busted failed with exit code %ERRORLEVEL%. Setup is not complete.
exit /b 1
