-- Users tablosuna last_name_change kolonu ekle
-- İsim değişikliği spam önleme için

ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS last_name_change TIMESTAMPTZ DEFAULT NULL;

COMMENT ON COLUMN public.users.last_name_change IS 'Son isim değişikliği tarihi (30 gün kuralı için)';
