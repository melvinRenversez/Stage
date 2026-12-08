@echo off
setlocal DisableDelayedExpansion

cls

set "v=10.200.1.2"

set "SSH_HOST=192.168.10.1"
set "SSH_USER=root"
set "SSH_PASSWORD=Password!123"

for /f "tokens=1,2,*" %%A in ('
    plink.exe -ssh %SSH_USER%@%SSH_HOST% -pw "%SSH_PASSWORD%" -no-antispoof "wg show all allowed-ips"
') do (
    for %%B in (%%C) do (
        for /f "tokens=1 delims=/" %%D in ("%%B") do (
            echo %%D

            if "%v%"=="%%D" (
                echo Trouve
            ) else (
                echo Non trouve
            )
        )
    )
)

endlocal