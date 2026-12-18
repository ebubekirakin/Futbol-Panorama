@echo off
title Futbol Panorama Web Geliştirici Ortamı

echo ==========================================
echo Futbol Panorama Web Geliştirici Ortamı
echo ==========================================
echo.

echo [1/2] Arka plan hizmetleri (Backend API) baslatiliyor...
:: Backend'i yeni ve bagimsiz bir terminal penceresinde calistir
start "Futbol Panorama - Backend API" cmd /c "cd backend && npm run start:dev"

echo [2/2] Web uygulamasi (React) baslatiliyor...
echo Lutfen bekleyin...
echo.

:: Bulunulan terminalde web uygulamasini calistir
cd web_app
npm run dev
