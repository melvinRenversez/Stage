
@echo off
setlocal EnableDelayedExpansion

title BESTTIC - WireGuard Installer
color 0F
mode con: cols=75 lines=42

set "CONFIG="
set "ROUTER_IP="
set "TEMP_SCRIPT=%TEMP%\besttic_remote.sh"

goto ACCUEIL


rem ============================================================
rem LOGO BESTTIC
rem ============================================================

:LOGO
echo.
echo  ================================================================
echo.
echo       ____  _____ ____ _____ _____ ___  ____
echo      ^| __ )^| ____/ ___^|_   _^|_   _^|_ _^|/ ___\
echo      ^|  _ \^|  _^| \___ \ ^| ^|   ^| ^|  ^| ^|^/ /
echo      ^| ^|_) ^| ^|___ ___) ^|^| ^|   ^| ^|  ^| ^|^\ \___
echo      ^|____/^|_____^|_____/^|_^|   ^|_^| ^|___^|\___/
echo.
echo                 WIREGUARD INSTALLER
echo.
echo  ================================================================
echo.
exit /b


rem ============================================================
rem PAGE D'ACCUEIL
rem ============================================================

:ACCUEIL
cls
call :LOGO

echo   Bienvenue dans l'assistant d'installation BESTTIC.
echo.
echo   Cet assistant va configurer automatiquement votre
echo   interface WireGuard sur votre routeur.
echo.
echo   ETAPES :
echo.
echo     [01] Selection du fichier de configuration
echo     [02] Configuration de la connexion au routeur
echo     [03] Lecture des parametres WireGuard
echo     [04] Generation de la cle publique
echo     [05] Installation via SSH
echo.
echo  ----------------------------------------------------------------
echo.
echo   Appuyez sur ENTREE pour commencer.
pause >nul

goto PAGE01


rem ============================================================
rem PAGE 01 - FICHIER
rem ============================================================

:PAGE01
cls
call :LOGO

echo  [01 / 05]  SELECTION DU FICHIER
echo  ----------------------------------------------------------------
echo.
echo   Indiquez le nom de votre fichier de configuration WireGuard.
echo.
echo   Exemple : conf.conf
echo.
echo   ASTUCE :
echo   - Appuyez sur TAB pour completer un nom de fichier
echo     (si la completion CMD est activee).
echo   - Appuyez sur ENTREE pour utiliser conf.conf par defaut.
echo   - Vous pouvez aussi saisir le nom de votre propre fichier.
echo.
echo  ----------------------------------------------------------------
echo.

set /p "CONFIG=  Fichier de configuration [conf.conf] : "

if not defined CONFIG set "CONFIG=conf.conf"

if not exist "%CONFIG%" (
    if not exist "%~dp0%CONFIG%" (
        echo.
        echo  [ERREUR] Fichier introuvable : %CONFIG%
        echo.
        echo  Verifiez le nom et son emplacement.
        echo.
        pause
        goto PAGE01
    )
    set "CONFIG=%~dp0%CONFIG%"
)

echo.
echo  [OK] Fichier selectionne : %CONFIG%
echo.
echo  Appuyez sur ENTREE pour continuer.
pause >nul

goto PAGE02


rem ============================================================
rem PAGE 02 - ROUTEUR
rem ============================================================

:PAGE02
cls
call :LOGO

echo  [02 / 05]  CONNEXION AU ROUTEUR
echo  ----------------------------------------------------------------
echo.
echo   Indiquez l'adresse IP de votre routeur.
echo.
echo   - Appuyez sur ENTREE pour utiliser 192.168.1.1 par defaut.
echo   - Saisissez une autre adresse IP si necessaire.
echo.
echo  ----------------------------------------------------------------
echo.

set /p "ROUTER_IP=  Adresse IP [192.168.1.1] : "

if not defined ROUTER_IP set "ROUTER_IP=192.168.1.1"

echo.
echo  [OK] Routeur selectionne : !ROUTER_IP!
echo.
echo  Appuyez sur ENTREE pour continuer.
pause >nul

goto PAGE03


rem ============================================================
rem PAGE 03 - LECTURE CONFIGURATION
rem ============================================================

:PAGE03
cls
call :LOGO

echo  [03 / 05]  LECTURE DE LA CONFIGURATION
echo  ----------------------------------------------------------------
echo.
echo   Analyse du fichier WireGuard...
echo.

for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%CONFIG%") do (
    set "key=%%A"
    set "value=%%B"
    set "key=!key: =!"

    for /f "tokens=* delims= " %%V in ("!value!") do set "value=%%V"

    if defined key (
        if not "!key:~0,1!"=="[" (
            set "!key!=!value!"
        )
    )
)

if not defined PrivateKey (
    echo.
    echo  [ERREUR] PrivateKey introuvable.
    pause
    exit /b 1
)

if not defined Endpoint (
    echo.
    echo  [ERREUR] Endpoint introuvable.
    pause
    exit /b 1
)

if not defined PublicKey (
    echo.
    echo  [ERREUR] PublicKey du serveur introuvable.
    pause
    exit /b 1
)

for /f "tokens=1,2 delims=:" %%A in ("!Endpoint!") do (
    set "host=%%A"
    set "port=%%B"
)

echo  [OK] Parametres detectes :
echo.
echo       MTU       : !MTU!
echo       DNS       : !DNS!
echo       Endpoint  : !host!:!port!
echo       Addresses : !Address!
echo.
echo  ----------------------------------------------------------------
echo.
echo  Appuyez sur ENTREE pour continuer.
pause >nul

goto PAGE04


rem ============================================================
rem PAGE 04 - CLE PUBLIQUE
rem ============================================================

:PAGE04
cls
call :LOGO

