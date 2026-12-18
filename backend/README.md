# Futbol Panorama Backend API

NestJS ile geliştirilmiş, Supabase veritabanını kullanan RESTful API.

## 🚀 Özellikler

- ✅ Analiz CRUD işlemleri
- ✅ Yorum sistemi
- ✅ AI tabanlı analiz değerlendirme (Groq/Llama 3)
- ✅ Futbol verisi senkronizasyonu (API-Football)
- ✅ Arama ve filtreleme
- ✅ TypeScript & NestJS
- ✅ Supabase entegrasyonu

## 📦 Kurulum

### Gereksinimler
- Node.js 18+
- npm veya yarn
- Supabase hesabı
- Groq API key
- API-Football key (opsiyonel)

### Adımlar

1. **Bağımlılıkları yükle:**
```bash
npm install
```

2. **Environment değişkenlerini ayarla:**

`.env` dosyasını oluştur ve aşağıdaki değerleri doldur:

```env
# Supabase Configuration
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# AI Configuration
GROQ_API_KEY=your_groq_api_key

# Football Data API (opsiyonel)
API_FOOTBALL_KEY=your_api_football_key

# Server Configuration
PORT=3000
NODE_ENV=development
```

3. **Uygulamayı çalıştır:**

```bash
# Development
npm run start:dev

# Production build
npm run build
npm run start:prod
```

Backend şu adreste çalışacak: `http://localhost:3000/api`

## 📚 API Endpoints

### Analizler (Analyses)

#### Tüm analizleri getir
```http
GET /api/analyses?sort=newest
GET /api/analyses?sort=best
```

**Query Parameters:**
- `sort`: `newest` (varsayılan) veya `best`

**Response:**
```json
[
  {
    "id": "uuid",
    "title": "Bayern Münih Taktik Analizi",
    "type": "pre-match",
    "content": "...",
    "ai_score": 85,
    "community_score": 4.5,
    "created_at": "2024-01-01T00:00:00Z",
    "users": {
      "name": "Ahmet Yılmaz",
      "trust_score": 75,
      "badges": ["Uzman"]
    }
  }
]
```

#### Tek analiz getir
```http
GET /api/analyses/:id
```

#### Analiz ara
```http
GET /api/analyses/search?q=bayern&type=pre-match
```

**Query Parameters:**
- `q`: Arama terimi (başlıkta arar)
- `type`: `pre-match`, `post-match`, veya `player` (opsiyonel)

#### Yeni analiz oluştur
```http
POST /api/analyses
Content-Type: application/json

{
  "title": "Bayern Münih Taktik Analizi",
  "author_id": "user-uuid",
  "type": "pre-match",
  "content": "Detaylı analiz içeriği...",
  "match_id": "match-uuid" // opsiyonel
}
```

**Response:**
```json
{
  "id": "uuid",
  "title": "Bayern Münih Taktik Analizi",
  "author_id": "user-uuid",
  "type": "pre-match",
  "content": "...",
  "ai_score": null, // AI değerlendirmesi arka planda yapılıyor
  "created_at": "2024-01-01T00:00:00Z"
}
```

> **Not:** AI değerlendirmesi asenkron olarak yapılır. Birkaç saniye sonra `ai_score` alanı güncellenecektir.

### Yorumlar (Comments)

#### Analize ait yorumları getir
```http
GET /api/comments?analysis_id=uuid
```

**Response:**
```json
[
  {
    "id": "uuid",
    "analysis_id": "uuid",
    "author_id": "uuid",
    "content": "Harika analiz!",
    "created_at": "2024-01-01T00:00:00Z",
    "users": {
      "name": "Mehmet Demir"
    }
  }
]
```

#### Yorum ekle
```http
POST /api/comments
Content-Type: application/json

{
  "analysis_id": "uuid",
  "author_id": "uuid",
  "content": "Harika analiz!"
}
```

#### Yorum sil
```http
DELETE /api/comments/:id?user_id=uuid
```

**Query Parameters:**
- `user_id`: Yorumu silen kullanıcının ID'si (yetkilendirme için)

### Futbol Verileri (Football Data)

#### Futbol verilerini senkronize et
```http
POST /api/football-data/sync
```

Bu endpoint API-Football'dan son 5 maçı, takımları ve oyuncu istatistiklerini çeker ve veritabanına kaydeder.

**Response:**
```json
{
  "success": true,
  "message": "Futbol verileri başarıyla senkronize edildi",
  "matchesProcessed": 5
}
```

## 🏗️ Proje Yapısı

```
backend/
├── src/
│   ├── config/
│   │   └── supabase.config.ts      # Supabase bağlantı ayarları
│   ├── modules/
│   │   ├── analyses/               # Analiz modülü
│   │   │   ├── dto/
│   │   │   ├── analyses.controller.ts
│   │   │   ├── analyses.service.ts
│   │   │   └── analyses.module.ts
│   │   ├── comments/               # Yorum modülü
│   │   │   ├── dto/
│   │   │   ├── comments.controller.ts
│   │   │   ├── comments.service.ts
│   │   │   └── comments.module.ts
│   │   └── football-data/          # Futbol verisi modülü
│   │       ├── football-data.controller.ts
│   │       ├── football-data.service.ts
│   │       └── football-data.module.ts
│   ├── app.module.ts
│   └── main.ts
├── .env
├── .env.example
└── package.json
```

## 🔧 Teknoloji Stack

- **Framework:** NestJS 10
- **Language:** TypeScript
- **Database:** Supabase (PostgreSQL)
- **AI:** Groq API (Llama 3)
- **External API:** API-Football
- **Validation:** class-validator, class-transformer
- **HTTP Client:** Axios

## 🔐 Güvenlik

- Environment değişkenleri `.env` dosyasında saklanır
- Supabase Service Role Key sadece backend'de kullanılır
- CORS ayarları production'da spesifik domain'lere kısıtlanmalı
- Input validation tüm endpoint'lerde aktif

## 🚀 Production Deployment

### Vercel / Railway / Render

1. Environment değişkenlerini platform'da ayarla
2. Build komutu: `npm run build`
3. Start komutu: `npm run start:prod`

### Docker

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "run", "start:prod"]
```

## 📝 Notlar

### AI Değerlendirme
- Yeni analiz oluşturulduğunda AI değerlendirmesi otomatik başlar
- Değerlendirme asenkron olarak yapılır (background job)
- Sonuç `ai_score` alanına yazılır (1-100 arası)

### Futbol Verisi Senkronizasyonu
- Manuel olarak `/api/football-data/sync` endpoint'i çağrılmalı
- Cron job ile otomatik senkronizasyon eklenebilir
- Rate limit nedeniyle istekler arasında 1 saniye beklenir

### Supabase Triggers
- Mevcut Supabase trigger'lar (evaluation, user creation) çalışmaya devam eder
- Backend sadece CRUD işlemlerini ve AI değerlendirmesini yapar
- Trigger'lar veritabanı seviyesinde otomatik çalışır

## 🤝 Katkıda Bulunma

1. Fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit edin (`git commit -m 'feat: Add amazing feature'`)
4. Push edin (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje özel bir projedir.
