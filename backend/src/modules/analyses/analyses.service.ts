import {
  Injectable,
  Logger,
  NotFoundException,
  ForbiddenException,
  InternalServerErrorException,
} from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.config';
import { CreateAnalysisDto } from './dto/create-analysis.dto';
import { RateAnalysisDto } from './dto/rate-analysis.dto';
import { ConfigService } from '@nestjs/config';
import Groq from 'groq-sdk';

@Injectable()
export class AnalysesService {
  private readonly logger = new Logger(AnalysesService.name);
  private groqClient: Groq;

  constructor(
    private supabaseService: SupabaseService,
    private configService: ConfigService,
  ) {
    // Groq client'ı başlat
    const groqApiKey = this.configService.get<string>('GROQ_API_KEY');
    if (!groqApiKey) {
      this.logger.warn(
        '⚠️  GROQ_API_KEY bulunamadı! AI puanlama sistemi çalışmayacak.',
      );
    } else {
      this.groqClient = new Groq({ apiKey: groqApiKey });
      this.logger.log('✅ Groq AI client başarıyla başlatıldı');
    }
  }

  async createAnalysis(createAnalysisDto: CreateAnalysisDto) {
    // 0. AI İçerik Moderasyonu (Argo, Irkçılık vb. kontrolü)
    const isClean = await this.moderateContentWithAI(createAnalysisDto.title, createAnalysisDto.content);
    if (!isClean) {
      throw new ForbiddenException(
        'İçeriğiniz topluluk kurallarına (argo, hakaret, nefret söylemi vb.) aykırı olduğu için paylaşılamaz.',
      );
    }

    const supabase = this.supabaseService.getAdminClient();

    // 1. Analizi veritabanına kaydet
    const { data: analysis, error } = await supabase
      .from('analyses')
      .insert({
        title: createAnalysisDto.title,
        author_id: createAnalysisDto.author_id,
        type: createAnalysisDto.type,
        content: createAnalysisDto.content,
        match_id: createAnalysisDto.match_id,
        player_id: createAnalysisDto.player_id,
      })
      .select()
      .single();

    if (error) {
      this.logger.error('Analiz oluşturulurken hata:', error);
      throw new Error(`Analiz oluşturulamadı: ${error.message}`);
    }

    // 2. AI değerlendirmesini asenkron olarak başlat (background job)
    // Hata olsa bile kullanıcıya analiz dönülür, AI puanı sonra eklenir
    this.evaluateAnalysisWithAI(analysis).catch((err) => {
      this.logger.error(`AI değerlendirme hatası (ID: ${analysis.id}):`, err);
    });

    return analysis;
  }

  async getAllAnalyses(sortBy: 'newest' | 'best' = 'newest') {
    const supabase = this.supabaseService.getClient();

    let query = supabase.from('analyses').select(`
        id,
        author_id,
        title,
        type,
        content,
        ai_score,
        ai_feedback,
        community_score,
        created_at,
        users (
          name,
          trust_score,
          badges
        )
      `);

    if (sortBy === 'newest') {
      query = query.order('created_at', { ascending: false });
    } else {
      // En iyi analizler: güven skoru yüksek olanlar (ai_score + community_score ortalaması)
      query = query.order('ai_score', { ascending: false });
    }

    const { data, error } = await query;

    if (error) {
      throw new Error(`Analizler getirilemedi: ${error.message}`);
    }

    // Her analiz için güven skorunu hesapla
    const analysesWithTrustScore = data.map((analysis) => {
      let trustScore = 50; // Varsayılan: Puanlanmamış analizler 50 puandan başlar
      
      if (analysis.ai_score !== null && analysis.community_score !== null) {
        trustScore = (analysis.ai_score + (analysis.community_score * 10)) / 2;
      } else if (analysis.ai_score !== null) {
        trustScore = analysis.ai_score;
      } else if (analysis.community_score !== null) {
        trustScore = analysis.community_score * 10;
      }

      return {
        ...analysis,
        trust_score: trustScore,
      };
    });

    if (sortBy === 'best') {
      // Trust score'a göre azalan sırada sırala
      analysesWithTrustScore.sort((a, b) => b.trust_score - a.trust_score);
    }
    return analysesWithTrustScore;
  }

