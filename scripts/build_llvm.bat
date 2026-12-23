@echo off
set "_BLLVM_START_DIR=%cd%"
call "%~dp0\maker_env.bat" %* --silent
call "%MAKER_ENV_CORE%\clear_temp_envs.bat" "_LLVM_" 1>nul 2>nul

set "_LLVM_VERSION=%MAKER_VERSION%"
set "_LLVM_REBUILD=%MAKER_REBUILD%"
set "_LLVM_BUILD_ARCH=%MAKER_BUILD_ARCH%"
set "_LLVM_BUILD_TYPE=%MAKER_BUILD_TYPE%"
set "_LLVM_BUILD_MODE=%MAKER_BUILD_MODE%"
set "_LLVM_BUILD_SYSTEM=%MAKER_BUILD_SYSTEM%"
set "_LLVM_BUILD_CONFIG=%MAKER_BUILD_CONFIG%"

rem apply defaults
if "%_LLVM_VERSION%" equ "" set _LLVM_VERSION=
set "_LLVM_BUILD_INFO=LLVM %_LLVM_VERSION% %MAKER_BUILD_INFO%"

call "%MAKER_ENV_CORE%\stop_watch.bat"
set "_LLVM_BUILD_DATE_START=%_DATE_%"
set "_LLVM_BUILD_TIME_START=%_TIME_UI%"
set "_LLVM_BUILD_DATETIME_START=%_DATETIME_%"

rem (1) *** cloning LLVM sources ***
rem if "%MAKER_MSG_VERBOSE%" neq "" set MAKER
rem if "%MAKER_MSG_VERBOSE%" neq "" set _LLVM_

rem defines: LLVM_DIR
rem defines: LLVM_SOURCES_DIR
call "%MAKER_DIR_SCRIPTS%\clone_llvm.bat" %_LLVM_VERSION% %MAKER_MSG_VERBOSE%

if "%LLVM_DIR%" EQU "" (echo cloning LLVM %_LLVM_VERSION% failed &goto :EOF)
if "%LLVM_SOURCES_DIR%" EQU "" (echo cloning LLVM %_LLVM_VERSION% failed &goto :EOF)
if not exist "%LLVM_DIR%" (echo cloning LLVM %_LLVM_VERSION% failed &goto :EOF)
if not exist "%LLVM_SOURCES_DIR%" (echo cloning LLVM %_LLVM_VERSION% failed &goto :EOF)

set "_LLVM_BIN_DIR=%LLVM_DIR%\llvm%_LLVM_VERSION%-%_LLVM_BUILD_CONFIG%"
rem set "_LLVM_BUILD_DIR=%LLVM_SOURCES_DIR%\._%_LLVM_BUILD_CONFIG%"
set "_LLVM_BUILD_DIR=%LLVM_DIR%\._%_LLVM_BUILD_CONFIG%"

set "_LLVM_LOGFILE=%LLVM_DIR%\.logs\llvm_build_%_LLVM_VERSION%_%_LLVM_BUILD_CONFIG%_%_LLVM_BUILD_DATETIME_START%.log"
if not exist "%LLVM_DIR%\.logs" mkdir "%LLVM_DIR%\.logs"
echo.%_LLVM_BUILD_DATE_START% %_LLVM_BUILD_TIME_START% >"%_LLVM_LOGFILE%"
set _LLVM_TEE_LOG=^| "%MAKER_ENV_CORE%\tee.bat" "%_LLVM_LOGFILE%"

if "%MAKER_MSG_VERBOSE%" neq "" set MAKER
if "%MAKER_MSG_VERBOSE%" neq "" set _LLVM_

rem (2) *** removing prior build outputs ***
if "%_LLVM_REBUILD%" neq "" (
  echo preparing rebuild...
  rmdir /s /q "%_LLVM_BIN_DIR%" 1>nul 2>nul
  rmdir /s /q "%_LLVM_BUILD_DIR%" 1>nul 2>nul
)

rem build validation
set "_LLVM_TEST_LIB1=%_LLVM_BIN_DIR%\lib\libLLVMCore.a"
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_TEST_LIB1=%_LLVM_BIN_DIR%\lib\LLVMCore.lib"
set "_LLVM_TEST_LIB2=%_LLVM_BIN_DIR%\lib\liblldWasm.a"
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_TEST_LIB2=%_LLVM_BIN_DIR%\lib\lldWasm.lib"
set "_LLVM_TEST_EXE1=%_LLVM_BIN_DIR%\bin\llvm-link%_LLVM_EXEEXTENSION%"
set "_LLVM_TEST_EXE2=%_LLVM_BIN_DIR%\bin\clang%_LLVM_EXEEXTENSION%"
set "_LLVM_TEST_EXE3=%_LLVM_BIN_DIR%\bin\flang%_LLVM_EXEEXTENSION%"

