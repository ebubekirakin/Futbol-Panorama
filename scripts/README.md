# Kurulum Scriptleri

Bu klasör projenin kurulum ve başlatma scriptlerini içerir.

## Mevcut Scriptler

### Windows (.bat dosyaları)
- `setup_database.bat` - Veritabanı kurulum scripti
- `setup_supabase_info.bat` - Supabase bilgi kurulumu
- `start_dev_with_backend.bat` - Backend ile birlikte development başlatma
- `start_dev.bat` - Development ortamı başlatma
- `start_web.bat` - Web uygulaması başlatma

## Kullanım

Scriptleri çalıştırmadan önce:
1. Gerekli environment dosyalarını (.env) ayarlayın
2. Dependencies'leri yükleyin (`npm install`, `flutter pub get`)
3. Supabase veritabanını kurun

## Not

Detaylı kurulum için `docs/setup-guide.md` dosyasına bakın.