-- Analyses tablosuna ai_feedback kolonu ekle
-- AI'ın analiz hakkındaki yorumu

ALTER TABLE public.analyses 
ADD COLUMN IF NOT EXISTS ai_feedback TEXT DEFAULT NULL;

COMMENT ON COLUMN public.analyses.ai_feedback IS 'AI tarafından yapılan 3-5 cümlelik değerlendirme yorumu';