set "_LLVM_TEST_EXE1=%_LLVM_BIN_DIR%\bin\llvm-link.exe"
set "_LLVM_TEST_EXE2=%_LLVM_BIN_DIR%\bin\clang-cpp.exe"
set "_LLVM_TEST_EXE3=%_LLVM_BIN_DIR%\bin\clang-cl.exe"

if not exist "%_LLVM_TEST_LIB2%" goto :_rebuild
if not exist "%_LLVM_TEST_EXE2%" goto :_rebuild
goto :_install2_done


rem (3) *** ensuring prerequisites ***
:_rebuild
echo.BUILD-LOGFILE : "%_LLVM_LOGFILE%"
echo.
echo.>>"%_LLVM_LOGFILE%"
echo rebuilding %_LLVM_BUILD_INFO% from sources %_LLVM_TEE_LOG%
echo see https://llvm.org/docs/GettingStarted.html#getting-the-source-code-and-building-llvm %_LLVM_TEE_LOG%
echo.
echo.>>"%_LLVM_LOGFILE%"
echo *** THIS REQUIRES VisualStudio 2019 or 2022 or Mingw-w64 %_LLVM_TEE_LOG%
echo *** THIS REQUIRES Cmake 3.16 or newer %_LLVM_TEE_LOG%
echo.
echo.>>"%_LLVM_LOGFILE%"
set _LLVM_CMAKE_VERSION=GEQ3.16

rem ensure msvs version and amd64 target architecture or MinGW gcc
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" call "%MAKER_DIR_SCRIPTS%\ensure_msvs.bat" GEQ2019 amd64 %MAKER_MSG_VERBOSE%
if /I "%_LLVM_BUILD_SYSTEM%" equ "gnu" call "%MAKER_DIR_SCRIPTS%\ensure_gcc.bat" %MAKER_MSG_VERBOSE%
if %ERRORLEVEL% NEQ 0 (
  echo error: BuildSystem %_LLVM_BUILD_SYSTEM% is not available %_LLVM_TEE_LOG%
  goto :_exit
)
if /I "%_LLVM_BUILD_SYSTEM%" neq "gnu" if /I "%_LLVM_BUILD_SYSTEM%" neq "msvs" (
  echo error: BuildSystem %_LLVM_BUILD_SYSTEM% is not available %_LLVM_TEE_LOG%
  goto :_exit
)
rem validate cmake
call "%MAKER_DIR_SCRIPTS%\validate_cmake.bat" %_LLVM_CMAKE_VERSION%
if %ERRORLEVEL% NEQ 0 (
  echo error: CMAKE %_LLVM_CMAKE_VERSION% is not available %_LLVM_TEE_LOG%
  goto :_exit
)

if not exist "%_LLVM_BIN_DIR%" mkdir "%_LLVM_BIN_DIR%"
if not exist "%_LLVM_BUILD_DIR%" mkdir "%_LLVM_BUILD_DIR%"

if not exist "%_LLVM_TEST_LIB1%" goto :_configure
if not exist "%_LLVM_TEST_EXE1%" goto :_configure
if not exist "%_LLVM_TEST_LIB2%" goto :_configure2
if not exist "%_LLVM_TEST_EXE2%" goto :_configure2
goto :_validate


:_configure
echo.&echo.>>"%_LLVM_LOGFILE%"
echo CONFIGURE %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
rem
set "_LLVM_CONFIG_GENERATOR=Ninja"
set "_LLVM_CONFIG_OPTIONS="
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_CONFIG_GENERATOR=Visual Studio %MSVS_VERSION_MAJOR% %MSVS_YEAR%"
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_CONFIG_OPTIONS=-A %_LLVM_BUILD_ARCH% -Thost=x64"
echo using generator "%_LLVM_CONFIG_GENERATOR%" %_LLVM_TEE_LOG%
rem
rem if "%_LLVM_BUILD_MODE%" equ "shared" set "_LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DBUILD_SHARED_LIBS=ON"
rem if "%_LLVM_BUILD_MODE%" equ "static" set "_LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DBUILD_SHARED_LIBS=OFF"
set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DCMAKE_BUILD_TYPE="%_LLVM_BUILD_TYPE%" -DLLVM_INCLUDE_TESTS=OFF -DCLANG_INCLUDE_TESTS=OFF
rem
echo cmake -S "%LLVM_SOURCES_DIR%\llvm" -B "%_LLVM_BUILD_DIR%" --install-prefix "%_LLVM_BIN_DIR%" -G "%_LLVM_CONFIG_GENERATOR%" %_LLVM_CONFIG_OPTIONS% --log-level=VERBOSE %_LLVM_TEE_LOG%
call cmake -S "%LLVM_SOURCES_DIR%\llvm" -B "%_LLVM_BUILD_DIR%" --install-prefix "%_LLVM_BIN_DIR%" -G "%_LLVM_CONFIG_GENERATOR%" %_LLVM_CONFIG_OPTIONS% --log-level=VERBOSE >>"%_LLVM_LOGFILE%" 2>&1
:_configure_done
echo CONFIGURE %_LLVM_BUILD_INFO% done %_LLVM_TEE_LOG%
echo.&echo.>>"%_LLVM_LOGFILE%"

