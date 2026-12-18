# Futbol Panorama

Futbol analizlerinin ve yorumlarının niteliğini artırmayı hedefleyen, yapay zeka ve kitle kaynaklı doğrulama mekanizmalarını kullanan yeni nesil analiz ve veri ağı.

## 🚀 Teknoloji Yığını

### Frontend
- **Mobile App**: Flutter (iOS & Android)
- **Web App**: React + TypeScript + Vite

### Backend
- **API Server**: NestJS + TypeScript
- **Database**: Supabase (PostgreSQL)
- **AI Integration**: Groq (Llama 3) / OpenAI

### External APIs
- **Football Data**: API-Football

## 📁 Proje Yapısı

```
Futbol-Panorama/
├── mobile_app/          # Flutter mobil uygulama
├── web_app/             # React web uygulaması  
├── backend/             # NestJS API server
├── supabase/            # Database schema & migrations
├── docs/                # Dokümantasyon
└── scripts/             # Kurulum scriptleri
```

## 🛠️ Kurulum

### Backend
```bash
cd backend
npm install
cp .env.example .env
# .env dosyasını düzenleyin
npm run start:dev
```

### Web App
```bash
cd web_app
npm install
cp .env.local.example .env.local
# .env.local dosyasını düzenleyin
npm run dev
```

### Mobile App
```bash
cd mobile_app
flutter pub get
# .env dosyasını düzenleyin
flutter run
```

## 📚 Dokümantasyon

Tüm dokümantasyon `docs/` klasöründe organize edilmiştir:

- **[Hızlı Başlangıç](docs/setup-guide.md)** - 3 adımda kurulum
- **[Proje Özeti](docs/project-summary.md)** - Genel bakış ve durum
- **[AI Puanlama Sistemi](docs/ai-rating-system.md)** - Yapay zeka entegrasyonu
- **[Groq API Kurulumu](docs/groq-api-setup.md)** - API key ayarları
- **[Supabase Kurulumu](docs/supabase-setup.md)** - Veritabanı kurulumu
- **[Proje Gereksinimleri](docs/project-requirements.md)** - Detaylı özellik listesi

### Teknik Dokümantasyon
- [Backend README](backend/README.md) - API dokümantasyonu
- [Migration Guide](backend/MIGRATION_GUIDE.md) - Geçiş rehberi

## 🎯 Özellikler

- ✅ Kullanıcı kimlik doğrulama
- ✅ Futbol analizi oluşturma ve paylaşma
- ✅ AI destekli analiz değerlendirme
- ✅ Topluluk puanlama sistemi
- ✅ Güven skoru ve rozet sistemi
- ✅ Lider tablosu
- ✅ Gerçek zamanlı futbol verileri
- ✅ Yorum sistemi
- ✅ Arama ve filtreleme
- ✅ Offline destek (mobil)

## 🔐 Güvenlik

- Row Level Security (RLS) politikaları
- JWT tabanlı kimlik doğrulama
- Environment variables ile hassas veri yönetimi

## 📄 Lisans

Bu proje özel bir projedir.
