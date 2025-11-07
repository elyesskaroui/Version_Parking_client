@echo off
echo ========================================
echo    TEST GPS REEL SUR TELEPHONE
echo ========================================
echo.
echo ETAPES :
echo.
echo 1. Connectez votre telephone Android via USB
echo 2. Activez le mode developpeur :
echo    - Parametres ^> A propos du telephone
echo    - Appuyez 7 fois sur "Numero de build"
echo 3. Activez le debogage USB :
echo    - Parametres ^> Options developpeur
echo    - Activez "Debogage USB"
echo 4. Autorisez le PC sur votre telephone
echo.
echo ========================================
pause
echo.
echo Recherche des appareils connectes...
echo.
flutter devices
echo.
echo ========================================
echo.
set /p device="Entrez le nom de votre appareil (ou appuyez sur Entree pour auto-detection) : "
echo.
if "%device%"=="" (
    echo Lancement sur l'appareil detecte automatiquement...
    flutter run
) else (
    echo Lancement sur %device%...
    flutter run -d %device%
)