:_build
echo BUILD %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
cd /d "%_LLVM_BUILD_DIR%"
echo cmake --build . --config %_LLVM_BUILD_TYPE% --parallel %MAKER_NUM_PARALLEL% %_LLVM_TEE_LOG%
call cmake --build . --config %_LLVM_BUILD_TYPE% --parallel %MAKER_NUM_PARALLEL% >>"%_LLVM_LOGFILE%" 2>&1
:_build_done
echo BUILD %_LLVM_BUILD_INFO% done %_LLVM_TEE_LOG%
echo.&echo.>>"%_LLVM_LOGFILE%"

:_install
echo INSTALL %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
cd /d "%_LLVM_BUILD_DIR%"
echo cmake --install . %_LLVM_TEE_LOG%
call cmake --install . >>"%_LLVM_LOGFILE%" 2>&1
:_install_done
dir /s /b "%_LLVM_BIN_DIR%" >>"%_LLVM_LOGFILE%"
dir "%_LLVM_BIN_DIR%\bin" >>"%_LLVM_LOGFILE%"
if exist "%_LLVM_TEST_EXE1%" (
  echo INSTALL %_LLVM_BUILD_INFO% done %_LLVM_TEE_LOG%
  echo.&echo.>>"%_LLVM_LOGFILE%"
) else (
  echo error: INSTALL %_LLVM_BUILD_INFO% FAILED %_LLVM_TEE_LOG%
  echo.&echo.>>"%_LLVM_LOGFILE%"
)

:_configure2
echo CONFIGURE-2 %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
rem
set "_LLVM_CONFIG_GENERATOR=Ninja"
set "_LLVM_CONFIG_OPTIONS="
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_CONFIG_GENERATOR=Visual Studio %MSVS_VERSION_MAJOR% %MSVS_YEAR%"
if /I "%_LLVM_BUILD_SYSTEM%" equ "msvs" set "_LLVM_CONFIG_OPTIONS=-A %_LLVM_BUILD_ARCH% -Thost=x64"
echo using generator "%_LLVM_CONFIG_GENERATOR%" %_LLVM_TEE_LOG%
rem
rem https://llvm.org/docs/CMake.html#frequently-used-llvm-related-variables
rem
set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_RTTI="on"
rem
rem set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="all"
rem set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="clang;clang-tools-extra;lld;lldb;flang"
rem set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="clang;flang;lld;lldb;libc"
rem set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="bolt;clang;clang-tools-extra;flang;lld;lldb;mlir;polly;libc"
set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="clang;lld;lldb;clang-tools-extra"
rem set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DLLVM_ENABLE_PROJECTS="clang;lld;lldb"
rem
rem if "%_LLVM_BUILD_MODE%" equ "shared" set "_LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DBUILD_SHARED_LIBS=ON"
rem if "%_LLVM_BUILD_MODE%" equ "static" set "_LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DBUILD_SHARED_LIBS=OFF"
set _LLVM_CONFIG_OPTIONS=%_LLVM_CONFIG_OPTIONS% -DCMAKE_BUILD_TYPE="%_LLVM_BUILD_TYPE%"
rem
echo cmake -S "%LLVM_SOURCES_DIR%\llvm" -B "%_LLVM_BUILD_DIR%" --install-prefix "%_LLVM_BIN_DIR%" -G "%_LLVM_CONFIG_GENERATOR%" %_LLVM_CONFIG_OPTIONS% --log-level=VERBOSE %_LLVM_TEE_LOG%
call cmake -S "%LLVM_SOURCES_DIR%\llvm" -B "%_LLVM_BUILD_DIR%" --install-prefix "%_LLVM_BIN_DIR%" -G "%_LLVM_CONFIG_GENERATOR%" %_LLVM_CONFIG_OPTIONS% --log-level=VERBOSE >>"%_LLVM_LOGFILE%" 2>&1
:_configure2_done
echo CONFIGURE-2 %_LLVM_BUILD_INFO% done %_LLVM_TEE_LOG%
echo.&echo.>>"%_LLVM_LOGFILE%"

