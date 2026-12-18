# Supabase Kurulum Rehberi

## 🚀 Hızlı Kurulum

Supabase Dashboard'da SQL Editor'ü açın ve aşağıdaki dosyaları **sırayla** çalıştırın:

### 1. Temel Şema
```sql
-- supabase/setup_schema.sql
-- Tabloları oluşturur (users, analyses, evaluations)
```

### 2. Trigger'lar
```sql
-- supabase/01_evaluation_trigger.sql
-- Evaluations sonrası trust_score güncelleme

-- supabase/02_trigger_on_auth_user_created.sql
-- Yeni kullanıcı kaydında otomatik profil oluşturma

-- supabase/03_ai_analysis_trigger.sql
-- AI analiz trigger'ı

-- supabase/06_evaluation_trigger_update_community_score.sql
-- Community score otomatik güncelleme (YENİ - ÖNEMLİ!)
```

### 3. Yeni Kolonlar
```sql
-- supabase/04_add_last_name_change.sql
-- users.last_name_change kolonu (30 günlük isim değiştirme kuralı için)

-- supabase/05_add_title_and_community_score.sql
-- analyses.title ve analyses.community_score kolonları
```

### 4. Güvenlik Politikaları (RLS) ⚠️ ÇOK ÖNEMLİ!
```sql
-- supabase/rls_policies.sql
-- TÜM tabloların RLS politikaları (analyses, evaluations, users, comments)
-- Bu olmadan hiçbir şey çalışmaz!
```

---

## ⚠️ HATA ÇÖZÜMÜ

### Hata: "new row violates row-level security policy"

**Sebep**: RLS politikaları eksik veya yanlış yapılandırılmış

**Çözüm**: 
```sql
-- supabase/rls_policies.sql dosyasını çalıştırın
-- Bu dosya şunları içerir:
-- ✓ analyses tablosu politikaları
-- ✓ evaluations tablosu politikaları (PUANLAMA İÇİN GEREKLİ!)
-- ✓ users tablosu politikaları (PROFİL DÜZENLEME İÇİN GEREKLİ!)
-- ✓ comments tablosu politikaları (YORUMLAR İÇİN GEREKLİ!)
```

---

## 📋 Kontrol Listesi

Kurulum tamamlandıktan sonra kontrol edin:

### Tablolar
- [ ] `public.users` tablosu var mı?
- [ ] `public.analyses` tablosu var mı?
- [ ] `public.evaluations` tablosu var mı?
- [ ] `public.comments` tablosu var mı?

### Kolonlar
- [ ] `users.last_name_change` kolonu var mı?
- [ ] `analyses.title` kolonu var mı?
- [ ] `analyses.community_score` kolonu var mı?

### Trigger'lar
- [ ] `trigger_update_community_score` var mı?
- [ ] `trigger_on_auth_user_created` var mı?

### RLS Politikaları (Supabase Dashboard → Authentication → Policies)
- [ ] `analyses` tablosunda 4 politika var mı?
- [ ] `evaluations` tablosunda 4 politika var mı?
- [ ] `users` tablosunda 3 politika var mı?
- [ ] `comments` tablosunda 4 politika var mı?

---

## 🔍 Test Senaryoları

### 1. Kullanıcı Kaydı
```
✓ Yeni kullanıcı kayıt olabilmeli
✓ Otomatik profil oluşturulmalı (trigger)
```

### 2. Analiz Paylaşma
```
✓ Kullanıcı analiz paylaşabilmeli
✓ AI skoru otomatik hesaplanmalı (trigger)
```

### 3. Puanlama
```
✓ Başkasının analizine puan verilebilmeli
✓ Kendi analizine puan verilememelidir (RLS engeller)
✓ Community score otomatik güncellenmelidir (trigger)
```

### 4. Profil Düzenleme
```
✓ Kullanıcı kendi profilini düzenleyebilmeli
✓ 30 gün kuralı uygulanmalı (last_name_change)
```

### 5. Yorumlar
```
✓ Kullanıcı yorum yapabilmeli
✓ Kendi yorumunu silebilmeli
```

---

## 🛠️ SQL Komutları (Hızlı Kontrol)

### Tabloları Kontrol Et
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';
```

### RLS Politikalarını Kontrol Et
```sql
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE schemaname = 'public';
```

### Trigger'ları Kontrol Et
```sql
SELECT trigger_name, event_object_table 
FROM information_schema.triggers 
WHERE trigger_schema = 'public';
```

### Kolonları Kontrol Et
```sql
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'users';
```

---

## 📞 Sorun Giderme

### Puan Verilemiyorsa
1. `supabase/rls_policies.sql` çalıştırıldı mı?
2. `supabase/06_evaluation_trigger_update_community_score.sql` çalıştırıldı mı?
3. Kullanıcı giriş yapmış mı?
4. Kendi analizine puan vermeye çalışıyor mu?

### Profil Düzenlenemiyorsa
1. `supabase/rls_policies.sql` çalıştırıldı mı?
2. `supabase/04_add_last_name_change.sql` çalıştırıldı mı?
3. Kullanıcı kendi profilini mi düzenliyor?

### Yorum Yapılamıyorsa
1. `supabase/rls_policies.sql` çalıştırıldı mı?
2. `comments` tablosu var mı?
3. Kullanıcı giriş yapmış mı?

---

## ✅ Başarılı Kurulum Sonrası

Tüm adımlar tamamlandıktan sonra:

1. **Mobil**: `flutter run` ile test edin
2. **Web**: `npm run dev` ile test edin
3. Bir kullanıcı oluşturun
4. Analiz paylaşın
5. Başka bir kullanıcıyla puan verin
6. Profil düzenleyin

**Her şey çalışıyorsa kurulum başarılı!** 🎉

---

## 📝 Notlar

- RLS politikaları **database seviyesinde güvenlik** sağlar
- Trigger'lar **otomatik hesaplamalar** yapar
- Her değişiklikten sonra **test edin**
- Hata alırsanız **browser console** ve **Supabase logs** kontrol edin
