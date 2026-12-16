@REM  =============================================================
@REM
@REM  BESTTIC - WireGuard Installer
@REM
@REM  Copyright (c) 2026 Melvin Renversez. All rights reserved.
@REM
@REM  Author      : Melvin Renversez
@REM  Organization: BESTTIC
@REM  Version     : 1.0.0
@REM  Description : Automated WireGuard configuration installer.
@REM
@REM  This software and its associated files are protected by
@REM  copyright law.
@REM
@REM  Unauthorized copying, modification, distribution or
@REM  commercial use of this software, in whole or in part,
@REM  is prohibited without prior written permission.
@REM
@REM  =============================================================

echo off
setlocal EnableDelayedExpansion

title BESTTIC - WireGuard Installer
mode con: cols=75 lines=42
color 07

set "CLIENT_SCRIPT_PATH=./scripts/conf.client.sh"
set "SERVER_SCRIPT_PATH=./scripts/conf.server.sh"

if not exist ".\scripts\" (
    mkdir ".\scripts"
)

goto :MENU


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
echo                       WIREGUARD CONFIGURATOR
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

:TO
timeout /t 2 >nul
exit /b

rem ============================================================
rem VERIFY IP
rem ============================================================


:VERIFY_IP
powershell -NoProfile -Command "try { $ip = [System.Net.IPAddress]::Parse('%~1'); if ($ip.AddressFamily -eq 'InterNetwork' -and $ip.ToString() -eq '%~1') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
exit /b %errorlevel%



rem ============================================================
rem VERIFY LENGTH
rem ============================================================

:VERIFY_LENGTH
setlocal EnableDelayedExpansion

set "TEXT=%~1"
set "MIN=%~2"
set "MAX=%~3"

set /a LENGTH=0

:COUNT_LENGTH
if not "!TEXT!"=="" (
    set "TEXT=!TEXT:~1!"
    set /a LENGTH+=1
    goto COUNT_LENGTH
)

if !LENGTH! LSS !MIN! (
    endlocal
    exit /b 1
)

if !LENGTH! GTR !MAX! (
    endlocal
    exit /b 1
)

endlocal
exit /b 0



rem ============================================================
rem VERIFY IP IN SUBNET
rem ============================================================

:IP_IN_SUBNET
setlocal

set "CHECK_IP=%~1"
set "CHECK_NETWORK=%~2"

powershell -NoProfile -Command ^
 "$ErrorActionPreference='Stop';" ^
 "try {" ^
 "  $ip=[Net.IPAddress]::Parse($env:CHECK_IP);" ^
 "  $parts=$env:CHECK_NETWORK -split '/';" ^
 "  $net=[Net.IPAddress]::Parse($parts[0]);" ^
 "  $prefix=[int]$parts[1];" ^
 "  if ($ip.AddressFamily -ne 'InterNetwork' -or $net.AddressFamily -ne 'InterNetwork' -or $prefix -lt 0 -or $prefix -gt 32) { exit 2 };" ^
 "  $a=$ip.GetAddressBytes(); $b=$net.GetAddressBytes();" ^
 "  for ($i=0; $i -lt 4; $i++) {" ^
 "    $bits=[Math]::Min(8,[Math]::Max(0,$prefix-(8*$i)));" ^
 "    if ($bits -gt 0) {" ^
 "      $mask=(255 -shl (8-$bits)) -band 255;" ^
 "      if (($a[$i] -band $mask) -ne ($b[$i] -band $mask)) { exit 1 };" ^
 "    }" ^
 "  };" ^
 "  exit 0;" ^
 "} catch { exit 2 }"

set "RESULT=%ERRORLEVEL%"

endlocal & exit /b %RESULT%

@REM  =============================================================
@REM                            MENU
@REM  =============================================================


:MENU
cls
call :LOGO

