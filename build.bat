@echo off
chcp 65001 >nul
setlocal EnableExtensions

pushd "%~dp0"

:: ============================================================================
:: Project configuration (777Labs Standard)
:: Note: Saved as UTF-8 (WITHOUT BOM) + CRLF. Keep echo text ASCII.
:: ============================================================================
set "APP_NAME=CellMemo"
set "APP_ID_NAME=CellMemo"
set "APP_VERSION=1.1.0"
set "SLN_PATH=CellMemo.sln"
set "CSPROJ_PATH=src\CellMemo\CellMemo.csproj"
set "EXE_NAME=CellMemo.exe"
set "ISS_PATH=installer\CellMemo.iss"
set "SELF_CONTAINED=true"
set "SETUP_EXE=dist\%APP_ID_NAME%_Setup_v%APP_VERSION%.exe"
set "PORTABLE_ZIP=dist\%APP_ID_NAME%_Portable_v%APP_VERSION%.zip"
set "PORTABLE_STAGE=dist\_portable_stage"

echo ========================================================
echo  %APP_NAME% Release Build and Packaging (777Labs)
echo ========================================================

:: [1/6] Verify icon assets (auto-generate if tools\process_icon.py exists)
if exist "assets\icon.ico" (
    echo [1/6] Icon asset verified: assets\icon.ico
    goto :run_tests
)
if exist "tools\process_icon.py" (
    echo [1/6] Generating icon assets...
    python "tools\process_icon.py"
    if errorlevel 1 goto :fail_step
    if not exist "assets\icon.ico" goto :missing_icon
    goto :run_tests
)
goto :missing_icon

:run_tests
:: [2/6] Run Release build and unit tests
echo [2/6] Running Release build and unit tests...
dotnet test "%SLN_PATH%" -c Release --verbosity minimal
if errorlevel 1 goto :fail_step

:: [3/6] Clean publish\ & dist\ and publish Release win-x64 (framework-expanded)
echo [3/6] Publishing Release win-x64 (self-contained=%SELF_CONTAINED%)...
if exist "publish" rmdir /s /q "publish"
if exist "dist" rmdir /s /q "dist"
dotnet publish "%CSPROJ_PATH%" -c Release -r win-x64 --self-contained %SELF_CONTAINED% -p:PublishSingleFile=false -o "publish"
if errorlevel 1 goto :fail_step

:: [4/6] Verify required publish and release outputs
echo [4/6] Verifying publish outputs...
if not exist "publish\%EXE_NAME%" goto :missing_output
if not exist "assets\icon.ico" goto :missing_output
if not exist "LICENSE" goto :missing_output
if not exist "README.md" goto :missing_output
echo Required files verified OK.

:: [5/6] Build Inno Setup installer (single-line checks avoid cmd (x86) parenthesis bug)
echo [5/6] Building Inno Setup installer...
set "INNO_BUILT="
set "ISCC_EXE="
for /f "delims=" %%I in ('where iscc 2^>nul') do (
    if not defined ISCC_EXE set "ISCC_EXE=%%I"
)
if not defined ISCC_EXE if exist "C:\Program Files\Inno Setup 7\ISCC.exe" set "ISCC_EXE=C:\Program Files\Inno Setup 7\ISCC.exe"
if not defined ISCC_EXE if exist "C:\Program Files (x86)\Inno Setup 7\ISCC.exe" set "ISCC_EXE=C:\Program Files (x86)\Inno Setup 7\ISCC.exe"
if not defined ISCC_EXE if exist "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" set "ISCC_EXE=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not defined ISCC_EXE if exist "C:\Program Files\Inno Setup 6\ISCC.exe" set "ISCC_EXE=C:\Program Files\Inno Setup 6\ISCC.exe"
if not defined ISCC_EXE if exist "%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe" set "ISCC_EXE=%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe"
if not defined ISCC_EXE if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC_EXE=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"

if not defined ISCC_EXE (
    echo [INFO] Inno Setup ISCC.exe was not found. Skipping installer step.
    goto :build_portable
)

if not exist "dist" mkdir "dist"
echo Using ISCC: "%ISCC_EXE%"
"%ISCC_EXE%" "%ISS_PATH%"
if errorlevel 1 goto :fail_step
if not exist "%SETUP_EXE%" goto :missing_output
set "INNO_BUILT=1"

:build_portable
:: [6/6] Build portable ZIP archive (publish\* excluding *.pdb + LICENSE + README.md)
echo [6/6] Building portable ZIP archive...
if not exist "dist" mkdir "dist"
if exist "%PORTABLE_STAGE%" rmdir /s /q "%PORTABLE_STAGE%"
if exist "%PORTABLE_ZIP%" del /f /q "%PORTABLE_ZIP%"
mkdir "%PORTABLE_STAGE%"

robocopy "publish" "%PORTABLE_STAGE%" /E /XF *.pdb /NFL /NDL /NJH /NJS /NC /NS /NP >nul
if errorlevel 8 goto :fail_step

copy /y "LICENSE" "%PORTABLE_STAGE%\LICENSE" >nul
if errorlevel 1 goto :fail_step
copy /y "README.md" "%PORTABLE_STAGE%\README.md" >nul
if errorlevel 1 goto :fail_step

powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path '%PORTABLE_STAGE%\*' -DestinationPath '%PORTABLE_ZIP%' -Force"
if errorlevel 1 goto :fail_step

rmdir /s /q "%PORTABLE_STAGE%"
if not exist "%PORTABLE_ZIP%" goto :missing_output

if not defined INNO_BUILT goto :done_portable_only

echo ========================================================
echo  Build and packaging succeeded!
echo  Installer: %SETUP_EXE%
echo  Portable:  %PORTABLE_ZIP%
echo ========================================================

popd
exit /b 0

:done_portable_only
echo ========================================================
echo  Build and portable packaging succeeded! (Inno Setup skipped)
echo  Portable:  %PORTABLE_ZIP%
echo ========================================================

popd
exit /b 0

:missing_icon
echo [ERROR] assets\icon.ico is missing.
if exist "%PORTABLE_STAGE%" rmdir /s /q "%PORTABLE_STAGE%"
popd
exit /b 1

:missing_output
echo [ERROR] Required file is missing in publish\, assets\, LICENSE, README.md, or dist\.
if exist "%PORTABLE_STAGE%" rmdir /s /q "%PORTABLE_STAGE%"
popd
exit /b 1

:fail_step
echo [ERROR] Build or packaging step failed.
if exist "%PORTABLE_STAGE%" rmdir /s /q "%PORTABLE_STAGE%"
popd
exit /b 1
