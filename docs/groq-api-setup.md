# ✅ GROQ API KEY KURULUM KONTROL LİSTESİ

Bu listeyi takip ederek sistemi güvenli bir şekilde kurun.

---

## 📋 Kurulum Adımları

### ☐ 1. Groq API Key Alın

1. [ ] [https://console.groq.com](https://console.groq.com) adresine gidin
2. [ ] Hesap oluşturun (Google ile giriş yapabilirsiniz)
3. [ ] Sol menüden "API Keys" seçeneğine tıklayın
4. [ ] "Create API Key" butonuna tıklayın
5. [ ] Key'e bir isim verin (örn: "Football Analysis App")
6. [ ] "Submit" butonuna tıklayın
7. [ ] **ÖNEMLİ:** Key'i kopyalayın (bir daha gösterilmeyecek!)
   - Key şu formatta olacak: `gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

---

### ☐ 2. Backend Paketlerini Kurun

Terminal'de şu komutları çalıştırın:

```bash
cd backend
npm install
```

**Beklenen çıktı:**
```
added 1 package, and audited 500 packages in 5s
```

---

### ☐ 3. API Key'i .env Dosyasına Ekleyin

1. [ ] `backend/.env` dosyasını açın
2. [ ] Şu satırı bulun:
   ```env
   GROQ_API_KEY=your_groq_api_key
   ```
3. [ ] `your_groq_api_key` kısmını SİLİN
4. [ ] Kopyaladığınız key'i yapıştırın:
   ```env
   GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   ```
5. [ ] Dosyayı kaydedin (Ctrl+S veya Cmd+S)

**⚠️ DİKKAT:**
- Key'in başında veya sonunda boşluk olmamalı
- Tırnak işareti kullanmayın
- Key'i kimseyle paylaşmayın

---

### ☐ 4. Güvenlik Kontrolü

1. [ ] `.env` dosyasının `.gitignore`'da olduğunu kontrol edin:
   ```bash
   cat backend/.gitignore | grep ".env"
   ```
   **Beklenen çıktı:**
   ```
   .env
   .env.local
   .env.*.local
   ```

2. [ ] Git status kontrol edin:
   ```bash
   git status
   ```
   **`.env` dosyası listede OLMAMALI!**

3. [ ] Eğer `.env` görünüyorsa:
   ```bash
   git rm --cached backend/.env
   ```

---

### ☐ 5. Veritabanı Trigger'ını Çalıştırın

1. [ ] Supabase Dashboard'a gidin
2. [ ] Sol menüden "SQL Editor" seçin
3. [ ] "New Query" butonuna tıklayın
4. [ ] `supabase/12_update_user_trust_score_trigger.sql` dosyasının içeriğini kopyalayın
5. [ ] SQL Editor'e yapıştırın
6. [ ] "Run" butonuna tıklayın (veya Ctrl+Enter)

**Beklenen çıktı:**
```
Success. No rows returned
```

---

### ☐ 6. Backend'i Başlatın

Terminal'de:

```bash
cd backend
npm run start:dev
```

**Başarılı çıktı:**
```
[Nest] 12345  - 05/04/2026, 10:30:00 AM     LOG [NestFactory] Starting Nest application...
[Nest] 12345  - 05/04/2026, 10:30:00 AM     LOG [InstanceLoader] AppModule dependencies initialized
[Nest] 12345  - 05/04/2026, 10:30:00 AM     LOG [AnalysesService] ✅ Groq AI client başarıyla başlatıldı
[Nest] 12345  - 05/04/2026, 10:30:01 AM     LOG [NestApplication] Nest application successfully started
```

**❌ Hata alırsanız:**
```
⚠️  GROQ_API_KEY bulunamadı! AI puanlama sistemi çalışmayacak.
```
→ Adım 3'e geri dönün ve key'i kontrol edin

---

### ☐ 7. Test Edin

#### Test 1: Yeni Analiz Oluştur

Postman, Insomnia veya curl ile:

```bash
curl -X POST http://localhost:3000/analyses \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Analizi",
    "author_id": "KULLANICI_UUID_BURAYA",
    "type": "tactical",
    "content": "Bu bir test analizidir. Galatasaray çok iyi oynuyor."
  }'
```

**Beklenen yanıt:**
```json
{
  "id": "abc-123-def-456",
  "title": "Test Analizi",
  "ai_score": null,
  "created_at": "2026-05-04T10:30:00Z"
}
```

#### Test 2: Log'ları Kontrol Edin

Terminal'de şu mesajları göreceksiniz:

```
[AnalysesService] 🤖 AI değerlendirmesi başlatılıyor: abc-123-def-456
[AnalysesService] Groq AI Yanıtı: "75"
[AnalysesService] ✅ Analiz AI skoru güncellendi: abc-123-def-456 -> 75/100
```

#### Test 3: Analizi Tekrar Getir

```bash
curl http://localhost:3000/analyses/abc-123-def-456
```

**Beklenen yanıt:**
```json
{
  "id": "abc-123-def-456",
  "title": "Test Analizi",
  "ai_score": 75,
  "community_score": null,
  "trust_score": 75
}
```

---

## ✅ Kurulum Tamamlandı!

Eğer tüm adımları tamamladıysanız:
- ✅ Groq API entegrasyonu çalışıyor
- ✅ AI puanlama sistemi aktif
- ✅ Güvenlik önlemleri alındı
- ✅ Sistem test edildi

---

## 🔧 Sorun Giderme

### Sorun: "GROQ_API_KEY bulunamadı"

**Çözüm:**
1. `.env` dosyasının `backend/` klasöründe olduğundan emin olun
2. Key'in doğru yazıldığından emin olun
3. Backend'i yeniden başlatın (Ctrl+C sonra `npm run start:dev`)

### Sorun: "API rate limit exceeded"

**Çözüm:**
- Groq ücretsiz tier'da 30 request/minute limiti var
- 1 dakika bekleyin ve tekrar deneyin
- Veya [console.groq.com](https://console.groq.com) üzerinden ücretli plana geçin

### Sorun: AI puanı güncellenmiyor

**Kontrol Edin:**
1. Terminal log'larında hata var mı?
2. İnternet bağlantınız var mı?
3. Groq API key'i geçerli mi? (console.groq.com'da kontrol edin)

### Sorun: Kullanıcı trust_score güncellenmiyor

**Çözüm:**
1. Adım 5'i tekrar yapın (trigger'ı çalıştırın)
2. Supabase SQL Editor'de kontrol edin:
   ```sql
   SELECT * FROM pg_trigger WHERE tgname = 'trigger_update_user_trust_score';
   ```

---

## 📞 Yardım

Hala sorun yaşıyorsanız:
1. `backend/AI_RATING_SETUP.md` dosyasını okuyun
2. Terminal log'larını kontrol edin
3. Supabase log'larını kontrol edin

**Sistem hazır! 🚀**
