@echo off
setlocal
goto :START

:EXIT
endlocal
goto :EOF

:USAGE
echo USAGE: %~n0 ^<command^>        ^<command-args^>
echo        %~n0 --create^|-c       [message] [file_pattern]
echo        %~n0 --show^|-s        [stash_nr] [file_pattern]
echo        %~n0 --apply^|-a        stash_nr  [file_pattern]
echo        %~n0 --createPatch^|-cp stash_nr patch_file
echo        %~n0 --applyPatch^|-ap  patch_file
goto :EXIT

:START
if "%*" EQU ""  (goto :Usage)
set CreateStash=
set ShowStash=
set ApplyStash=
set CreatePatch=
set ApplyPatch=
set StashNr=
set FilePattern=
set CreateMessage=
:ParseCommandLine_loop
if /I "%~1" EQU "-c"            (set CreateStash=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "--create"      (set CreateStash=1& set "CreateMessage=%~2"& shift /2& goto :ParseCommandLine_loop)
if /I "%~1" EQU "-s"            (set ShowStash=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "--show"        (set ShowStash=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "-a"            (set ApplyStash=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "--apply"       (set ApplyStash=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "-cp"           (set CreatePatch=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "--createPatch" (set CreatePatch=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "-ap"           (set ApplyPatch=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "--applyPatch"  (set ApplyPatch=1& shift & goto :ParseCommandLine_loop)
if /I "%~1" EQU "-?"      (goto :Usage)
if /I "%~1" EQU "-h"      (goto :Usage)
if /I "%~1" EQU "--help"  (goto :Usage)
rem -- read free parameters
if "%1" NEQ "" (
  if "%CreateStash%" EQU "1" (
    if "%CreateMessage%" EQU "" (set "CreateMessage=%~1" & shift /1 & goto :ParseCommandLine_loop)
  )
)
if "%~1" NEQ "" (
  if "%CreateStash%" EQU "1" (
    rem if "%CreateMessage%" EQU "" (set "CreateMessage=%~1" & shift /1 & goto :ParseCommandLine_loop)
    if "%FilePattern%"   EQU "" (set "FilePattern=%~1"   & shift /1 & goto :ParseCommandLine_loop)
  ) else (
    if "%StashNr%"       EQU "" (set "StashNr=%~1"       & shift /1 & goto :ParseCommandLine_loop)
    if "%FilePattern%"   EQU "" (set "FilePattern=%~1"   & shift /1 & goto :ParseCommandLine_loop)
  )
)
if "%1"  NEQ "" (echo unknown option "%1" & shift /1 & goto :USAGE)

rem -- sanity checks
rem if "%CreateStash%" EQU "1" (if "%CreateMessage%" EQU "" (goto :USAGE))
if "%ApplyStash%" EQU "1"  (if "%StashNr%" EQU ""     (goto :USAGE))
if "%CreatePatch%" EQU "1" (if "%StashNr%" EQU ""     (goto :USAGE))
if "%CreatePatch%" EQU "1" (if "%FilePattern%" EQU "" (goto :USAGE))
if "%ApplyPatch%" EQU "1"  (if "%StashNr%" EQU ""     (goto :USAGE))
if "%ApplyPatch%" EQU "1"  (if not exist "%StashNr%"  (goto :USAGE))

rem -- command execution
if "%CreateStash%" EQU "1" (call :CREATE_STASH "%CreateMessage%" "%FilePattern%" & goto :EXIT)
if "%ShowStash%" EQU "1"   (if "%StashNr%" EQU "" (call :LIST_STASHES & goto :EXIT))
if "%ShowStash%" EQU "1"   (call :SHOW_STASH   "%StashNr%" "%FilePattern%" & goto :EXIT)
if "%CreatePatch%" EQU "1" (call :CREATE_PATCH "%StashNr%" "%FilePattern%" & goto :EXIT)
if "%ApplyPatch%" EQU "1"  (call :APPLY_PATCH  "%StashNr%" & goto :EXIT)
if "%ApplyStash%" EQU "1"  (call :APPLY_STASH  "%StashNr%" "%FilePattern%" & goto :EXIT)
echo unexpected command configuration
goto :USAGE

:CREATE_STASH
rem if "%~1" EQU "" call git stash save --keep-index 
rem if "%~1" NEQ "" call git stash save --keep-index "%~1"
if "%~1%~2" EQU "" call git stash --keep-index --
if "%~1%~2" EQU "" echo.&echo git stash apply stash@{0}
if "%~1%~2" EQU "" goto :EOF
if "%~1" EQU "" call git stash --keep-index "%~2"
if "%~1" NEQ "" call git stash --keep-index --message "%~1" "%~2"
echo.&echo git stash apply stash@{0}
goto :EOF

:LIST_STASHES
call git stash list
goto :EOF

:SHOW_STASH
rem arg1: StashNr
rem arg2: FilePattern
if "%StashNr%" EQU "" (goto :Usage)
if "%FilePattern%" NEQ "" (echo u selected the following files from stash "%StashNr%":)
if "%FilePattern%" NEQ "" (call git stash show "%StashNr%" --name-only | grep "%FilePattern%")
if "%FilePattern%" EQU "" (echo the stash "%StashNr%" contains the folowing files:)
if "%FilePattern%" EQU "" (call git stash show "%StashNr%" --name-only)
goto :EOF

:APPLY_STASH
rem arg1: StashNr
rem arg2: FilePattern
if "%StashNr%" EQU "" (goto :Usage)
call :SHOW_STASH
echo.
echo about to apply above listed files
pause
rem git diff stash@{7}^^1 stash@{7} -- Source/PythonPipelineAdapter/CApi.cpp
rem git diff stash@{7}^^1 stash@{7} -- Source/PythonPipelineAdapter/CApi.cpp | git apply
if "%FilePattern%" NEQ "" (for /f "tokens=*" %%f in ('call git stash show "%StashNr%" --name-only ^| grep "%FilePattern%"') do (git diff stash@{%StashNr%}^^1 stash@{%StashNr%} -- "%%f" | git apply))
if "%FilePattern%" EQU "" (git stash apply stash@{%StashNr%})
goto :EOF

:CREATE_PATCH
rem arg1: StashNr
rem arg2: PatchFileName
if "%~1" EQU "" (goto :Usage)
if "%~2" EQU "" (goto :Usage)
call git stash show "%~1" -p > "%~2"
goto :EOF

:APPLY_PATCH
rem arg1: PatchFileName
if "%~1" EQU "" (goto :Usage)
call git apply "%~1"
goto :EOF
