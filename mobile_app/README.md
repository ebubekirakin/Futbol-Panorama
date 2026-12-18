# Futbol Panorama

Futbol taktik analizlerinin paylaşıldığı ve kullanıcıların güven skorlarıyla değerlendirildiği modern bir Flutter mobil uygulaması.

## 🎯 Özellikler

### ✅ Temel Özellikler
- **Kimlik Doğrulama**: Email/şifre ile güvenli giriş ve kayıt
- **Ana Akış**: Taktik analizlerinin listelendiği dinamik feed
- **Analiz Oluşturma**: "Flood Format" ile madde madde analiz yazma
- **Lider Tablosu**: Kullanıcıların güven skorlarına göre sıralaması
- **Profil Sayfası**: Kullanıcı profili ve kişisel analizler
- **Yorum Sistemi**: Analizlere yorum yapma ve yorumları görüntüleme
- **Arama ve Filtreleme**: Analiz başlığına göre arama ve tip filtreleme
- **Offline Destek**: Cache mekanizması ile offline veri erişimi

### 🎨 Tasarım
- Material 3 tasarım dili
- Açık ve koyu tema desteği
- Minimalist ve modern arayüz
- Skeleton loading animasyonları
- Responsive tasarım

### 📊 Analiz Tipleri
- **Maç Öncesi**: Takım taktikleri ve tahminler
- **Maç Sonu**: Maç sonrası değerlendirmeler
- **Oyuncu**: Oyuncu performans analizleri

## 🏗️ Mimari

### Teknoloji Stack
- **Flutter** (SDK 3.8.1+)
- **Riverpod** - State management
- **Supabase** - Backend & Authentication
- **Dio** - HTTP client
- **Freezed** - Code generation
- **FpDart** - Functional programming
- **Google Fonts** - Typography
- **Shared Preferences** - Local cache
- **Connectivity Plus** - Network monitoring

### Proje Yapısı
```
lib/
├── core/
│   ├── cache/          # Cache yönetimi
│   ├── error/          # Hata tipleri
│   ├── network/        # Network utilities
│   ├── theme/          # Tema tanımları
│   └── widgets/        # Paylaşılan widget'lar
└── features/
    ├── auth/           # Kimlik doğrulama
    ├── feed/           # Ana akış ve yorumlar
    ├── create_analysis/# Analiz oluşturma
    ├── pre_match/      # Maç öncesi analiz
    └── profile/        # Kullanıcı profili
```

## 🚀 Kurulum

### Gereksinimler
- Flutter SDK 3.8.1 veya üzeri
- Dart SDK
- Supabase hesabı

### Adımlar

1. **Projeyi klonlayın**
```bash
git clone <repository-url>
cd mobile_app
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Ortam değişkenlerini ayarlayın**

`.env.example` dosyasını `.env` olarak kopyalayın ve Supabase bilgilerinizi ekleyin:
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

4. **Code generation çalıştırın**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

5. **Uygulamayı çalıştırın**
```bash
flutter run
```

## 📱 Kullanım

### Giriş ve Kayıt
1. Uygulamayı açın
2. Email ve şifre ile kayıt olun veya giriş yapın
3. Ana akışa yönlendirileceksiniz

### Analiz Oluşturma
1. Ana sayfada "Yeni Analiz" butonuna tıklayın
2. Başlık girin
3. "Flood Format" ile madde madde analizinizi yazın
4. "Paylaş" butonuna tıklayın

### Arama
1. Ana sayfada arama ikonuna tıklayın
2. Analiz başlığı yazın
3. İsterseniz tip filtresi uygulayın

### Yorum Yapma
1. Bir analize tıklayın
2. Detay sayfasında yorumlar bölümüne gidin
3. Yorumunuzu yazın ve gönderin

## 🗄️ Veritabanı Şeması

### Tablolar

#### users
- `id` (UUID, Primary Key)
- `name` (Text)
- `trust_score` (Numeric)
- `badges` (Text Array)

#### analyses
- `id` (UUID, Primary Key)
- `title` (Text)
- `author_id` (UUID, Foreign Key → users)
- `type` (Text: 'pre-match', 'post-match', 'player')
- `content` (Text)
- `ai_score` (Numeric)
- `community_score` (Numeric)
- `created_at` (Timestamp)

#### comments
- `id` (UUID, Primary Key)
- `analysis_id` (UUID, Foreign Key → analyses)
- `author_id` (UUID, Foreign Key → users)
- `content` (Text)
- `created_at` (Timestamp)

## 🔧 Geliştirme

### Test Çalıştırma
```bash
flutter test
```

### Build Alma
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

### Code Generation
```bash
flutter pub run build_runner watch
```

## 📝 Yapılacaklar

- [ ] Push notifications
- [ ] Image upload desteği
- [ ] Video analiz paylaşımı
- [ ] Takım oluşturma
- [ ] Özel mesajlaşma
- [ ] Gelişmiş istatistikler
- [ ] Widget testleri
- [ ] Integration testleri

## 🤝 Katkıda Bulunma

1. Fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'feat: Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje özel bir projedir.

## 📧 İletişim

Sorularınız için issue açabilirsiniz.