  async getAnalysisById(id: string) {
    const supabase = this.supabaseService.getClient();

    const { data, error } = await supabase
      .from('analyses')
      .select(
        `
        *,
        users (
          name,
          trust_score,
          badges
        )
      `,
      )
      .eq('id', id)
      .single();

    if (error) {
      throw new Error(`Analiz bulunamadı: ${error.message}`);
    }

    // Güven skorunu hesapla
    let trustScore: number | null = null;
    if (data.ai_score !== null && data.community_score !== null) {
      trustScore = (data.ai_score + (data.community_score * 10)) / 2;
    } else if (data.ai_score !== null) {
      trustScore = data.ai_score;
    } else if (data.community_score !== null) {
      trustScore = data.community_score * 10;
    }

    return {
      ...data,
      trust_score: trustScore,
    };
  }

  async searchAnalyses(query: string, type?: string) {
    const supabase = this.supabaseService.getClient();

    let queryBuilder = supabase.from('analyses').select(`
        id,
        author_id,
        title,
        type,
        content,
        ai_score,
        ai_feedback,
        community_score,
        created_at,
        users (
          name,
          trust_score,
          badges
        )
      `);

    if (query) {
      queryBuilder = queryBuilder.ilike('title', `%${query}%`);
    }

    if (type) {
      queryBuilder = queryBuilder.eq('type', type);
    }

    queryBuilder = queryBuilder.order('created_at', { ascending: false }).limit(50);

    const { data, error } = await queryBuilder;

    if (error) {
      throw new Error(`Arama yapılamadı: ${error.message}`);
    }

    // Her analiz için güven skorunu hesapla
    const analysesWithTrustScore = data.map((analysis) => {
      let trustScore: number | null = null;
      if (analysis.ai_score !== null && analysis.community_score !== null) {
        trustScore = (analysis.ai_score + (analysis.community_score * 10)) / 2;
      } else if (analysis.ai_score !== null) {
        trustScore = analysis.ai_score;
      } else if (analysis.community_score !== null) {
        trustScore = analysis.community_score * 10;
      }

      return {
        ...analysis,
        trust_score: trustScore,
      };
    });

    return analysesWithTrustScore;
  }

  async getAnalysesByAuthor(authorId: string) {
    const supabase = this.supabaseService.getAdminClient();

    const { data, error } = await supabase
      .from('analyses')
      .select(`
        id,
        author_id,
        title,
        type,
        content,
        ai_score,
        ai_feedback,
        community_score,
        created_at,
        users (
          name,
          trust_score,
          badges
        )
      `)
      .eq('author_id', authorId)
      .order('created_at', { ascending: false });

    if (error) {
      throw new Error(`Kullanıcı analizleri getirilemedi: ${error.message}`);
    }

    return data.map((analysis) => {
      let trustScore = 50;
      if (analysis.ai_score !== null && analysis.community_score !== null) {
        trustScore = (analysis.ai_score + (analysis.community_score * 10)) / 2;
      } else if (analysis.ai_score !== null) {
        trustScore = analysis.ai_score;
      } else if (analysis.community_score !== null) {
        trustScore = analysis.community_score * 10;
      }
      return { ...analysis, trust_score: trustScore };
    });
  }

