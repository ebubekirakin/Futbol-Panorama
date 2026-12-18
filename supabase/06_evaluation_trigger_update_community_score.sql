-- Trigger: Kullanıcı puanı verildiğinde community_score'u otomatik güncelle
-- Bu trigger evaluations tablosuna her INSERT/UPDATE/DELETE olduğunda çalışır

CREATE OR REPLACE FUNCTION update_community_score()
RETURNS TRIGGER AS $$
DECLARE
  affected_analysis_id UUID;
BEGIN
  -- Etkilenen analysis_id'yi belirle
  IF TG_OP = 'DELETE' THEN
    affected_analysis_id := OLD.analysis_id;
  ELSE
    affected_analysis_id := NEW.analysis_id;
  END IF;

  -- O analizin tüm puanlarının ortalamasını hesapla ve güncelle
  UPDATE public.analyses
  SET community_score = (
    SELECT AVG(score_1_to_10)::NUMERIC(5,2)
    FROM public.evaluations
    WHERE analysis_id = affected_analysis_id
  )
  WHERE id = affected_analysis_id;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  ELSE
    RETURN NEW;
  END IF;
END;
$$ LANGUAGE plpgsql;

-- Trigger'ı oluştur
DROP TRIGGER IF EXISTS trigger_update_community_score ON public.evaluations;

CREATE TRIGGER trigger_update_community_score
AFTER INSERT OR UPDATE OR DELETE ON public.evaluations
FOR EACH ROW
EXECUTE FUNCTION update_community_score();

-- Yorum: Bu trigger sayesinde her puan verildiğinde, güncellendiğinde veya silindiğinde
-- ilgili analizin community_score'u otomatik olarak yeniden hesaplanır.