echo.
echo   Bienvenue dans l'assistant d'installation BESTTIC.
echo.
echo   Cet assistant vous accompagnera tout au long du processus
echo   de configuration et de deploiement automatique de WIREGUARD
echo   sur vos routeurs.
echo.
call :LINE
echo.
echo   ATTENTION :
echo.
echo   Pour utiliser le script de configuration, vous devez etre
echo   connecte au reseau local du routeur que vous souhaitez
echo   configurer et disposer d'une connexion WireGuard
echo   au reseau ADMIN.
echo.
call :LINE
echo.
echo   ETAPES DE L'INSTALLATION :
echo.
echo      [01] Verification du fichier .env
echo      [02] Configuration de l'adresse IP locale du routeur
echo      [03] Configuration de l'adresse IP WireGuard du routeur
echo      [04] Definition du nom du routeur
echo      [05] Definition de la description du routeur
echo      [06] Verification et confirmation des parametres du routeur
echo      [06.5] Creation des regles S-D NAT
echo      [07] Generation des clefs WireGuard du client
echo      [08] Generation d'une clef prepartagee
echo      [09] Configuration du script client (.sh)
echo      [10] Configuration du script serveur (.sh)
echo      [11] Envoi de la configuration client
echo      [12] Envoi de la configuration serveur
@REM  echo      [13] Test ping
echo.
call :LINE
echo.
echo   Appuyez sur ENTREE pour demarrer le processus d'installation.
pause >nul
goto :PAGE01


@REM  =============================================================
@REM                           END MENU
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 01
@REM  =============================================================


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
echo     SERVER_WG_IP        :  %SERVER_WG_IP%
echo     ROUTE_ALLOWED_IPS   :  %ROUTE_ALLOWED_IPS%
echo     KEEPALIVE           :  %KEEPALIVE%
echo     LIST_ALLOWED_IPS    :  %LIST_ALLOWED_IPS%
echo     SERVER_PUBLIC_KEY   :  %SERVER_PUBLIC_KEY%
echo     CLIENT_GROUP_NAME   :  %CLIENT_GROUP_NAME%
echo     SERVER_SSH_IP       :  %SERVER_SSH_IP%
echo.
call :LINE
echo.

set "VALID_ENV="
set /p "VALID_ENV=Votre validation [Y/N] : "

if /i "%VALID_ENV%"=="Y" (
    goto :PAGE02
)else (
    echo  [!] Configuration refusee.
    call :TO
    goto :MENU
)


@REM  =============================================================
@REM                         END PAGE 01
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 02
@REM  =============================================================


:PAGE02
cls
call :LOGO

echo  [02 / 05]  CONFIGURATION DE L'ADRESSE IP LOCALE DU ROUTEUR

call :LINE
echo.
echo   Veuillez renseigner l'adresse IP locale de votre routeur.
echo.
echo   - Appuyez sur ENTREE pour conserver l'adresse par defaut :
echo         192.168.1.1.
echo   - Saisissez une autre adresse IP si necessaire.
echo.
call :LINE
echo.

set "ROUTER_LOCAL_IP="
set /p "ROUTER_LOCAL_IP=Adresse IP locale [192.168.1.1] : "

if not defined ROUTER_LOCAL_IP set "ROUTER_LOCAL_IP=192.168.1.1"

call :VERIFY_IP "%ROUTER_LOCAL_IP%"

if errorlevel 1 (
    echo.
    echo   [ERREUR] Adresse IP invalide.
    echo   Veuillez saisir une adresse IPv4 valide.
    echo.
    call :TO
    goto PAGE02
)

goto :PAGE03


@REM  =============================================================
@REM                         END PAGE 02
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 03
@REM  =============================================================

:PAGE03
cls
call :LOGO

echo  [03 / 12]  CONFIGURATION DE L'ADRESSE IP WIREGUARD DU ROUTEUR

call :LINE
echo.
echo   Veuillez renseigner l'adresse IP WireGuard de votre routeur.
echo.
echo    - Indiquez l'adresse IP qui sera attribuee a votre machine
echo      sur le reseau WireGuard : %LIST_ALLOWED_IPS%.
echo.
call :LINE
echo.

set "ROUTER_WG_IP="
set /p "ROUTER_WG_IP=Adresse IP WireGuard [%LIST_ALLOWED_IPS%] : "

set "CONFIRM_WG_IP=N"

call :VERIFY_IP "%ROUTER_WG_IP%"

if errorlevel 1 (
    echo.
    call :LINE
    echo.
    echo   [ERREUR] Adresse IP invalide.
    echo   Veuillez saisir une adresse IPv4 valide.
    echo.
    call :LINE
    echo.
    call :TO
    goto :PAGE03
)


call :IP_IN_SUBNET "%ROUTER_WG_IP%" "%LIST_ALLOWED_IPS%"

set "IP_CHECK_RESULT=%errorlevel%"

