# Backend'e Geçiş Rehberi

Bu dokümanda mevcut Supabase Edge Functions yapısından yeni NestJS backend'e nasıl geçileceği anlatılmaktadır.

## 🎯 Değişiklikler

### Önceki Yapı (Edge Functions)
```
Mobil/Web → Supabase Client → Edge Functions → Supabase DB
```

### Yeni Yapı (NestJS Backend)
```
Mobil/Web → NestJS Backend API → Supabase DB
```

## 📋 Adım Adım Geçiş

### 1. Backend'i Çalıştır

```bash
cd backend
npm install
cp .env.example .env
# .env dosyasını doldur
npm run start:dev
```

Backend `http://localhost:3000/api` adresinde çalışacak.

### 2. Mobil Uygulama Değişiklikleri

#### Önceki Kod (Direkt Supabase):
```dart
// lib/features/feed/repositories/feed_repository.dart

final response = await _supabase.from('analyses').select('''
  id,
  title,
  type,
  content,
  ai_score,
  community_score,
  created_at,
  users (
    name,
    trust_score,
    badges
  )
''').order('created_at', ascending: false);
```

#### Yeni Kod (Backend API):
```dart
// lib/core/network/api_client.dart
import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;
  
  ApiClient() : _dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:3000/api', // Production'da gerçek URL
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<dynamic>> getAnalyses({String sort = 'newest'}) async {
    final response = await _dio.get('/analyses', queryParameters: {'sort': sort});
    return response.data;
  }

  Future<dynamic> createAnalysis(Map<String, dynamic> data) async {
    final response = await _dio.post('/analyses', data: data);
    return response.data;
  }

  Future<List<dynamic>> getComments(String analysisId) async {
    final response = await _dio.get('/comments', queryParameters: {'analysis_id': analysisId});
    return response.data;
  }

  Future<dynamic> createComment(Map<String, dynamic> data) async {
    final response = await _dio.post('/comments', data: data);
    return response.data;
  }
}
```

#### Repository Güncellemesi:
```dart
// lib/features/feed/repositories/feed_repository.dart
import '../../../core/network/api_client.dart';

class FeedRepository {
  final ApiClient _apiClient;

  FeedRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<FeedItem>> getFeedItems({FeedSortMode sort = FeedSortMode.newest}) async {
    try {
      final sortParam = sort == FeedSortMode.newest ? 'newest' : 'best';
      final response = await _apiClient.getAnalyses(sort: sortParam);
      
      // Response'u FeedItem'lara dönüştür
      return response.map((item) => FeedItem.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Veriler çekilirken hata oluştu: $e');
    }
  }
}
```

### 3. Web Uygulaması Değişiklikleri

#### Önceki Kod (Direkt Supabase):
```typescript
// src/lib/supabase.ts
import { createClient } from '@supabase/supabase-js';

const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

export async function getAnalyses() {
  const { data, error } = await supabase
    .from('analyses')
    .select('*, users(*)')
    .order('created_at', { ascending: false });
  
  if (error) throw error;
  return data;
}
```

#### Yeni Kod (Backend API):
```typescript
// src/lib/api.ts
const API_BASE_URL = 'http://localhost:3000/api';

export async function getAnalyses(sort: 'newest' | 'best' = 'newest') {
  const response = await fetch(`${API_BASE_URL}/analyses?sort=${sort}`);
  if (!response.ok) throw new Error('Failed to fetch analyses');
  return response.json();
}

export async function createAnalysis(data: {
  title: string;
  author_id: string;
  type: string;
  content: string;
}) {
  const response = await fetch(`${API_BASE_URL}/analyses`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!response.ok) throw new Error('Failed to create analysis');
  return response.json();
}

export async function getComments(analysisId: string) {
  const response = await fetch(`${API_BASE_URL}/comments?analysis_id=${analysisId}`);
  if (!response.ok) throw new Error('Failed to fetch comments');
  return response.json();
}

export async function createComment(data: {
  analysis_id: string;
  author_id: string;
  content: string;
}) {
  const response = await fetch(`${API_BASE_URL}/comments`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!response.ok) throw new Error('Failed to create comment');
  return response.json();
}
```

### 4. Supabase Edge Functions'ları Devre Dışı Bırak

Edge Functions artık kullanılmayacak, ancak silmeden önce yedekleyin:

