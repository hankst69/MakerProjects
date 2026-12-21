@if /i "%~1" equ "--shortcut-info" echo git_stash&goto :EOF
@"%~dp0..\core\git_stash.bat" %*