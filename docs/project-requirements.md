# Futbol-Panorama Proje Gereksinim Dokümanı (PRD)

## 1. Proje Özeti
**Futbol-Panorama**, futbol analizlerinin ve yorumlarının niteliğini artırmayı hedefleyen, yapay zeka ve kitle kaynaklı (crowdsourced) doğrulama mekanizmalarını kullanan yeni nesil bir analiz ve veri ağıdır. Kullanıcıların futbolcular, teknik direktörler, takımlar ve maçlar hakkında girdikleri detaylı analizler, sistem ve topluluk tarafından değerlendirilerek yazarlarına bir "Güven Skoru" kazandırır.

## 2. Teknoloji Yığını

### Frontend
* **Mobil Uygulama:** Flutter (iOS ve Android için tek kod tabanı, hızlı ve akıcı UI/UX)
* **Web Uygulaması:** React + TypeScript + Vite (Modern, responsive web arayüzü)

### Backend
* **API Server:** NestJS + TypeScript (RESTful API, modüler mimari)
* **Veritabanı:** Supabase PostgreSQL (Kullanıcı doğrulama, gerçek zamanlı veri, RLS politikaları)
* **Yapay Zeka (AI) Entegrasyonu:** Groq (Llama 3) / OpenAI (Futbol mantığını ve taktiksel verileri analiz edebilecek yetkinlikte yapılandırılmış prompt mimarisi)
* **Dış API'ler:** API-Football (Gerçek zamanlı maç verileri, takım bilgileri, oyuncu istatistikleri)

## 3. Kapsam Dışı Bırakılanlar (Out of Scope)
Futbol-Panorama'nın odak noktasının salt veri, taktik ve nitelikli analiz olması amacıyla aşağıdaki popüler modüller sisteme **dahil edilmeyecektir**:
* ❌ İddaa, bahis tahminleri ve bahis oran yönlendirmeleri.
* ❌ Canlı maç yayınları (streaming) veya yasadışı maç izleme bağlantıları.

## 4. Sistem Özellikleri ve Temel İşlevler

### 4.0. Backend Mimarisi
* **NestJS Framework:** Modüler, ölçeklenebilir ve test edilebilir backend mimarisi
* **Ana Modüller:**
  - **Analyses Module:** Analiz CRUD işlemleri, AI değerlendirme entegrasyonu
  - **Comments Module:** Yorum sistemi, nested comments desteği
  - **Football-Data Module:** API-Football entegrasyonu, veri senkronizasyonu
* **Supabase Entegrasyonu:** Sadece veritabanı olarak kullanılır, tüm business logic backend'de
* **AI Entegrasyonu:** Groq/Llama 3 ile analiz değerlendirme, taktiksel doğruluk kontrolü
* **Güvenlik:** JWT authentication, input validation, rate limiting

### 4.1. Analiz ve İçerik Üretimi
* Kullanıcılar seçili maçlar, oyuncular, hocalar veya takımlar özelinde detaylı (örneğin; "Fatih Tekke'nin Muçi'ye verdiği serbest rolün etkileri" gibi) analiz yazıları yazabilir.
* Analizlere görsel, taktik tahtası çizimleri eklenebilir.

### 4.2. Yapay Zeka Değerlendirme Modülü (AI Review)
* Kullanıcı analizini yayınladığı anda, Yapay Zeka metni tarar.
* Metindeki taktiksel argümanların futbol gerçekleri ve (mümkünse) sisteme entegre veri sağlayıcılarının verileri ile ne kadar örtüştüğünü hesaplar.
* Analize bir "Haklılık Payı Yüzdesi" (% doğruluk) ve 100 üzerinden objektif bir puan atar.

### 4.3. Topluluk Onay Sistemi (Community Review)
* Platformdaki diğer kullanıcılar, paylaşılan analizi okuyup kendi futbol vizyonlarına göre değerlendirip puan verirler.
* Düşük ve yüksek güven skorlu kullanıcıların verdikleri oyların etki ağırlığı farklılaştırılabilir (Ağırlıklı Puanlama).

### 4.4. İçerik Formatı ve Okunabilirlik (UI/UX Stratejisi)

#### Mobil Uygulama (Flutter)
Kullanıcıların okunması zor, uzun metin yığınları ("wall of text") oluşturmasını engellemek için sistemde şu arayüz standartları zorunlu tutulacaktır:
* **Karakter Sınırı ve "Flood" Yapısı:** Her bir metin bloğu Twitter sistemindeki gibi karakter limitiyle (örn: 300-500 karakter) sınırlandırılacaktır. Kullanıcı daha uzun bir analiz yazmak isterse, art arda sıralanan bloklar (Thread/Flood) oluşturmaya yönlendirilecektir.
* **Şablonlar ve Madde İmleri (Bullet Points):** Kullanıcılara "Öne Çıkanlar", "Taktiksel Zafiyetler", "Kilit Oyuncu" gibi hazır Markdown şablonları sunulacak ve düşüncelerini listeler halinde aktarmaları teşvik edilecektir. Okunabilirlik için bol boşluklu (whitespace) bir UI tasarımı benimsenecektir.
* **Görsel/Veri Merkeziyetçi Tasarım:** Analiz yazıları, ağırlıklı olarak bir taktik tahtası görüntüsü, pas ağları veya oyuncu ısı haritalarının "açıklaması" olarak kurgulanacaktır. Cümleler grafikleri destekleyici bir yapıda olacaktır.
* **Yapay Zeka Destekli Formatlayıcı (AI Formatter):** Kullanıcılara analizlerini paylaşmadan önce "AI ile Okunabilir Yap" butonu sunulacak; AI uzun paragrafı otomatik olarak madde imlerine, vurgulu kelimelere ve kısa cümlelere bölerek kullanıcıya sunacaktır.

