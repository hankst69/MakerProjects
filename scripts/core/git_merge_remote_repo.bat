@echo off
:: %1 : other_repo url
:: %2 : other_repo_branch
:: %3 : this_repo_branch
:: %4 : other_repo_remote_name
set "_script_name=%~n0"
set _push_merge=

if /I "%~1" equ "--script_name" (
  set "_script_name=%~2"
  shift
  shift
)
if /I "%~1" equ "--push_merge" (
  set _push_merge=true
  shift
)

set "_remote_url=%~1"
set "_remote_branch=%~2"
set "_local_branch=%~3"
set "_remote_name=%~4"

if "%_remote_url%" equ "" (
  echo error: remote-url argument missing
  echo.
  :Usage
  echo.Usage: %_script_name% [--push_merge] remote-url [remote-branch] [local-branch] [remote-name]
  echo.
  echo.   remote-url      : remote git repository which contains changes that shall be merged into local repository
  echo.   [remote-branch] : branch in remote repository that shall be merged ^(default = main^)
  echo.   [local-branch]  : target branch in local repository for the merge  ^(default = ^<remote-branch^>^)
  echo.   [remote-name]   : name of remote repository in local repository    ^(default = upstream^)
  goto :EOF
)
if "%_remote_branch%" equ "" set "_remote_branch=main"
if "%_local_branch%"  equ "" set "_local_branch=%_remote_branch%"
if "%_remote_name%"   equ "" set "_remote_name=upstream"

::set _script_name=
if "%_script_name%" neq "" (
  echo %_script_name%:
  echo.  remote_url   : "%_remote_url%"
  echo.  remote_branch: "%_remote_branch%"
  echo.  local_branch : "%_local_branch%"
  echo.  remote_name  : "%_remote_name%"
  echo.  push_merge   : "%_push_merge%"
)

echo --------------------------------------------------------------------------------------
echo merging "%_remote_url%/%_remote_branch%" into local branch "%_local_branch%"
echo --------------------------------------------------------------------------------------

:: Step 1: Add the remote repository
git remote add %_remote_name% "%_remote_url%" 2>nul

:: Step 2: Fetch changes from the remote repository
git fetch %_remote_name%

:: Step 3: Switch to (new) local branch
git switch -c %_local_branch%
git switch %_local_branch%
git pull 2>nul

if "%_push_merge%" equ "" (
  :: Step 4: Merge changes into your local branch (no-commit)
  git merge --no-commit %_remote_name%/%_remote_branch%
) else (
  :: Step 4: Merge changes into your local branch
  git merge --commit %_remote_name%/%_remote_branch%
  :: Step 5: Push the updated branch to your fork
  git push origin %_local_branch%
)
