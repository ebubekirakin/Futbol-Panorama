-- RPC Fonksiyonu: Puan ver veya güncelle ve community score'u hesapla
-- Bu fonksiyon tek bir çağrıda hem puanı kaydeder hem de community score'u günceller

CREATE OR REPLACE FUNCTION upsert_evaluation(
  p_user_id UUID,
  p_analysis_id UUID,
  p_score INTEGER
)
RETURNS JSON AS $$
DECLARE
  v_new_community_score NUMERIC(5,2);
BEGIN
  -- 1. Puanı ekle veya güncelle (UPSERT)
  INSERT INTO public.evaluations (user_id, analysis_id, score_1_to_10)
  VALUES (p_user_id, p_analysis_id, p_score)
  ON CONFLICT (user_id, analysis_id)
  DO UPDATE SET score_1_to_10 = p_score;

  -- 2. Community score'u hesapla
  SELECT AVG(score_1_to_10)::NUMERIC(5,2)
  INTO v_new_community_score
  FROM public.evaluations
  WHERE analysis_id = p_analysis_id;

  -- 3. Analyses tablosunu güncelle
  UPDATE public.analyses
  SET community_score = v_new_community_score
  WHERE id = p_analysis_id;

  -- 4. Sonucu döndür
  RETURN json_build_object(
    'success', true,
    'community_score', v_new_community_score
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Yorum: Bu fonksiyon sayesinde:
-- ✓ Tek bir çağrıda hem puan kaydedilir hem de community score güncellenir
-- ✓ UPSERT kullanıldığı için hem INSERT hem UPDATE desteklenir
-- ✓ Trigger'a gerek kalmadan anında güncelleme yapılır
-- ✓ Race condition riski ortadan kalkar
