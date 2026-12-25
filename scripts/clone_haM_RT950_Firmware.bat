@echo off
call "%~dp0\maker_env.bat" %*

set "MAKER_DIR_PROJECTS_HAM_RT950PRO=%MAKER_DIR_PROJECTS%\ham_rt950pro"

rem RT950PRO FIRMWARE repositores

rem orig RadTel-FW V0.27:
:: https://github.com/Hertzz58/Radtel-RT950-Pro-Firmware.git
:: https://github.com/impatientia/Radtel-RT950-Pro-Firmware.git
:: https://github.com/hankst69/Radtel-RT950-Pro-Firmware.git

rem orig RadTel-FW Patches:
:: https://github.com/punk-kaos/Radmod.git

rem PocketFox Firmware (C + Python):
:: https://github.com/lycanananas/PocketFox-RT950Pro.git

rem Ferrite Firmware (Embbeded Rust + Python):
:: https://github.com/FerriteFW/ferrite.git
:: https://github.com/FerriteFW/console.git

rem Hiram (Ferrite based):
:: https://github.com/RAD950-Mode/hiram.git
:: https://github.com/RAD950-Mode/ferrite
:: https://github.com/RAD950-Mode/rad950.git

set "RT950PRO_DIR=%MAKER_DIR_PROJECTS_HAM_RT950PRO%"

set "RT950PRO_DIR_ORIG-FIRMWARE-027=%RT950PRO_DIR%\radtel_firmware_027"
set "RT950PRO_DIR_RADMOD-SSB=%RT950PRO_DIR%\ratdtel_fwmod_ssbtx"

set "RT950PRO_DIR_POCKETFOX-FIRMWARE=%RT950PRO_DIR%\pocketfox_firmware"
set "RT950PRO_DIR_FERRITE-FIRMWARE=%RT950PRO_DIR%\ferrite_firmware"
set "RT950PRO_DIR_FERRITE-CONSOLE=%RT950PRO_DIR%\ferrite_console"
set "RT950PRO_DIR_HIRAM-FIRMWARE=%RT950PRO_DIR%\hiram_firmware"


call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_ORIG-FIRMWARE-027%"  "https://github.com/Hertzz58/Radtel-RT950-Pro-Firmware.git" %MAKER_MSG_SILENT%
call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_RADMOD-SSB%"         "https://github.com/punk-kaos/Radmod.git" %MAKER_MSG_SILENT%
call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_POCKETFOX-FIRMWARE%" "https://github.com/lycanananas/PocketFox-RT950Pro.git" %MAKER_MSG_SILENT%
call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_FERRITE-FIRMWARE%"   "https://github.com/FerriteFW/ferrite.git" %MAKER_MSG_SILENT%
call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_FERRITE-CONSOLE%"    "https://github.com/FerriteFW/console.git" %MAKER_MSG_SILENT%
call "%MAKER_ENV_CORE%\clone_in_folder" "%RT950PRO_DIR_HIRAM-FIRMWARE%"     "https://github.com/RAD950-Mode/hiram.git" %MAKER_MSG_SILENT%


cd /d "%RT950PRO_DIR_HIRAM-FIRMWARE%"
:: Sync Hiram with Ferrite (checkout Ferrite main as upstream)
echo.
call "%MAKER_ENV_CORE%\git_checkout_remote_repo" "https://github.com/FerriteFW/ferrite.git"  main  ferrite_main  upstream_ferrite

:: Sync this Forks main branch with Fork-Origin main branch
::echo.
::call "%MAKER_ENV_CORE%\git_merge_remote_repo" "https://github.com/NathanBarguss/Chirp_Radtel-RT-950-Pro.git" main

echo.
:: Checkout the Development Branch (create from main if not exist yet)
set RT950PRO_HIRAM_DEV_BRANCH=dev
git switch -c main 2>nul
git switch main
git switch -c %RT950PRO_HIRAM_DEV_BRANCH% 2>nul
git switch %RT950PRO_HIRAM_DEV_BRANCH% 2>nul
::git branch --set-upstream-to=origin/%RT950PRO_HIRAM_DEV_BRANCH% %RT950PRO_HIRAM_DEV_BRANCH%
git pull 2>nul
::cd /d "%RT950PRO_DIR%"