if "%IP_CHECK_RESULT%"=="1" (
    echo.
    call :LINE
    echo.
    echo   [AVERTISSEMENT] L'adresse IP saisie ne fait pas partie
    echo   du sous-reseau autorise : %LIST_ALLOWED_IPS%.
    echo.
    echo   Souhaitez-vous conserver cette adresse IP ?
    echo   Adresse saisie : %ROUTER_WG_IP%
    echo.
    echo   En choisissant N, vous pourrez saisir une autre adresse.
    echo.
    call :LINE
    echo.
    set /p "CONFIRM_WG_IP=Continuer [Y/N] : "
)else (
    set "CONFIRM_WG_IP=Y"
)


@REM  set /p "VERIFY_EXIST= Voulez vous verifiez si l'ip nest pas deja utilse [Y/N] :"


@REM  echo TEMP = "%TEMP%"
@REM  if exist "%TEMP%\" (
@REM      echo Dossier TEMP trouve
@REM  ) else (
@REM      echo Dossier TEMP introuvable
@REM  )

@REM  if /i "%VERIFY_EXIST%"=="N" (
@REM      goto :JUMP
@REM  ) else (


@REM      ssh root@10.200.0.1 "wg show WG_CLI allowed-ips" > ./scripts/wg_allowed_ips.txt


@REM      for /f "tokens=1,2,*" %%A in ("./scripts/wg_allowed_ips.txt") do (
@REM          for %%B in (%%C) do (
@REM              for /f "tokens=1 delims=/" %%D in ("%%B") do (
@REM                  echo %%D

@REM                  if "%v%"=="%%D" (
@REM                      echo Trouve
@REM                  ) else (
@REM                      echo Non trouve
@REM                  )
@REM              )
@REM          )
@REM      )

@REM  )

@REM  pause

@REM  @REM  :JUMP

if /i "%CONFIRM_WG_IP%"=="Y" (
    goto :PAGE04
)else (
    echo  [!] Adresse IP WireGuard refusee.
    call :TO
    goto :PAGE03
)

@REM  =============================================================
@REM                         END PAGE 03
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 04
@REM  =============================================================

:PAGE04
cls
call :LOGO

echo  [04 / 12]  CONFIGURATION DU NOM DU ROUTEUR

call :LINE
echo.
echo   Veuillez renseigner le nom de votre routeur.
echo.
echo   Ce nom doit contenir entre 1 et 8 caracteres.
echo   Les espaces seuls ne sont pas autorises.
echo.
call :LINE
echo.

set "ROUTER_NAME="
set /p "ROUTER_NAME=Nom du routeur : "

REM Verification du contenu de la saisie
if not defined ROUTER_NAME (
    echo.
    echo   [ERREUR] Le nom du routeur ne peut pas etre vide.
    echo.
    call :TO
    goto :PAGE04
)

if "%ROUTER_NAME: =%"=="" (
    echo.
    echo   [ERREUR] Le nom du routeur doit contenir au moins un caractere.
    echo.
    call :TO
    goto :PAGE04
)

REM Verification de la longueur
call :VERIFY_LENGTH "%ROUTER_NAME%" 1 8

if errorlevel 1 (
    echo.
    echo   [ERREUR] Le nom doit contenir entre 1 et 8 caracteres.
    echo.
    call :TO
    goto :PAGE04
)

goto :PAGE05


@REM  =============================================================
@REM                         END PAGE 04
@REM  =============================================================

@REM  =============================================================
@REM                          PAGE 05
@REM  =============================================================

:PAGE05
cls
call :LOGO

echo  [05 / 12]  CONFIGURATION DE LA DESCRIPTION DU ROUTEUR

call :LINE
echo.
echo   Veuillez saisir une description pour votre routeur.
echo.
echo   Ce champ est facultatif et peut etre laisse vide.
echo.
call :LINE
echo.

set "ROUTER_DESCRIPTION="
set /p "ROUTER_DESCRIPTION=Description : "

goto :PAGE06



@REM  =============================================================
@REM                         END PAGE 05
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 06
@REM  =============================================================


:PAGE06
cls
call :LOGO


echo  [06 / 12]  Confirmation des donnees du routeur

call :LINE
echo.
echo   Veuillez verifier les informations de configuration ci-dessous :
echo.
echo        Configuration valide       : Y
echo        Configuration invalide      : N
echo.
echo   Si les parametres de votre routeur sont incorrects,
echo   appuyez sur N pour annuler et reprendre la configuration.
echo.
echo   Si les informations sont correctes, appuyez sur Y
echo   pour confirmer et poursuivre l'installation.
echo.

