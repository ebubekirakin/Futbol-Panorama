# 🚀 HEMEN BAŞLA - 3 ADIMDA KURULUM

## ⚡ HIZLI KURULUM

### 1️⃣ GROQ API KEY AL (2 dakika)

1. [https://console.groq.com](https://console.groq.com) adresine git
2. "Sign Up" ile hesap oluştur (Google ile giriş yapabilirsin)
3. Sol menüden "API Keys" seç
4. "Create API Key" butonuna tıkla
5. Key'e bir isim ver (örn: "Football Analysis")
6. "Submit" butonuna tıkla
7. **Key'i KOPYALA** (bir daha gösterilmeyecek!)
   - Key şu formatta: `gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

---

### 2️⃣ KEY'İ YAPIŞTIR (30 saniye)

1. `backend/.env` dosyasını aç
2. Bu satırı bul:
   ```env
   GROQ_API_KEY=your_groq_api_key
   ```
3. `your_groq_api_key` kısmını SİL
4. Kopyaladığın key'i YAPIŞTIR:
   ```env
   GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   ```
5. Dosyayı KAYDET (Ctrl+S)

---

### 3️⃣ SİSTEMİ BAŞLAT (1 dakika)

Terminal'de:

```bash
cd backend
npm install
npm run start:dev
```

**Başarılı mesaj:**
```
✅ Groq AI client başarıyla başlatıldı
```

---

## 🎯 HEMEN TEST ET

### Test 1: Analiz Oluştur

```bash
POST http://localhost:3000/analyses
Content-Type: application/json

{
  "title": "Test Analizi",
  "author_id": "KULLANICI_UUID_BURAYA",
  "type": "tactical",
  "content": "Galatasaray bu sezon çok iyi oynuyor..."
}
```

### Test 2: Log'ları İzle

Terminal'de göreceksin:
```
🤖 AI değerlendirmesi başlatılıyor: abc-123
Groq AI Yanıtı: "82"
✅ Analiz AI skoru güncellendi: abc-123 -> 82/100
```

---

## 📚 DETAYLI DOKÜMANTASYON

Daha fazla bilgi için:

1. **Key nereye yapıştırılır?**
   → [GROQ_KEY_NEREYE_YAPISTIR.md](GROQ_KEY_NEREYE_YAPISTIR.md)

2. **Adım adım kurulum**
   → [GROQ_API_KEY_SETUP_CHECKLIST.md](GROQ_API_KEY_SETUP_CHECKLIST.md)

3. **Sistem nasıl çalışır?**
   → [AI_PUANLAMA_SISTEMI_TAMAMLANDI.md](AI_PUANLAMA_SISTEMI_TAMAMLANDI.md)

4. **Teknik detaylar**
   → [backend/AI_RATING_SETUP.md](backend/AI_RATING_SETUP.md)

---

## 🔧 SORUN MU VAR?

### "GROQ_API_KEY bulunamadı"
→ `.env` dosyasını kontrol et, backend'i yeniden başlat

### "Dosyayı bulamıyorum"
→ `backend/.env` dosyası orada, gizli dosyaları göster

### "Key'i yapıştırdım ama çalışmıyor"
→ Boşluk veya tırnak kullanmadığından emin ol

**Detaylı sorun giderme:** [GROQ_API_KEY_SETUP_CHECKLIST.md](GROQ_API_KEY_SETUP_CHECKLIST.md)

---

## ✅ TAMAMLANDI!

Artık sisteminiz:
- ✅ Analizleri otomatik değerlendiriyor
- ✅ AI puanı veriyor (0-100)
- ✅ Güven skorları hesaplıyor
- ✅ Yazar güven skorlarını güncelliyor

**Hepsi bu kadar! 🎉**
