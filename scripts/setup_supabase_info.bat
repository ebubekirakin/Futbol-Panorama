@echo off
echo Supabase Bilgileri Kurulum Yardımcısı
echo =====================================
echo.
echo Bu script size mevcut Supabase bilgilerinizi mobil uygulama için
echo güvenli şekilde kurmanıza yardımcı olacaktır.
echo.
echo Lütfen aşağıdaki bilgileri girin:
echo.

set /p supabase_url="Supabase URL: "
set /p supabase_anon="Supabase ANON Key: "

echo.
echo Bilgiler mobil uygulamanın .env dosyasına yazılıyor...
echo.

:: Mevcut .env dosyasını yedekle
if exist .env.backup (
    del .env.backup
)
copy .env .env.backup >nul 2>&1

:: Yeni .env dosyası oluştur
(
echo # API Configuration
echo API_BASE_URL=http://localhost:3000/api
echo.
echo # Supabase Configuration
echo SUPABASE_URL=%supabase_url%
echo SUPABASE_ANON_KEY=%supabase_anon_key%
) > .env

echo.
echo ✅ Supabase bilgileri başarıyla eklendi!
echo.
echo ⚠️  Güvenlik Uyarısı:
echo - .env dosyası .gitignore'da korunuyor
echo - Bu dosyayı asla GitHub'a yüklemeyin
echo - Gerçek bilgilerinizi güvenli tutun
echo.
echo Artık mobil uygulamayı çalıştırabilirsiniz!
echo.
pause
