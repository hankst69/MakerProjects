@rem HackRF+PortaPack - Mayhem
@rem https://github.com/portapack-mayhem/mayhem-firmware
@rem https://github.com/portapack-mayhem/mayhem-mdk
@rem https://github.com/portapack-mayhem/mayhem-freqman-files
@rem https://github.com/portapack-mayhem/MayhemHub
@echo off
call "%~dp0\maker_env.bat"

set "MAKER_DIR_PROJECTS_HAM_HACKRF=%MAKER_DIR_PROJECTS%\ham_HackRF"

set "_HACKRF_DIR=%MAKER_DIR_PROJECTS_HAM_HACKRF%"

set "_HACKRF_FIRMWARE_DIR=%_HACKRF_DIR%\mayhem-firmware"
set "_HACKRF_MDK_DIR=%_HACKRF_DIR%\mayhem-mdk"
set "_HACKRF_FREQUMAN_DIR=%_HACKRF_DIR%\mayhem-freqman-files"
set "_HACKRF_HUB_DIR=%_HACKRF_DIR%\MayhemHub"

if /i "%MAKER_UNKNOWN_SWITCH_1%" equ "--all" goto :CloneAll
if /i "%MAKER_UNKNOWN_SWITCH_1%" equ "-a" goto :CloneAll

call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_HACKRF_FIRMWARE_DIR%" "https://github.com/portapack-mayhem/mayhem-firmware.git" %*
echo.
echo myhem tools for data generation:
cd /d "%_HACKRF_FIRMWARE_DIR%\firmware\tools"
echo cd /d "%_HACKRF_FIRMWARE_DIR%\firmware\tools"
echo ^>python generate_world_map.bin.py
echo ^>python make_airlines_db\make_airlines_db.py
goto :EOF

:CloneAll
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_HACKRF_FIRMWARE_DIR%" "https://github.com/portapack-mayhem/mayhem-firmware.git" --recurse-submodules %*
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_HACKRF_MDK_DIR%" "https://github.com/portapack-mayhem/mayhem-mdk.git" %*
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_HACKRF_FREQUMAN_DIR%" "https://github.com/portapack-mayhem/mayhem-freqman-files.git" %*
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%_HACKRF_HUB_DIR%" "https://github.com/portapack-mayhem/MayhemHub.git" %*
cd /d "%_HACKRF_DIR%"