  async rateAnalysis(
    analysisId: string,
    userId: string,
    rateDto: RateAnalysisDto,
  ) {
    const supabase = this.supabaseService.getAdminClient();

    // 1. Analizi kontrol et
    const { data: analysis, error: fetchError } = await supabase
      .from('analyses')
      .select('author_id')
      .eq('id', analysisId)
      .single();

    if (fetchError || !analysis) {
      throw new NotFoundException('Analiz bulunamadı');
    }

    // 2. Sadece analiz sahibi kendi analizine puan verebilir
    if (analysis.author_id !== userId) {
      throw new ForbiddenException(
        'Sadece kendi analizinize puan verebilirsiniz',
      );
    }

    // 3. Puanı güncelle
    const { data, error } = await supabase
      .from('analyses')
      .update({
        user_rating: rateDto.user_rating,
        user_feedback: rateDto.user_feedback || null,
      })
      .eq('id', analysisId)
      .select()
      .single();

    if (error) {
      throw new Error(`Puan güncellenemedi: ${error.message}`);
    }

    return data;
  }

  async evaluateAnalysis(
    analysisId: string,
    userId: string,
    score: number,
  ) {
    const supabase = this.supabaseService.getAdminClient();

    // 1. Analizin varlığını ve yazarını kontrol et
    const { data: analysis, error: fetchError } = await supabase
      .from('analyses')
      .select('author_id')
      .eq('id', analysisId)
      .single();

    if (fetchError || !analysis) {
      throw new NotFoundException('Analiz bulunamadı');
    }

    if (analysis.author_id === userId) {
      throw new ForbiddenException('Kendi analizinize puan veremezsiniz');
    }

    // 2. Değerlendirmeyi kaydet veya güncelle (Upsert)
    const { error: upsertError } = await supabase
      .from('evaluations')
      .upsert({
        analysis_id: analysisId,
        user_id: userId,
        score_1_to_10: score,
      }, { onConflict: 'analysis_id, user_id' });

    if (upsertError) {
      throw new InternalServerErrorException(`Değerlendirme kaydedilemedi: ${upsertError.message}`);
    }

    // 3. Post'un Community Score'unu yeniden hesapla
    // Tüm değerlendirmeleri getirelim
    const { data: evaluations, error: evalError } = await supabase
      .from('evaluations')
      .select(`
        score_1_to_10,
        users ( trust_score )
      `)
      .eq('analysis_id', analysisId);

    if (evalError) {
      this.logger.error('Evaluations fetch error:', evalError);
    }

    let newCommunityScore = 0;
    if (evaluations && evaluations.length > 0) {
      let totalWeightedScore = 0;
      let totalWeight = 0;

      for (const ev of evaluations) {
        // Puan 1-10 arası
        const evScore = ev.score_1_to_10 || 0;
        // Oy verenin güven skoru (yoksa default 50)
        let voterTrust = 50;
        if (ev.users && typeof ev.users === 'object' && 'trust_score' in ev.users) {
           voterTrust = Number(ev.users.trust_score) || 50;
        } else if (Array.isArray(ev.users) && ev.users.length > 0) {
           voterTrust = Number(ev.users[0].trust_score) || 50;
        }
        
        // Ağırlıklı toplama
        totalWeightedScore += evScore * voterTrust;
        totalWeight += voterTrust;
      }

      if (totalWeight > 0) {
        newCommunityScore = totalWeightedScore / totalWeight;
      }
    }

    // Post'un community score'unu güncelle
    await supabase
      .from('analyses')
      .update({ community_score: newCommunityScore })
      .eq('id', analysisId);

    // 4. Yazarın Güven Skorunu (User Trust Score) Yeniden Hesapla
    // Yazarın tüm analizlerini alalım
    const { data: authorAnalyses, error: authorAnError } = await supabase
      .from('analyses')
      .select('ai_score, community_score')
      .eq('author_id', analysis.author_id);

    if (!authorAnError && authorAnalyses) {
      let totalPostTrust = 0;
      let postCount = 0;

      for (const p of authorAnalyses) {
        const ai = p.ai_score;
        const com = p.community_score;
        
        // Sadece en az bir puanı olan analizleri dahil edelim
        if (ai !== null || com !== null) {
          let postTrust = 50; // default
          if (ai !== null && com !== null) {
            postTrust = (ai + (com * 10)) / 2; // com 1-10 arası, ai 1-100 arası
          } else if (ai !== null) {
            postTrust = ai;
          } else if (com !== null) {
            postTrust = com * 10;
          }
          totalPostTrust += postTrust;
          postCount++;
        }
      }

      let newAuthorTrustScore = 50;
      if (postCount > 0) {
        newAuthorTrustScore = totalPostTrust / postCount;
      }

      // Yazarın trust_score'unu güncelle
      await supabase
        .from('users')
        .update({ trust_score: newAuthorTrustScore })
        .eq('id', analysis.author_id);
    }

    return { success: true, newCommunityScore };
  }

