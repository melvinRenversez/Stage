echo off
setlocal EnableDelayedExpansion

title BESTTIC - WireGuard Installer
color 0F
mode con: cols=75 lines=42





goto MENU


rem ============================================================
rem LOGO BESTTIC
rem ============================================================

:LOGO
echo.
echo  ================================================================
echo.
echo                ____  _____ ____ _____ _____ ___  ____
echo               ^| __ )^| ____/ ___^|_   _^|_   _^|_ _^|/ ___\
echo               ^|  _ \^|  _^| \___ \ ^| ^|   ^| ^|  ^| ^|^/ /
echo               ^| ^|_) ^| ^|___ ___) ^|^| ^|   ^| ^|  ^| ^|^\ \___
echo               ^|____/^|_____^|_____/^|_^|   ^|_^| ^|___^|\___/
echo.         
echo                          WIREGUARD INSTALLER
echo.
echo  ================================================================
echo.
exit /b


rem ============================================================
rem SMALL LINE
rem ============================================================

:LINE
echo  ----------------------------------------------------------------
exit /b


rem ============================================================
rem TIMEOUT
rem ============================================================


rem ============================================================
rem VERIFY IP
rem ============================================================


:VERIFY_IP
setlocal EnableDelayedExpansion

set "IP=%~1"

echo(!IP!| findstr /r /x "[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul
if errorlevel 1 (
    endlocal
    exit /b 1
)

for /f "tokens=1-4 delims=." %%a in ("!IP!") do (
    for %%v in (%%a %%b %%c %%d) do (
        set "OCTET=%%v"

        if not defined OCTET (
            endlocal
            exit /b 1
        )

        set /a VALUE=10!OCTET! %% 1000 2>nul

        if !VALUE! GTR 255 (
            endlocal
            exit /b 1
        )
    )
)

endlocal
exit /b 0







:MENU
cls
call :LOGO

echo.
echo   Bienvenue dans l'assistant d'installation BESTTIC.
echo.
echo   Cet assistant vous guidera dans la configuration et
echo   l'installation automatique de WIREGUARD sur vos deux routeurs.
echo.
echo   ETAPES DE L'INSTALLATION :
echo.
echo      [01] Verification du fichier .env
echo      [02] Configuration de l'ip du routeur
echo      [03] Configuration du nom du routeur
echo      [04] Configuration de la description du routeur
echo      [05] Confirmation des donnees du routeur
echo      [04] ...
echo      [05] ...
echo.
call :LINE
echo.
echo   Appuyez sur ENTREE pour commencer l'installation.
pause >nul





:PAGE01
cls 
call :LOGO

echo  [01 / 05]  VERIFICATION DU FICHIER .ENV
call :LINE
echo.
echo   Veuillez prendre connaissance des informations suivantes :
echo.
echo        Fichier .env correct       : Y
echo        Fichier .env incorrect     : N
echo.
echo   Si le fichier .env est invalide, vous serez automatiquement
echo   redirige vers le menu principal.
echo.
echo   Vous pourrez alors modifier les parametres du fichier .env
echo   directement depuis le menu principal.
echo.

for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env") do (
    set "%%A=%%B"
)

call :LINE
echo.
echo   PARAMETRES DE CONFIGURATION :
echo.
echo     SERVER_IP           :  %SERVER_IP%
echo     SERVER_PORT         :  %SERVER_PORT%
echo     ROUTE_ALLOWED_IPS   :  %ROUTE_ALLOWED_IPS%
echo     KEEPALIVE           :  %KEEPALIVE%
echo     LIST_ALLOWED_IPS    :  %LIST_ALLOWED_IPS%
echo     SERVER_PUBLIC_KEY   :  %SERVER_PUBLIC_KEY%
echo     CLIENT_GROUP_NAME   :  %CLIENT_GROUP_NAME%
echo.
call :LINE

goto :PAGE01_CHOICE


:PAGE01_CHOICE
set "VALID_ENV="
set /p "VALID_ENV=Votre validation [Y/N] : "

if /i "%VALID_ENV%"=="Y" (
    goto PAGE02
)else (
    echo  [!] Configuration refusee.
    timeout /t 2 >nul
    goto :MENU
)



:PAGE02
cls
call :LOGO

echo  [02 / 05]  CONFIGURATION DE L'ADRESSE IP DU ROUTEUR

call :LINE
echo.
echo   Veuillez indiquer l'adresse IP de votre routeur.
echo.
echo   - Appuyez sur ENTREE pour utiliser l'adresse par defaut : 192.168.1.1.
echo   - Saisissez une autre adresse IP si necessaire.
echo.
call :LINE
echo.

set "ROUTER_IP="
set /p "ROUTER_IP=Adresse IP [192.168.1.1] : "

if not defined ROUTER_IP set "ROUTER_IP=192.168.1.1"

call :VERIFY_IP "%ROUTER_IP%"

if errorlevel 1 (
    echo.
    echo   [ERREUR] Adresse IP invalide.
    echo   Veuillez saisir une adresse IPv4 valide.
    echo.
    timeout /t 2 >nul
    goto PAGE02
)

goto :PAGE03




:PAGE03
cls
call :LOGO

echo  [03 / 05]  CONFIGURATION DU NOM DU ROUTEUR

call :LINE
echo.
echo   Veuillez indiquer le nom de votre routeur.
echo.
echo   Le nom du routeur ne doit pas depasser 8 caracteres.
echo.
call :LINE
echo.

set "ROUTER_NAME="
set /p "ROUTER_NAME=Nom : "








pause







































































































































goto :MENU