call :LINE
echo.
echo   CONFIGURATION DE VOTRE ROUTEUR :
echo.
echo     ROUTER_LOCAL_IP              :  %ROUTER_LOCAL_IP%
echo     ROUTER_WG_IP                 :  %ROUTER_WG_IP%
echo     ROUTER_NAME                  :  %ROUTER_NAME%
echo     ROUTER_DESCRIPTION           :  %ROUTER_DESCRIPTION%
echo.
call :LINE

set "VALID_CONF="
set /p "VALID_CONF=Votre validation [Y/N] : "

if /i "%VALID_CONF%"=="Y" (
    goto :PAGE07
) else (
    echo  [!] Configuration refusee.
    call :TO
    goto :PAGE02
)

@REM  =============================================================
@REM                         END PAGE 06
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 07
@REM  =============================================================



:PAGE07
cls 
call :LOGO

echo  [07 / 12]  GENERATION DES CLEF WIREGUARD DU CLIENT
call :LINE
echo.



echo   Generation de la cle privee du client...

set "WG_PRIVATE_TMP=%TEMP%\wg_client_private.tmp"
set "WG_PUBLIC_TMP=%TEMP%\wg_client_public.tmp"

type nul > "%WG_PRIVATE_TMP%"
icacls "%WG_PRIVATE_TMP%" /inheritance:r /grant:r "%USERNAME%:(F)" >nul 2>&1

wg genkey > "%WG_PRIVATE_TMP%" 2>nul

if errorlevel 1 (
    echo   [ERREUR] Impossible de generer la cle privee.
    call :TO
    goto :MENU
)

set /p "CLIENT_PRIVATE_KEY="<"%WG_PRIVATE_TMP%"
echo   [OK] Cle privee generee avec succes.
echo.



echo   Generation de la cle publique du client...

wg pubkey < "%WG_PRIVATE_TMP%" > "%WG_PUBLIC_TMP%"

if errorlevel 1 (
    echo   [ERREUR] Impossible de generer la cle publique.
    del "%WG_PRIVATE_TMP%" 2>nul
    del "%WG_PUBLIC_TMP%" 2>nul
    call :TO
    goto :MENU
)

set /p "CLIENT_PUBLIC_KEY="<"%WG_PUBLIC_TMP%"
echo   [OK] Cle publique generee avec succes.
echo.

del "%WG_PRIVATE_TMP%" 2>nul
del "%WG_PUBLIC_TMP%" 2>nul


call :LINE
echo.
echo   Generation des cles terminee avec succes.
echo.
echo     CLE PRIVEE   :  %CLIENT_PRIVATE_KEY%
echo     CLE PUBLIQUE :  %CLIENT_PUBLIC_KEY%
echo.
call :LINE

echo.
echo   [OK] Clef generer
call :TO
goto :PAGE08


@REM  =============================================================
@REM                         END PAGE 07
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 08
@REM  =============================================================
:PAGE08
cls
call :LOGO

echo  [07 / 12]  GENERATION DE LA CLEF PARTAGEE
call :LINE

echo   Generation de la cle partagee...

set "WG_PRESHARED_KEY_TEMP=%TEMP%\wg_client_private.tmp"

wg genpsk > "%WG_PRESHARED_KEY_TEMP%"

if errorlevel 1 (
    echo.
    echo   ERREUR : Impossible de generer la cle partagee.
    pause
    exit /b 1
)



call :LINE
set /p "WG_PRESHARED_KEY="<"%WG_PRESHARED_KEY_TEMP%"

del "%WG_PRESHARED_KEY_TEMP%" 2>nul

echo.
echo   Cle partagee generee avec succes.
echo.
echo   %WG_PRESHARED_KEY%
echo.
call :LINE

call :TO

@REM  goto :PAGE09
goto :DEV

@REM  =============================================================
@REM                         END PAGE 08
@REM  =============================================================


:DEV
cls
echo %LAN_WG_IP%




set "ipID="
for /f "tokens=4 delims=." %%a in ("%ROUTER_WG_IP%") do set "ipID=%%a"

set "LAN_WG_IP_FORMATED=%LAN_WG_IP%"
set "LAN_WG_IP_FORMATED=!LAN_WG_IP_FORMATED:x=%ipID%!"

echo !LAN_WG_IP_FORMATED!