  async deleteAnalysis(analysisId: string, userId: string) {
    const supabase = this.supabaseService.getAdminClient();

    // 1. Analizi kontrol et
    const { data: analysis, error: fetchError } = await supabase
      .from('analyses')
      .select('author_id')
      .eq('id', analysisId)
      .single();

    if (fetchError || !analysis) {
      throw new NotFoundException('Analiz bulunamadı');
    }

    // 2. Sadece analiz sahibi silebilir
    if (analysis.author_id !== userId) {
      throw new ForbiddenException('Sadece kendi analizinizi silebilirsiniz');
    }

    // 3. Analizi sil
    const { error } = await supabase
      .from('analyses')
      .delete()
      .eq('id', analysisId);

    if (error) {
      throw new Error(`Analiz silinemedi: ${error.message}`);
    }

    return { success: true, message: 'Analiz başarıyla silindi' };
  }

  private async moderateContentWithAI(title: string, content: string): Promise<boolean> {
    if (!this.groqClient) {
      this.logger.warn('AI moderation skipped (Groq API key missing)');
      return true; // API yoksa geçici olarak izin ver
    }

    try {
      this.logger.log('🛡️ AI moderasyonu yapılıyor...');
      const systemPrompt = `Sen katı bir içerik moderatörüsün. Görevin, kullanıcının girdiği metni incelemek.
Metinde argo, küfür, hakaret, ırkçılık, cinsiyetçilik, nefret söylemi veya yasadışı bir içerik varsa KESİNLİKLE "REJECT" yanıtını dön.
Eğer içerik temizse ve futbol analizi/yorumu sınırları içindeyse "CLEAN" yanıtını dön.
SADECE "CLEAN" VEYA "REJECT" YAZ! Başka hiçbir harf veya noktalama işareti kullanma.`;

      const completion = await this.groqClient.chat.completions.create({
        model: 'llama-3.3-70b-versatile',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: `Başlık: ${title}\n\nİçerik: ${content}` },
        ],
        temperature: 0.1,
        max_tokens: 10,
      });

      const result = completion.choices[0]?.message?.content?.trim().toUpperCase();
      this.logger.log(`🤖 Moderation AI Result: "${result}"`);

