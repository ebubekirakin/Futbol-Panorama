const { NestFactory } = require('@nestjs/core');
const { AppModule } = require('./dist/app.module');
const { AnalysesService } = require('./dist/modules/analyses/analyses.service');

async function fix() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const service = app.get(AnalysesService);
  
  // Sadece evaluateAnalysis methodunu kullanarak rastgele bir postunu tetikleyip güven skorunu güncelletebiliriz
  // Veya supabase ile direkt güncelleyelim.
  const supabase = service.supabaseService.getAdminClient();
  const author_id = '24200d84-63cd-4ec8-810c-427af5ca6c8a'; // qaz'ın ID'si
  
  const { data: authorAnalyses, error: authorAnError } = await supabase
        .from('analyses')
        .select('ai_score, community_score')
        .eq('author_id', author_id);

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
          .eq('id', author_id);
          
        console.log(`Yazar güven skoru güncellendi: ${newAuthorTrustScore}`);
      }
      
  await app.close();
}
fix().catch(console.error);