```bash
# Yedek al
cp -r supabase/functions supabase/functions.backup

# Trigger'ı devre dışı bırak (opsiyonel - backend AI değerlendirmesi yapıyor)
# supabase/03_ai_analysis_trigger.sql dosyasındaki trigger'ı DROP et
```

**Önemli:** Supabase trigger'ları (evaluation, user creation) çalışmaya devam edebilir. Bunlar veritabanı seviyesinde otomatik işlemler yapar ve backend'le çakışmaz.

### 5. Environment Değişkenleri

#### Mobil (.env):
```env
# Eski
SUPABASE_URL=...
SUPABASE_ANON_KEY=...

# Yeni - Backend URL ekle
API_BASE_URL=http://localhost:3000/api
SUPABASE_URL=...  # Auth için hala gerekli
SUPABASE_ANON_KEY=...  # Auth için hala gerekli
```

#### Web (.env.local):
```env
# Eski
VITE_SUPABASE_URL=...
VITE_SUPABASE_ANON_KEY=...

# Yeni - Backend URL ekle
VITE_API_BASE_URL=http://localhost:3000/api
VITE_SUPABASE_URL=...  # Auth için hala gerekli
VITE_SUPABASE_ANON_KEY=...  # Auth için hala gerekli
```

## 🔄 Geçiş Stratejisi

### Aşamalı Geçiş (Önerilen)

1. **Faz 1:** Backend'i ayağa kaldır, test et
2. **Faz 2:** Yeni endpoint'leri paralel çalıştır (hem eski hem yeni)
3. **Faz 3:** Mobil uygulamayı backend'e geçir
4. **Faz 4:** Web uygulamasını backend'e geçir
5. **Faz 5:** Edge Functions'ları kaldır

### Hızlı Geçiş

Tüm değişiklikleri aynı anda yap ve test et.

## ✅ Test Checklist

- [ ] Backend başarıyla çalışıyor
- [ ] Analiz listeleme çalışıyor
- [ ] Analiz oluşturma çalışıyor
- [ ] AI değerlendirmesi çalışıyor
- [ ] Yorum ekleme çalışıyor
- [ ] Yorum listeleme çalışıyor
- [ ] Arama çalışıyor
- [ ] Mobil uygulama backend'e bağlanıyor
- [ ] Web uygulaması backend'e bağlanıyor
- [ ] Auth hala çalışıyor (Supabase Auth)

## 🐛 Sorun Giderme

### CORS Hatası
```
Access to fetch at 'http://localhost:3000/api/analyses' from origin 'http://localhost:5173' has been blocked by CORS policy
```

**Çözüm:** Backend'de CORS zaten aktif. Eğer hala hata alıyorsanız, `main.ts` dosyasında origin'i spesifik olarak belirtin:

```typescript
app.enableCors({
  origin: ['http://localhost:5173', 'http://localhost:3000'],
  credentials: true,
});
```

### Connection Refused
```
Error: connect ECONNREFUSED 127.0.0.1:3000
```

**Çözüm:** Backend çalışmıyor. `npm run start:dev` ile başlatın.

### AI Değerlendirmesi Çalışmıyor
```
GROQ_API_KEY bulunamadı
```

**Çözüm:** `.env` dosyasında `GROQ_API_KEY` değişkenini ayarlayın.

## 📊 Performans Karşılaştırması

| Metrik | Edge Functions | NestJS Backend |
|--------|----------------|----------------|
| Cold Start | ~500ms | ~100ms (warm) |
| Response Time | ~200ms | ~150ms |
| Debugging | Zor | Kolay |
| Local Dev | Zor | Kolay |
| Scalability | Sınırlı | Yüksek |
| Maliyet | Düşük | Orta |

## 🎉 Geçiş Tamamlandı!

Artık backend NestJS üzerinde çalışıyor. Supabase sadece veritabanı olarak kullanılıyor.

### Avantajlar:
- ✅ Daha kolay debugging
- ✅ Daha iyi test edilebilirlik
- ✅ Daha esnek mimari
- ✅ Vendor lock-in yok
- ✅ Local development kolay

### Dikkat Edilmesi Gerekenler:
- ⚠️ Backend sunucusu yönetimi gerekiyor
- ⚠️ Deployment maliyeti artabilir
- ⚠️ Auth hala Supabase üzerinden (değişmedi)