      if (result && result.includes('REJECT')) {
        return false;
      }
      return true;
    } catch (error) {
      this.logger.error('Moderation AI error:', error.message);
      return true; // Hata anında sistemi kilitlememek için izin ver
    }
  }

  private async evaluateAnalysisWithAI(analysis: any) {
    // Groq client yoksa çık
    if (!this.groqClient) {
      this.logger.warn(
        `AI değerlendirme atlandı (Groq API key yok): ${analysis.id}`,
      );
      return;
    }

    this.logger.log(`🤖 AI değerlendirmesi başlatılıyor: ${analysis.id}`);

    const supabase = this.supabaseService.getAdminClient();
    let contextText = '';

    try {
      // 1. İlgili gerçek veriyi çek (RAG - Retrieval)
      if (
        (analysis.type === 'pre-match' || analysis.type === 'post-match') &&
        analysis.match_id
      ) {
        const { data: matchData, error } = await supabase
          .from('matches')
          .select('*')
          .eq('id', analysis.match_id)
          .single();

        if (!error && matchData) {
          contextText = `
--- GERÇEK MAÇ VERİSİ (SİSTEM BAĞLAMI) ---
Tarih: ${matchData.date}
Karşılaşma: ${matchData.home_team} vs ${matchData.away_team}
Lig: ${matchData.competition || 'Bilinmiyor'}
Skor: ${matchData.home_score ?? '?'} - ${matchData.away_score ?? '?'}
Maç İstatistikleri: ${JSON.stringify(matchData.stats || {})}
Önemli Olaylar: ${matchData.key_events || 'Mevcut Değil'}
-------------------------------------------
`;
        }
      } else if (analysis.type === 'player' && analysis.player_id) {
        const { data: playerData, error } = await supabase
          .from('players')
          .select(
            `
          *,
          teams (name)
        `,
          )
          .eq('id', analysis.player_id)
          .single();

        if (!error && playerData) {
          contextText = `
--- GERÇEK OYUNCU VERİSİ (SİSTEM BAĞLAMI) ---
Oyuncu Adı: ${playerData.name}
Mevcut Takımı: ${playerData.teams?.name || 'Bilinmiyor'}
Pozisyon: ${playerData.position}
Son Form Durumu: ${playerData.form_rating || 'Bilinmiyor'}
---------------------------------------------
`;
        }
      }

      // 2. İlk istek: Puan al
      const scoreSystemPrompt = `Sen bir futbol analiz değerlendirme uzmanısın. Görevin, kullanıcının yazdığı taktiksel analizi gerçek verilerle karşılaştırarak değerlendirmek.

DEĞERLENDİRME KRİTERLERİ (100 üzerinden):
1. Gerçek Verilerle Tutarlılık (40 puan): Analiz gerçek istatistiklerle ne kadar uyumlu?
2. Taktiksel Derinlik (30 puan): Analiz ne kadar detaylı ve profesyonel?
3. Objektiflik (20 puan): Taraflı mı yoksa objektif mi?
4. Yazım ve Anlatım (10 puan): Dil kullanımı ve akıcılık

ÖNEMLİ KURALLAR:
- Eğer analiz gerçek verilerle çelişiyorsa veya tamamen yanlış bilgiler içeriyorsa 0-30 puan ver
- Eğer analiz gerçek verilere dayanıyor ve tutarlıysa 70-100 puan ver
- Orta seviye analizler 40-70 arası puan alır
- SADECE RAKAM DÖN! Açıklama yapma.

${contextText ? `\n${contextText}` : '\nNot: Bu analiz için gerçek veri bulunamadı, sadece genel kaliteyi değerlendir.'}`;

      // 3. Groq API'ye puan için istek at
      const scoreCompletion = await this.groqClient.chat.completions.create({
        model: 'llama-3.3-70b-versatile',
        messages: [
          { role: 'system', content: scoreSystemPrompt },
          {
            role: 'user',
            content: `Başlık: ${analysis.title}\n\nİçerik: ${analysis.content}`,
          },
        ],
        temperature: 0.1,
        max_tokens: 10,
      });

      const scoreText = scoreCompletion.choices[0]?.message?.content?.trim();
      this.logger.log(`Groq AI Puan Yanıtı: "${scoreText}"`);

      // Yanıttan rakamı ayıkla
      const extractedNumber = scoreText?.match(/\d+/)?.[0];
      const aiValidationScore = extractedNumber
        ? Math.min(100, Math.max(0, parseInt(extractedNumber, 10)))
        : null;

      if (aiValidationScore === null) {
        throw new Error(
          `LLM geçerli bir rakam dönmedi. Gelen yanıt: ${scoreText}`,
        );
      }

      // 4. İkinci istek: Yorum al
      const feedbackSystemPrompt = `Sen profesyonel bir futbol analisti ve yorumcususun. Kullanıcının yazdığı analizi değerlendirip 3-5 cümlelik kısa ve öz bir yorum yap.

YORUM KURALLARI:
- 3-5 cümle olmalı (çok uzun olma)
- Analizin güçlü ve zayıf yönlerini belirt
- Yapıcı ve profesyonel ol
- Türkçe yaz
- Gerçek verilerle tutarlılığını değerlendir

${contextText ? `\n${contextText}` : '\nNot: Bu analiz için gerçek veri bulunamadı, sadece genel kaliteyi değerlendir.'}`;

      const feedbackCompletion = await this.groqClient.chat.completions.create({
        model: 'llama-3.3-70b-versatile',
        messages: [
          { role: 'system', content: feedbackSystemPrompt },
          {
            role: 'user',
            content: `Başlık: ${analysis.title}\n\nİçerik: ${analysis.content}\n\nVerdiğim Puan: ${aiValidationScore}/100`,
          },
        ],
        temperature: 0.7,
        max_tokens: 400,
      });

      const aiFeedback = feedbackCompletion.choices[0]?.message?.content?.trim();
      this.logger.log(`Groq AI Yorum: "${aiFeedback?.substring(0, 100)}..."`);

      // 5. Analizi hem score hem de feedback ile güncelle
      const { error: updateError } = await supabase
        .from('analyses')
        .update({ 
          ai_score: aiValidationScore,
          ai_feedback: aiFeedback || null,
        })
        .eq('id', analysis.id);

      if (updateError) {
        // Eğer veritabanında henüz ai_feedback kolonu yoksa (migration yapılmamışsa),
        // sadece ai_score güncelleyerek fallback yap.
        if (updateError.message.includes('ai_feedback') && updateError.message.includes('schema cache')) {
          this.logger.warn(`ai_feedback kolonu bulunamadı, sadece ai_score güncelleniyor. Lütfen SQL migration'ı çalıştırın!`);
          
          const { error: fallbackError } = await supabase
            .from('analyses')
            .update({ 
              ai_score: aiValidationScore,
            })
            .eq('id', analysis.id);
            
          if (fallbackError) {
             throw new Error(`ai_score güncellenirken hata (fallback): ${fallbackError.message}`);
          }
        } else {
          throw new Error(
            `ai_score ve ai_feedback güncellenirken hata: ${updateError.message}`,
          );
        }
      }

      this.logger.log(
        `✅ Analiz AI skoru ve yorumu güncellendi: ${analysis.id} -> ${aiValidationScore}/100`,
      );

      // Yazarın Güven Skorunu (User Trust Score) Yeniden Hesapla
      const { data: authorAnalyses, error: authorAnError } = await supabase
        .from('analyses')
        .select('ai_score, community_score')
        .eq('author_id', analysis.author_id);

      if (!authorAnError && authorAnalyses) {
        let totalPostTrust = 0;
        let postCount = 0;

        for (const p of authorAnalyses) {
          const ai = p.ai_score;
          const com = p.community_score;
          
          if (ai !== null || com !== null) {
            let postTrust = 50;
            if (ai !== null && com !== null) {
              postTrust = (ai + (com * 10)) / 2;
            } else if (ai !== null) {
              postTrust = ai;
            } else if (com !== null) {
              postTrust = com * 10;
            }
            totalPostTrust += postTrust;
            postCount++;
          }
        }

        let newAuthorTrustScore = 50;
        if (postCount > 0) {
          newAuthorTrustScore = totalPostTrust / postCount;
        }

        await supabase
          .from('users')
          .update({ trust_score: newAuthorTrustScore })
          .eq('id', analysis.author_id);
          
        this.logger.log(`Yazar güven skoru güncellendi: ${newAuthorTrustScore}`);
      }
    } catch (error) {
      this.logger.error(
        `❌ AI değerlendirme hatası (ID: ${analysis.id}):`,
        error.message,
      );
      // Hata fırlat ama kullanıcıya analiz zaten dönmüş olduğu için sorun yok
      throw error;
    }
  }
}