:_build2
echo BUILD-2 %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
cd /d "%_LLVM_BUILD_DIR%"
echo cmake --build . --config %_LLVM_BUILD_TYPE% --parallel %MAKER_NUM_PARALLEL% %_LLVM_TEE_LOG%
call cmake --build . --config %_LLVM_BUILD_TYPE% --parallel %MAKER_NUM_PARALLEL% >>"%_LLVM_LOGFILE%" 2>&1
:_build2_done
echo BUILD-2 %_LLVM_BUILD_INFO% done %_LLVM_TEE_LOG%
echo.&echo.>>"%_LLVM_LOGFILE%"

:_install2
echo INSTALL-2 %_LLVM_BUILD_INFO% %_LLVM_TEE_LOG%
cd /d "%_LLVM_BUILD_DIR%"
echo cmake --install . %_LLVM_TEE_LOG%
call cmake --install . >>"%_LLVM_LOGFILE%" 2>&1
:_install2_done
dir /s /b "%_LLVM_BIN_DIR%" >>"%_LLVM_LOGFILE%"
dir "%_LLVM_BIN_DIR%\bin" >>"%_LLVM_LOGFILE%"
if exist "%_LLVM_TEST_EXE2%" (
  echo INSTALL-2 %_LLVM_BUILD_INFO% DONE %_LLVM_TEE_LOG%
  echo.&echo.>>"%_LLVM_LOGFILE%"
) else (
  echo error: INSTALL-2 %_LLVM_BUILD_INFO% FAILED %_LLVM_TEE_LOG%
  echo.&echo.>>"%_LLVM_LOGFILE%"
  goto :_validate
)

:_validate
call "%MAKER_ENV_CORE%\stop_watch.bat" "%_LLVM_BUILD_DATETIME_START%"
set "_LLVM_BUILD_DATE_STOP=%_DATE_%"
set "_LLVM_BUILD_TIME_STOP=%_TIME_UI%"
set "_LLVM_BUILD_DURATION=%_DIFFT_DUR_SS%"
if not exist "%_LLVM_TEST_EXE1%" goto :_exit
if not exist "%_LLVM_TEST_EXE2%" goto :_exit
echo.>>"%_LLVM_LOGFILE%"
echo.%_LLVM_BUILD_DATE_START% %_LLVM_BUILD_TIME_START%...%_LLVM_BUILD_TIME_STOP% ^(duration %_LLVM_BUILD_DURATION% sec^)>>"%_LLVM_LOGFILE%"
echo.&echo.>>"%_LLVM_LOGFILE%"

rem *** make LLVM available for CMAKE ***
echo @set LLVM_build_config=%_LLVM_BUILD_CONFIG%>"%_LLVM_BIN_DIR%\bin\LLVM_build_config.bat"
set "LLVM_INSTALL_DIR=%_LLVM_BIN_DIR%"
set "LLVM_VERSION=%_LLVM_VERSION%"
if "%MAKER_MSG_VERBOSE%" neq "" set LLVM_

call "%MAKER_DIR_SCRIPTS%\validate_llvm.bat" "%_LLVM_VERSION%" 1>nul 2>nul
if %ERRORLEVEL% EQU 0 goto :_exit
rem *** make LLVM available as TOOL ***
set "PATH=%PATH%;%_LLVM_BIN_DIR%\bin"
rem autro
echo.BUILD-LOGFILE : "%_LLVM_LOGFILE%" %_LLVM_TEE_LOG%
echo.BUILD-START   : %_LLVM_BUILD_DATE_START% %_LLVM_BUILD_TIME_START% %_LLVM_TEE_LOG%
echo.BUILD-STOP    : %_LLVM_BUILD_DATE_STOP% %_LLVM_BUILD_TIME_STOP% %_LLVM_TEE_LOG%
echo.BUILD-DURATION: %_LLVM_BUILD_DURATION% sec %_LLVM_TEE_LOG%
echo.

:_exit
cd /d "%LLVM_DIR%"
cd /d "%_BLLVM_START_DIR%"
set _BLLVM_START_DIR=
call "%MAKER_ENV_CORE%\clear_temp_envs.bat" "_LLVM_" 1>nul 2>nul
call "%MAKER_DIR_SCRIPTS%\validate_llvm.bat" --no_errors