set "ROUTER_LAN_IP=%ROUTER_LOCAL_IP%"
for /f "tokens=1-3 delims=." %%a in ("!ROUTER_LAN_IP!") do (
    set "ROUTER_LAN_IP_FORMATED=%%a.%%b.%%c.0"
)
echo !ROUTER_LAN_IP_FORMATED!



goto :PAGE09



@REM  =============================================================
@REM                          PAGE 09
@REM  =============================================================

:PAGE09
cls
call :LOGO

echo  [09 / 12]  GENERATION DU SCRIPT DE CONFIGURATION CLIENT

call :LINE
echo.
echo  Generation du fichier de configuration WireGuard du client.
echo.
echo  Le fichier suivant sera genere avec les parametres reseau
echo  et les informations de connexion definis precedemment.
@REM  echo.
@REM  echo  CONTENU DU FICHIER :
@REM  echo.

(
echo cat ^<^< EOF ^>^> /etc/config/network
echo config interface 'BESTTIC'
echo         option public_key '%CLIENT_PUBLIC_KEY%'
echo         option private_key '%CLIENT_PRIVATE_KEY%'
echo         option listen_port '%SERVER_PORT%'
echo         option proto 'wireguard'
echo         list addresses '%ROUTER_WG_IP%/24'
echo         option disabled '0'
echo.
echo config wireguard_BESTTIC 'Server'
echo         option endpoint_host '%SERVER_IP%'
echo         option endpoint_port '%SERVER_PORT%'
echo         option public_key '%SERVER_PUBLIC_KEY%'
echo         option route_allowed_ips '%ROUTE_ALLOWED_IPS%'
echo         option persistent_keepalive '%KEEPALIVE%'
echo         list allowed_ips '%SERVER_WG_IP%'
echo         option description 'BESTTIC - WIREGUARD SERVER'
echo         option tunlink 'any'
echo         option force_tunlink '0'
echo         option preshared_key '%WG_PRESHARED_KEY%'
echo EOF

echo uci add firewall zone
echo uci set firewall.@zone[-1].name='wireguard'
echo uci set firewall.@zone[-1].network='BESTTIC'
echo uci set firewall.@zone[-1].input='ACCEPT'
echo uci set firewall.@zone[-1].output='ACCEPT'
echo uci set firewall.@zone[-1].forward='REJECT'

echo uci set firewall.@zone[0].masq='1'

echo uci commit firewall

echo uci commit network
echo /etc/init.d/network reload
echo ifdown BESTTIC
echo ifup BESTTIC

echo opkg update
echo opkg install iptables-mod-nat-extra kmod-ipt-nat
echo modprobe xt_NETMAP

echo cat ^>^> /etc/firewall.user ^<^< 'EOF'
echo.
echo # BESTTIC - WireGuard NETMAP
echo iptables -t nat -A prerouting_wireguard_rule -d %LAN_WG_IP_FORMATED%/24 -j NETMAP --to %ROUTER_LAN_IP_FORMATED%/24
echo iptables -t nat -A postrouting_wireguard_rule -s %ROUTER_LAN_IP_FORMATED%/24 -j NETMAP --to %LAN_WG_IP_FORMATED%/24
echo EOF

echo /etc/init.d/firewall restart
) > %CLIENT_SCRIPT_PATH%

@REM  type local.sh

echo.
call :LINE

echo.
echo   Conversion CRLF vers LF...
echo.

powershell -NoProfile -Command "$p='%CLIENT_SCRIPT_PATH%'; $s=[IO.File]::ReadAllText($p); $s=$s.Replace([string]([char]13+[char]10),[string][char]10); [IO.File]::WriteAllText($p,$s)"

if errorlevel 1 (
    echo  [ERREUR] Conversion des fins de ligne impossible.
    del "%TEMP_SCRIPT%"
    pause
    exit /b 1
)

echo   [OK] Format Unix applique.
echo.
call :LINE

echo.
echo   [OK] Fichier generer
call :TO
goto :PAGE10
@REM  goto :DEV

@REM  =============================================================
@REM                         END PAGE 09
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 10
@REM  =============================================================


:PAGE10
cls
call :LOGO


echo  [10 / 12]  GENERATION DU SCRIPT DE CONFIGURATION SERVEUR




call :LINE
echo.
echo  Generation du fichier de configuration WireGuard du client.
echo.
echo  Le fichier suivant sera genere avec les parametres reseau
echo  et les informations de connexion definis precedemment.
@REM  echo.
@REM  echo  CONTENU DU FICHIER :
@REM  echo.

