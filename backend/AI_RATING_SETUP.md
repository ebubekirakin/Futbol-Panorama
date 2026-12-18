# 🤖 AI Puanlama Sistemi Kurulum Rehberi

## 📋 Sistem Özeti

Bu sistem, kullanıcıların yazdığı futbol analizlerini otomatik olarak değerlendirir:

1. **Kullanıcı analiz yazar** → Sistem analize kayıt eder
2. **AI analizi değerlendirir** → Groq API ile gerçek verilerle karşılaştırır (0-100 puan)
3. **Kullanıcılar puan verir** → Topluluk puanı hesaplanır (community_score)
4. **Güven skoru hesaplanır** → (AI puanı + Topluluk puanı) / 2
5. **Yazar güven skoru güncellenir** → Tüm yazılarının güven skoru ortalaması

---

## 🔐 GÜVENLİK ÖNEMLİ!

### ✅ Yapılanlar (Güvenlik için):
- ✅ `.env` dosyası `.gitignore`'a eklendi
- ✅ API key'ler `.env.example`'da placeholder olarak gösterildi
- ✅ Groq SDK güvenli şekilde entegre edildi
- ✅ API key'ler kod içinde hardcoded değil

### ⚠️ ASLA YAPMAYIN:
- ❌ API key'leri kod içine yazmayın
- ❌ `.env` dosyasını GitHub'a pushlamamayın
- ❌ API key'leri commit mesajlarına yazmayın

---

## 🚀 Kurulum Adımları

### 1. Groq API Key Alın

1. [https://console.groq.com](https://console.groq.com) adresine gidin
2. Hesap oluşturun (ücretsiz)
3. "API Keys" bölümünden yeni bir key oluşturun
4. Key'i kopyalayın (bir daha gösterilmeyecek!)

### 2. Backend Paketlerini Kurun

```bash
cd backend
npm install
```

Bu komut `groq-sdk` paketini de kuracak.

### 3. API Key'i .env Dosyasına Ekleyin

`backend/.env` dosyasını açın ve şu satırı bulun:

```env
GROQ_API_KEY=your_groq_api_key
```

`your_groq_api_key` yerine kendi key'inizi yapıştırın:

```env
GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

### 4. Veritabanı Trigger'ını Çalıştırın

Supabase SQL Editor'de şu dosyayı çalıştırın:

```bash
supabase/12_update_user_trust_score_trigger.sql
```

Bu trigger, kullanıcı güven skorlarını otomatik hesaplar.

### 5. Backend'i Başlatın

```bash
npm run start:dev
```

Başarılı olursa şu mesajı göreceksiniz:
```
✅ Groq AI client başarıyla başlatıldı
```

---

## 🧪 Test Etme

### 1. Yeni Analiz Oluşturun

```bash
POST http://localhost:3000/analyses
Content-Type: application/json

{
  "title": "Galatasaray - Fenerbahçe Maç Analizi",
  "author_id": "kullanıcı-uuid",
  "type": "post-match",
  "content": "Galatasaray bu maçta çok iyi oynadı...",
  "match_id": "maç-uuid"
}
```

### 2. Log'ları Kontrol Edin

Terminal'de şu mesajları göreceksiniz:

```
🤖 AI değerlendirmesi başlatılıyor: [analiz-id]
Groq AI Yanıtı: "75"
✅ Analiz AI skoru güncellendi: [analiz-id] -> 75/100
```

### 3. Analizi Görüntüleyin

```bash
GET http://localhost:3000/analyses/[analiz-id]
```

Yanıt:
```json
{
  "id": "...",
  "title": "...",
  "ai_score": 75,
  "community_score": null,
  "trust_score": 75,
  "users": {
    "name": "...",
    "trust_score": 75
  }
}
```

---

## 📊 Sistem Akışı

```
┌─────────────────┐
│ Kullanıcı Analiz│
│   Paylaşır      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Veritabanına   │
│    Kaydedilir   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  AI Değerlendirme│◄─── Groq API (Llama 3.3 70B)
│   (Background)   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  ai_score       │
│  Güncellenir    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Kullanıcılar    │
│  Puan Verir     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ community_score │
│  Hesaplanır     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  trust_score    │
│ = (ai + comm)/2 │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Yazar trust_score│
│  Güncellenir    │
└─────────────────┘
```

---

## 🔧 Sorun Giderme

### "GROQ_API_KEY bulunamadı" Hatası

**Çözüm:**
1. `.env` dosyasının `backend/` klasöründe olduğundan emin olun
2. Key'in doğru yazıldığından emin olun (boşluk vs. olmamalı)
3. Backend'i yeniden başlatın

### AI Puanı Güncellenmiyor

**Kontrol Edin:**
1. Terminal log'larında hata var mı?
2. Groq API key'i geçerli mi?
3. İnternet bağlantınız var mı?

### Kullanıcı Trust Score Güncellenmiyor

**Çözüm:**
1. `supabase/12_update_user_trust_score_trigger.sql` dosyasını çalıştırdınız mı?
2. Supabase SQL Editor'de trigger'ı kontrol edin:
   ```sql
   SELECT * FROM pg_trigger WHERE tgname = 'trigger_update_user_trust_score';
   ```

---

## 📝 API Endpoints

### Analiz Oluştur
```
POST /analyses
Body: CreateAnalysisDto
```

### Analiz Listele
```
GET /analyses?sort=newest|best
```

### Analiz Detay
```
GET /analyses/:id
```

### Kullanıcı Puanı Ver
```
PATCH /analyses/:id/rating
Headers: x-user-id: [user-uuid]
Body: {
  "user_rating": 4,
  "user_feedback": "Çok iyi analiz"
}
```

---

## 🎯 Değerlendirme Kriterleri

AI şu kriterlere göre puan verir:

1. **Gerçek Verilerle Tutarlılık (40 puan)**
   - Analiz gerçek istatistiklerle uyumlu mu?
   - Yanlış bilgi var mı?

2. **Taktiksel Derinlik (30 puan)**
   - Analiz ne kadar detaylı?
   - Profesyonel mi?

3. **Objektiflik (20 puan)**
   - Taraflı mı yoksa objektif mi?

4. **Yazım ve Anlatım (10 puan)**
   - Dil kullanımı
   - Akıcılık

---

## 🎉 Tamamlandı!

Artık AI puanlama sisteminiz çalışıyor! Kullanıcılar analiz paylaştıkça:
- ✅ AI otomatik puan verecek
- ✅ Topluluk puanı hesaplanacak
- ✅ Güven skorları güncellenecek
- ✅ Yazar güven skoru otomatik hesaplanacak

**Sorularınız için:** Loglara bakın, her adım detaylı loglanıyor! 🚀
