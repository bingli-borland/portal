@echo off
setlocal DisableDelayedExpansion
if "%~1"=="commit" goto start
if "%~1"=="push" goto start
if "%~1"=="pull" goto start
echo Usage: submodules.bat {commit^|push^|pull} [commit message]
exit /b 2

:start
set "action=%~1"
set "message=%~2"
if not defined message set "message=chore: update submodule"
pushd "%~dp0" || exit /b 1
set "failed=0"
for %%R in (rotation-monitor earl-etf-dashboard national-team-etf-flow dividend-dashboard) do call :process %%R
popd
exit /b %failed%

:process
echo === %~1: %action% ===
if not exist "%~1\.git" goto missing
set "branch="
for /f "delims=" %%B in ('git -C "%~1" branch --show-current') do set "branch=%%B"
if not "%branch%"=="dev" goto wrongbranch
if "%action%"=="commit" goto commit
if "%action%"=="push" goto push
git -C "%~1" pull --ff-only origin dev
if errorlevel 1 set "failed=1"
exit /b

:commit
git -C "%~1" add -A
if errorlevel 1 goto failure
git -C "%~1" diff --cached --quiet
if errorlevel 2 goto failure
if errorlevel 1 goto doCommit
echo No changes to commit
exit /b

:doCommit
git -C "%~1" commit -m "%message%"
if errorlevel 1 set "failed=1"
exit /b

:push
git -C "%~1" push -u origin HEAD:dev
if errorlevel 1 set "failed=1"
exit /b

:missing
echo Missing Git repository: %~1
goto failure

:wrongbranch
echo Expected dev branch in %~1
goto failure

:failure
set "failed=1"
exit /b 1