(
echo cat ^<^< EOF ^>^> /etc/config/network
echo config wireguard_%CLIENT_GROUP_NAME% '%ROUTER_NAME%'
echo         option public_key '%CLIENT_PUBLIC_KEY%'
echo         list allowed_ips '%ROUTER_WG_IP%/32'
echo         list allowed_ips '%LAN_WG_IP_FORMATED%/24'
echo         option description '%ROUTER_DESCRIPTION%'
echo         option route_allowed_ips '1'
echo         option force_tunlink '0'
echo         option tunlink 'any'
echo         option preshared_key '%WG_PRESHARED_KEY%'
echo EOF
echo uci commit network
echo /etc/init.d/network reload
echo ifdown %CLIENT_GROUP_NAME%
echo ifup %CLIENT_GROUP_NAME%
) > %SERVER_SCRIPT_PATH%

@REM  type local.sh

echo.
call :LINE

echo.
echo   Conversion CRLF vers LF...
echo.

powershell -NoProfile -Command "$p='%SERVER_SCRIPT_PATH%'; $s=[IO.File]::ReadAllText($p); $s=$s.Replace([string]([char]13+[char]10),[string][char]10); [IO.File]::WriteAllText($p,$s)"

if errorlevel 1 (
    echo  [ERREUR] Conversion des fins de ligne impossible.
    del "%TEMP_SCRIPT%"
    pause
    exit /b 1
)

echo   [OK] Format Unix applique.
echo.
call :LINE

echo.
echo   [OK] Fichier generer
call :TO
goto :PAGE11


@REM  =============================================================
@REM                         END PAGE 10
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 11
@REM  =============================================================
:PAGE11
cls
call :LOGO


echo  [11 / 12]  ENVOI DE LA CONFIGURATION CLIENT

call :LINE
echo.
echo  La configuration client sera transmis au client via SSH.
echo.
echo  Pour effectuer cette operation, veuillez saisir le mot de passe
echo  root de votre client ci-dessous.
echo.
call :LINE
echo.
ssh root@%ROUTER_LOCAL_IP% "sh -s" < ".\scripts\conf.client.sh" > nul 2>&1

if errorlevel 1 (
    echo.
    echo  [ERREUR] Echec de la connexion SSH.
    echo  Verifiez le mot de passe root et la connexion au routeur.
    echo.
    pause
    goto :PAGE11
) else (
    echo.
    echo  [OK] Configuration client envoyee avec succes.
    echo.
    goto :PAGE12
)

@REM  =============================================================
@REM                         END PAGE 11
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE 12
@REM  =============================================================
:PAGE12
cls
call :LOGO


echo  [12 / 12]  ENVOI DE LA CONFIGURATION SERVER

call :LINE
echo.
echo  La configuration server sera transmis au client via SSH.
echo.
echo  Pour effectuer cette operation, veuillez saisir le mot de passe
echo  root de votre server ci-dessous.
echo.
call :LINE
echo.
ssh root@%SERVER_SSH_IP% "sh -s" < ".\scripts\conf.server.sh" > nul 2>&1

if errorlevel 1 (
    echo.
    echo  [ERREUR] Echec de la connexion SSH.
    echo  Verifiez le mot de passe root et la connexion au routeur.
    echo.
    pause
    goto :PAGE12
) else (
    echo.
    echo  [OK] Configuration server envoyee avec succes.
    echo.
    call :TO
    goto :FINAL
)

@REM  =============================================================
@REM                         END PAGE 12
@REM  =============================================================


@REM  =============================================================
@REM                          PAGE FINAL
@REM  =============================================================
:FINAL
cls
call :LOGO

echo  [** / **]  INSTALLATION TERMINEE

call :LINE
echo.
echo       La configuration BESTTIC a ete installee avec succes.
echo.
echo       Les fichiers de configuration ont ete transmis
echo       et appliques sur votre routeur.
echo.
call :LINE
echo.
echo       [OK] Configuration WireGuard generee.
echo       [OK] Configuration client envoyee.
echo       [OK] Installation terminee.
echo.
call :LINE
echo.
echo       Merci d'avoir utilise BESTTIC.
call :LOGO
pause

exit /b 0

@REM  =============================================================
@REM                         END PAGE FINAL
@REM  =============================================================

color 0F