# 🔑 GROQ API KEY'İNİ NEREYE YAPIŞTIRARIM?

## ⚡ HIZLI CEVAP

### 1. Dosyayı Aç:
```
backend/.env
```

### 2. Bu Satırı Bul:
```env
GROQ_API_KEY=your_groq_api_key
```

### 3. Değiştir:
```env
GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```
(Kendi key'ini yapıştır)

### 4. Kaydet ve Kapat
Ctrl+S (Windows) veya Cmd+S (Mac)

---

## 📸 Görsel Anlatım

### ADIM 1: Dosyayı Bul
```
Futbol-Panorama/
  └── backend/
      └── .env  ← BU DOSYA
```

### ADIM 2: Dosyayı Aç
- VS Code ile: Dosyaya sağ tıkla → "Open with Code"
- Notepad ile: Dosyaya sağ tıkla → "Edit with Notepad"
- Herhangi bir text editör ile açabilirsin

### ADIM 3: Satırı Bul ve Değiştir

**ÖNCESİ:**
```env
# AI Configuration
GROQ_API_KEY=your_groq_api_key
```

**SONRASI:**
```env
# AI Configuration
GROQ_API_KEY=gsk_abc123def456ghi789jkl012mno345pqr
```

### ADIM 4: Kaydet
- Dosyayı kaydet (Ctrl+S)
- Editörü kapat

---

## ✅ Doğru Yapıldı mı Kontrol Et

### Terminal'de:
```bash
cd backend
npm run start:dev
```

### Başarılı Mesaj:
```
✅ Groq AI client başarıyla başlatıldı
```

### Hata Mesajı:
```
⚠️  GROQ_API_KEY bulunamadı!
```
→ Key'i yanlış yapıştırmışsın, tekrar kontrol et

---

## ⚠️ DİKKAT EDİLECEKLER

### ✅ DOĞRU:
```env
GROQ_API_KEY=gsk_abc123def456
```

### ❌ YANLIŞ:
```env
GROQ_API_KEY="gsk_abc123def456"  ← Tırnak kullanma
GROQ_API_KEY= gsk_abc123def456   ← Boşluk bırakma
GROQ_API_KEY =gsk_abc123def456   ← = işaretinden önce boşluk yok
```

---

## 🔐 GÜVENLİK

### ✅ Güvenli:
- `.env` dosyası GitHub'a gitmez (`.gitignore`'da)
- Key sadece senin bilgisayarında
- Kimse göremez

### ❌ ASLA YAPMA:
- Key'i kimseyle paylaşma
- Key'i Discord/WhatsApp'a atma
- Key'i screenshot'a alma ve paylaşma
- `.env` dosyasını GitHub'a pushlama

---

## 🆘 Sorun mu Var?

### "Dosyayı bulamıyorum"
→ `backend` klasörünün içine bak, `.env` dosyası orada

### "Dosya görünmüyor"
→ Gizli dosyaları göster:
- Windows: Dosya Gezgini → Görünüm → Gizli öğeler ✓
- Mac: Finder → Cmd+Shift+. (nokta)

### "Key'i yapıştırdım ama çalışmıyor"
→ Kontrol et:
1. Key'in başında/sonunda boşluk var mı?
2. Tırnak işareti kullandın mı?
3. Dosyayı kaydettiniz mi?
4. Backend'i yeniden başlattın mı?

---

## 🎯 Özet

1. `backend/.env` dosyasını aç
2. `GROQ_API_KEY=your_groq_api_key` satırını bul
3. `your_groq_api_key` kısmını SİL
4. Kendi key'ini YAPIŞTIR
5. Dosyayı KAYDET
6. Backend'i BAŞLAT

**Hepsi bu kadar! 🚀**
