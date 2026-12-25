@rem https://github.com/hankst69/uSDXOpen.git
@echo off
call "%~dp0\maker_env.bat"

set "MAKER_DIR_PROJECTS_HAM_CLOCK=%MAKER_DIR_PROJECTS%\ham_HamClock"

rem HamClock creator died 2026 ()
:: https://github.com/marshmadnesss/ESPHamClock.git

rem HamClock continuation: OpenHamClock
:: https://github.com/openhamclock/hamclock-client-archive.git
:: https://github.com/openhamclock/hamclock.git
:: https://github.com/openhamclock/open-hamclock-backend.git

rem another HC backup with client a backend-replacement
:: https://github.com/ciphernaut/ESPHamClock.git

set "HAM_CLOCK_DIR_ARCHIVE=%MAKER_DIR_PROJECTS_HAM_CLOCK%\client_archive"
set "HAM_CLOCK_DIR_CLIENT=%MAKER_DIR_PROJECTS_HAM_CLOCK%\ohc_client"
set "HAM_CLOCK_DIR_SERVER=%MAKER_DIR_PROJECTS_HAM_CLOCK%\ohc_backend"

set "HAM_CLOCK_DIR_CLIENT_SERVER=%MAKER_DIR_PROJECTS_HAM_CLOCK%\client_and_server"

call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%HAM_CLOCK_DIR_CLIENT%" "https://github.com/openhamclock/hamclock.git"
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%HAM_CLOCK_DIR_SERVER%" "https://github.com/openhamclock/open-hamclock-backend.git"
call "%MAKER_ENV_CORE%\clone_in_folder.bat" "%HAM_CLOCK_DIR_CLIENT_SERVER%" "https://github.com/ciphernaut/ESPHamClock.git"

cd /d "%MAKER_DIR_PROJECTS_HAM_USDX%"