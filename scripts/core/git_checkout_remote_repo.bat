@echo off
:: %1 : other_repo url
:: %2 : other_repo_branch
:: %3 : this_repo_branch
:: %4 : other_repo_remote_name
set "_script_name=%~n0"
set "_remote_url=%~1"
set "_remote_branch=%~2"
set "_local_branch=%~3"
set "_remote_name=%~4"

if "%_remote_url%" equ "" (
  echo error: remote-url argument missing
  echo.
  :Usage
  echo.Usage: %_script_name% remote-url [remote-branch] [local-branch] [remote-name]
  echo.
  echo.   remote-url      : remote git repository which contains changes that shall be merged into local repository
  echo.   [remote-branch] : branch in remote repository that shall be merged ^(default = main^)
  echo.   [local-branch]  : local checkout branch                            ^(default = ^<remote-branch^>^)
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
)

echo --------------------------------------------------------------------------------------
echo updating local branch "%_local_branch%" from remote "%_remote_url%/%_remote_branch%"
echo --------------------------------------------------------------------------------------
:: Step 1: Add the remote repository
git remote add %_remote_name% "%_remote_url%" 2>nul
:: Step 2: Fetch changes from the remote repository
git fetch %_remote_name%
::echo on
:: Step 3: Delete existing local branch of same name
:: Step 3-1: Switch to local branch to unset any upstrem to allow deletion 
git switch -c %_local_branch% 2>nul &::switch to branch (create if not exists - but that command fails if existed already)
git switch %_local_branch% 2>nul    &::switch to branch again (in case previous switch with create failed)
:: Step 3-2: Remove upstream link before deleting the local branch
git branch --unset-upstream 2>nul
:: Step 3-3: Switch to main branch to be able to delete the local branch
git switch -c main 2>nul
git switch main 2>nul
:: Step 3-4: Delete the local branch
git branch -D %_local_branch%
:: Step 5: checkout remote branch fresh as new local branch
git switch -c %_local_branch% %_remote_name%/%_remote_branch%
