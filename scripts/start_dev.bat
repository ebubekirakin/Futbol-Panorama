@echo off
title Futbol Panorama Geliştirici Ortamı

echo ==========================================
echo Futbol Panorama Geliştirici Ortamı
echo ==========================================
echo.

echo [1/2] Arka plan hizmetleri (Backend API) baslatiliyor...
:: Backend'i yeni ve bagimsiz bir terminal penceresinde calistir
start "Futbol Panorama - Backend API" cmd /c "cd backend && npm run start:dev"

echo [2/2] Mobil uygulama (Flutter) baslatiliyor...
echo Lutfen bekleyin...
echo.

:: Bulunulan terminalde flutter uygulamasini calistir
cd mobile_app
flutter run
