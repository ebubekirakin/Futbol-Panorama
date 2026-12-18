-- Trigger: Kullanıcının trust_score'unu otomatik hesapla
-- Kullanıcının tüm analizlerinin güven skorlarının ortalamasını alır

CREATE OR REPLACE FUNCTION update_user_trust_score()
RETURNS TRIGGER AS $$
DECLARE
  v_author_id UUID;
  v_new_trust_score NUMERIC(5,2);
BEGIN
  -- Hangi kullanıcının analizini güncellediğimizi bul
  v_author_id := COALESCE(NEW.author_id, OLD.author_id);
  
  -- O kullanıcının tüm analizlerinin güven skorlarının ortalamasını hesapla
  -- Güven skoru = (ai_score + community_score) / 2
  SELECT AVG(
    CASE 
      WHEN ai_score IS NOT NULL AND community_score IS NOT NULL THEN 
        (ai_score + community_score) / 2.0
      WHEN ai_score IS NOT NULL THEN 
        ai_score
      WHEN community_score IS NOT NULL THEN 
        community_score
      ELSE 
        NULL
    END
  )::NUMERIC(5,2)
  INTO v_new_trust_score
  FROM public.analyses
  WHERE author_id = v_author_id
    AND (ai_score IS NOT NULL OR community_score IS NOT NULL);
  
  -- Kullanıcının trust_score'unu güncelle
  UPDATE public.users
  SET trust_score = COALESCE(v_new_trust_score, 0.0)
  WHERE id = v_author_id;
  
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger'ı oluştur
DROP TRIGGER IF EXISTS trigger_update_user_trust_score ON public.analyses;

CREATE TRIGGER trigger_update_user_trust_score
AFTER INSERT OR UPDATE OF ai_score, community_score ON public.analyses
FOR EACH ROW
EXECUTE FUNCTION update_user_trust_score();

-- Yorum: Bu trigger sayesinde bir analizin ai_score veya community_score'u güncellendiğinde
-- o yazarın trust_score'u otomatik olarak yeniden hesaplanır.
