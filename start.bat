@echo off
echo ==========================================
echo Futbol Panorama - Baslatiliyor...
echo ==========================================

:: Backend kontrol ve baslatma
echo [1/2] Backend kontrol ediliyor...
curl -s http://localhost:3000/api >nul 2>&1
if %errorlevel% equ 0 (
    echo [+] Backend zaten calisiyor.
) else (
    echo [!] Backend baslatiliyor...
    start "Futbol Panorama Backend" /min cmd /c "cd backend && npm run start:dev"
    echo [.] Backend'in hazir olmasi bekleniyor (15 sn)...
    timeout /t 15 /nobreak >nul
)

:: Flutter baslatma
echo [2/2] Flutter uygulamasi baslatiliyor...
cd mobile_app
flutter run
