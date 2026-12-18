@echo off
echo Backend otomatik başlatılıyor...

:: Backend'in çalışıp çalışmadığını kontrol et
curl -s http://localhost:3000/api >nul 2>&1
if %errorlevel% equ 0 (
    echo Backend zaten çalışıyor!
) else (
    echo Backend başlatılıyor...
    start "Backend" /min cmd /c "cd ..\backend && npm run start:dev >nul 2>&1"
    
    :: Backend'in başlaması için bekle
    echo Backend başlaması bekleniyor...
    timeout /t 15 /nobreak >nul
    
    :: Backend'in çalıştığını tekrar kontrol et
    curl -s http://localhost:3000/api >nul 2>&1
    if %errorlevel% equ 0 (
        echo Backend başarıyla başlatıldı!
    ) else (
        echo Backend başlatılamadı! Manuel olarak başlatın.
        pause
        exit /b 1
    )
)

echo Flutter uygulaması başlatılıyor...
flutter run