echo  [04 / 05]  GENERATION DE LA CLE PUBLIQUE
echo  ----------------------------------------------------------------
echo.

where wg >nul 2>&1

if errorlevel 1 (
    echo  [ERREUR] WireGuard wg.exe introuvable.
    echo.
    echo  Verifiez son installation et le PATH Windows.
    pause
    exit /b 1
)

echo   Generation de la cle publique...
echo.

for /f "delims=" %%A in ('echo !PrivateKey!^| wg pubkey') do (
    set "PUBLIC_KEY=%%A"
)

if not defined PUBLIC_KEY (
    echo  [ERREUR] Generation de la cle publique impossible.
    pause
    exit /b 1
)

echo  [OK] Cle publique generee.
echo.
echo  ----------------------------------------------------------------
echo.
echo  Appuyez sur ENTREE pour continuer.
pause >nul

goto PAGE05


rem ============================================================
rem PAGE 05 - PREPARATION SSH
rem ============================================================

:PAGE05
cls
call :LOGO

echo  [05 / 05]  PREPARATION DE L'INSTALLATION
echo  ----------------------------------------------------------------
echo.
echo   Generation du script de configuration distant...
echo.

(
echo cat ^<^< EOF ^>^> /etc/config/network
echo config interface 'Besttic'
echo         option proto 'wireguard'
echo         option listen_port '!port!'
echo         option public_key '!PUBLIC_KEY!'
echo         option private_key '!PrivateKey!'
echo         option mtu '!MTU!'
echo         list dns '!DNS!'
for %%A in (!Address!) do (
    echo         list addresses '%%A'
)
echo         option disabled '0'
echo.
echo config wireguard_Besttic 'Server'
echo         option force_tunlink '0'
echo         option tunlink 'any'
echo         option preshared_key '!PresharedKey!'
echo         list allowed_ips '!AllowedIPs!'
echo         option public_key '!PublicKey!'
echo         option endpoint_host '!host!'
echo         option endpoint_port '!port!'
echo         option persistent_keepalive '25'
echo         option route_allowed_ips '1'
echo         option description 'BESTTIC - VPN Server'
echo EOF
echo.
echo uci add firewall zone
echo uci set firewall.@zone[-1].name='wireguard'
echo uci set firewall.@zone[-1].network='Besttic'
echo uci set firewall.@zone[-1].input='ACCEPT'
echo uci set firewall.@zone[-1].output='ACCEPT'
echo uci set firewall.@zone[-1].forward='ACCEPT'
echo uci commit firewall
echo uci commit network
echo /etc/init.d/network reload
) > "%TEMP_SCRIPT%"

if not exist "%TEMP_SCRIPT%" (
    echo  [ERREUR] Impossible de creer le script distant.
    pause
    exit /b 1
)

echo  [OK] Script distant genere.
echo.
echo   Conversion CRLF vers LF...
echo.

powershell -NoProfile -Command "$p='%TEMP_SCRIPT%'; $s=[IO.File]::ReadAllText($p); $s=$s.Replace([string]([char]13+[char]10),[string][char]10); [IO.File]::WriteAllText($p,$s)"

if errorlevel 1 (
    echo  [ERREUR] Conversion des fins de ligne impossible.
    del "%TEMP_SCRIPT%"
    pause
    exit /b 1
)

echo  [OK] Format Unix applique.
echo.

where ssh >nul 2>&1

if errorlevel 1 (
    echo  [ERREUR] Client SSH Windows introuvable.
    del "%TEMP_SCRIPT%"
    pause
    exit /b 1
)

echo  [OK] Client SSH disponible.
echo.
echo  ----------------------------------------------------------------
echo.
echo   RECAPITULATIF
echo.
echo   Fichier       : !CONFIG!
echo   Routeur       : !ROUTER_IP!
echo   Interface     : Besttic
echo   Endpoint      : !host!:!port!
echo.
echo  ----------------------------------------------------------------
echo.
echo   Appuyez sur ENTREE pour lancer l'installation SSH.
pause >nul

goto CONNEXION


rem ============================================================
rem CONNEXION SSH
rem ============================================================

:CONNEXION
cls
call :LOGO

echo  CONNEXION AU ROUTEUR
echo.
echo   Routeur : !ROUTER_IP!
echo.
echo   Si c'est votre premiere connexion, verifiez l'empreinte
echo   SSH du routeur avant de l'accepter.
echo.
echo   Saisissez le mot de passe root si demande.
echo.
echo  ----------------------------------------------------------------
echo.

ssh root@!ROUTER_IP! "sh -s" < "%TEMP_SCRIPT%"

set "SSH_RESULT=!errorlevel!"

del "%TEMP_SCRIPT%" >nul 2>&1

if not "!SSH_RESULT!"=="0" (
    goto ERREUR
)

goto FIN


rem ============================================================
rem PAGE ERREUR
rem ============================================================

:ERREUR
cls
call :LOGO

echo  [ERREUR INSTALLATION]
echo.
echo   La connexion SSH ou l'execution du script a echoue.
echo.
echo   Verifiez :
echo     - L'adresse IP du routeur.
echo     - La connexion reseau.
echo     - Le mot de passe SSH.
echo     - Les erreurs affichees par le routeur.
echo.
pause
exit /b 1


rem ============================================================
rem PAGE FINALE
rem ============================================================

:FIN
cls
call :LOGO

echo.
echo                  INSTALLATION TERMINEE
echo.
echo  ----------------------------------------------------------------
echo.
echo   [OK] Configuration envoyee au routeur.
echo   [OK] Commandes d'application executees.
echo.
echo   Votre configuration WireGuard a ete appliquee.
echo.
echo.

pause
exit /b 0
