@echo off
echo Backend başlatılıyor...
start "Backend" cmd /k "cd backend && npm run start:dev"

echo Backend başlatılıyor, lütfen 10 saniye bekleyin...
timeout /t 10 /nobreak >nul

echo Flutter uygulaması başlatılıyor...
cd mobile_app
flutter run
