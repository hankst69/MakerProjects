@rem "https://github.com/ha7ilm/openwebrx"
@rem "https://github.com/jketterl/openwebrx.git"
@rem "https://github.com/luarvique/openwebrx.git"
@echo off
call "%~dp0\maker_env.bat"

rem OpenWebRX  https://www.openwebrx.de/
rem OpenWebRX+ https://fms.komkon.org/OWRX/

set "MAKER_DIR_PROJECTS_HAM_OPENWEBRX=%MAKER_DIR_PROJECTS%\ham_OpenWebRx"

set "_OPENWEBRX_SRC_DIR=%MAKER_DIR_PROJECTS_HAM_OPENWEBRX%\openwebrx"
set "_OPENWEBRX+_SRC_DIR=%MAKER_DIR_PROJECTS_HAM_OPENWEBRX%\openwebrx+"

call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_OPENWEBRX_SRC_DIR%"  "https://github.com/jketterl/openwebrx.git" --switchBranch develop
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_OPENWEBRX+_SRC_DIR%" "https://github.com/luarvique/openwebrx.git"

cd /d "%MAKER_DIR_PROJECTS_HAM_OPENWEBRX%"
dir /ad
cd /d "%_OPENWEBRX+_SRC_DIR%"
