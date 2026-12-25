@if /i "%~1" equ "--shortcut-info" echo git_checkout_remote_repo&goto :EOF
@"%~dp0..\core\git_checkout_remote_repo.bat" %*