#### Web Uygulaması (React)
* **Responsive Tasarım:** Desktop, tablet ve mobil cihazlarda optimize edilmiş görünüm
* **Modern UI/UX:** Vercel/Stripe tarzı minimalist ve premium tasarım dili
* **Gerçek Zamanlı Güncellemeler:** Supabase realtime ile canlı veri akışı
* **Gelişmiş Filtreleme:** Analiz tipi, tarih, güven skoru bazlı filtreleme
* **Detaylı Analiz Görünümü:** Genişletilmiş içerik, yorumlar, AI skorları
* **Kullanıcı Profilleri:** Detaylı istatistikler, rozet gösterimi, analiz geçmişi

## 5. Güven Skoru ve Oyunlaştırma (Gamification)

Sistemin kalbini oluşturan **Güven Skoru**, her bir kullanıcının analizlerine Yapay Zeka ve Topluluk tarafından verilen puanların harmanlanmasıyla hesaplanır. Platformda yüksek kaliteyi teşvik etmek için aşağıdaki **Oyunlaştırma (Gamification)** kurgusu uygulanacaktır:

### 5.1. Dinamik Güven Skoru Algoritması
* %50 Yapay Zeka değerlendirmesi + %50 Topluluk Puanı formülü ile (zamanla dengeleme oranları değişebilir) yazının nihai skoru belirlenir.
* Bu skorlar istikrarlı bir şekilde yüksek geldikçe, kullanıcının profilindeki genel **Güven Skoru** artar. Yanlış, troll veya asılsız analizler güven skorunu düşürür.

### 5.2. Rozet ve Unvan Sistemi (Badge System)
Kaliteli içerik üreticilerini onurlandırmak ve diğer projelere/kulüplere gerçek bir veri havuzu sunmak amacıyla seviye bazlı unvanlar tanımlanmıştır:

* **Çaylak / Seyirci (0 - 49 Puan):** Platforma yeni üye olmuş veya henüz yeterli doğru analiz sayısına ulaşmamış kullanıcılar.
* **Analist (50 - 74 Puan):** Taktiksel bilgisi ortalamanın üzerinde olan ve onaylanmış analizleri bulunan kullanıcılar.
* **Uzman (75 - 89 Puan):** Hem yapay zeka hem de topluluk tarafından görüşlerine sıklıkla başvurulan ve doğrulanan profiller.
* **Taktik Dehası (90 - 95 Puan):** Yalnızca keskin futbol zekasına ve veriye dayalı isabetli okumalara sahip olan, platformun en saygıdeğer elit kullanıcıları. Rozet sahibi kullanıcıların gönderileri akışta ("Feed") daha üstlerde gösterilir ve verdikleri oylar, yeni yazıları değerlendirirken daha yüksek katsayıya sahiptir.
* **Scout (96 - 100+ Puan):** En üst düzey rütbe. Özellikle futbolcu performans tahminlerinde ve potansiyel analizlerinde kusursuza yakın doğruluk payı tutturan kullanıcılar. Bu seviyedeki kullanıcı profillerinin, gerçek hayattaki profesyonel kulüplerle veya futbol ajanslarıyla iletişimde "Verified" (Onaylanmış) yetenek avcıları olarak sunulması projenin gelecek hedeflerindendir.

---

## 6. Proje Yapısı ve Dokümantasyon

### 6.1. Klasör Yapısı
```
Futbol-Panorama/
├── mobile_app/          # Flutter mobil uygulama
│   ├── lib/
│   │   ├── features/    # Feature-based modüler yapı
│   │   ├── core/        # Shared utilities, theme, cache
│   │   └── main.dart
│   └── pubspec.yaml
├── web_app/             # React web uygulaması
│   ├── src/
│   │   ├── components/  # Reusable components
│   │   ├── pages/       # Page components
│   │   ├── contexts/    # React contexts
│   │   └── lib/         # Utilities, Supabase client
│   └── package.json
├── backend/             # NestJS API server
│   ├── src/
│   │   ├── modules/     # Feature modules
│   │   ├── config/      # Configuration
│   │   └── main.ts
│   └── package.json
└── supabase/            # Database schema & migrations
    ├── setup_schema.sql
    ├── rls_policies.sql
    └── triggers/
```

### 6.2. Dokümantasyon
* **README.md:** Genel proje bilgisi ve kurulum
* **project_requirements.md:** Detaylı proje gereksinimleri (bu dosya)
* **backend/README.md:** Backend API dokümantasyonu
* **backend/MIGRATION_GUIDE.md:** Supabase'den NestJS'e geçiş rehberi
* **BACKEND_SUMMARY.md:** Backend özet bilgiler

### 6.3. Geliştirme Notları
* **Mobil:** Flutter 3.x, Riverpod state management, offline-first yaklaşım
* **Web:** React 18, TypeScript, Vite, React Router
* **Backend:** NestJS 10, TypeScript, Supabase client, Groq AI
* **Database:** PostgreSQL (Supabase), Row Level Security (RLS)
* **API:** RESTful endpoints, JWT authentication

---
*Bu doküman projenin ana çerçevesini çizer. Mimari ilerledikçe veri tabanı şemaları (Supabase) ve UI tasarımları bu gereksinimler etrafında şekillendirilecektir.*
