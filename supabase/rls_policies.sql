-- ==========================================
-- ROW LEVEL SECURITY (RLS) POLİTİKALARI
-- ==========================================
-- Bu dosya tüm tabloların güvenlik politikalarını içerir

-- ==========================================
-- ANALYSES TABLOSU
-- ==========================================
ALTER TABLE public.analyses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Analizleri herkes görebilir" ON public.analyses;
CREATE POLICY "Analizleri herkes görebilir" ON public.analyses
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Kullanıcılar kendi analizlerini ekleyebilir" ON public.analyses;
CREATE POLICY "Kullanıcılar kendi analizlerini ekleyebilir" ON public.analyses
  FOR INSERT WITH CHECK (auth.uid() = author_id);

DROP POLICY IF EXISTS "Kullanıcılar kendi analizlerini güncelleyebilir" ON public.analyses;
CREATE POLICY "Kullanıcılar kendi analizlerini güncelleyebilir" ON public.analyses
  FOR UPDATE USING (auth.uid() = author_id);

DROP POLICY IF EXISTS "Kullanıcılar kendi analizlerini silebilir" ON public.analyses;
CREATE POLICY "Kullanıcılar kendi analizlerini silebilir" ON public.analyses
  FOR DELETE USING (auth.uid() = author_id);

-- ==========================================
-- EVALUATIONS TABLOSU (PUANLAMA)
-- ==========================================
ALTER TABLE public.evaluations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Herkes puanları görebilir" ON public.evaluations;
CREATE POLICY "Herkes puanları görebilir" ON public.evaluations
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Kullanıcılar puan verebilir" ON public.evaluations;
CREATE POLICY "Kullanıcılar puan verebilir" ON public.evaluations
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND
    auth.uid() IS NOT NULL AND
    -- Kendi analizine puan veremez kontrolü
    NOT EXISTS (
      SELECT 1 FROM public.analyses 
      WHERE id = analysis_id AND author_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Kullanıcılar kendi puanlarını güncelleyebilir" ON public.evaluations;
CREATE POLICY "Kullanıcılar kendi puanlarını güncelleyebilir" ON public.evaluations
  FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Kullanıcılar kendi puanlarını silebilir" ON public.evaluations;
CREATE POLICY "Kullanıcılar kendi puanlarını silebilir" ON public.evaluations
  FOR DELETE USING (auth.uid() = user_id);

-- ==========================================
-- USERS TABLOSU (PROFİLLER)
-- ==========================================
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Herkes kullanıcı profillerini görebilir" ON public.users;
CREATE POLICY "Herkes kullanıcı profillerini görebilir" ON public.users
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Kullanıcılar kendi profillerini güncelleyebilir" ON public.users;
CREATE POLICY "Kullanıcılar kendi profillerini güncelleyebilir" ON public.users
  FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Yeni kullanıcılar profil oluşturabilir" ON public.users;
CREATE POLICY "Yeni kullanıcılar profil oluşturabilir" ON public.users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- ==========================================
-- COMMENTS TABLOSU (YORUMLAR)
-- ==========================================
-- Not: Önce comments tablosunu oluşturun (10_create_comments_table.sql)
-- Sonra bu kısmı çalıştırın

DO $$ 
BEGIN
  IF EXISTS (SELECT FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'comments') THEN
    ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

    DROP POLICY IF EXISTS "Herkes yorumları görebilir" ON public.comments;
    CREATE POLICY "Herkes yorumları görebilir" ON public.comments
      FOR SELECT USING (true);

    DROP POLICY IF EXISTS "Kullanıcılar yorum yapabilir" ON public.comments;
    CREATE POLICY "Kullanıcılar yorum yapabilir" ON public.comments
      FOR INSERT WITH CHECK (
        auth.uid() = author_id AND
        auth.uid() IS NOT NULL
      );

    DROP POLICY IF EXISTS "Kullanıcılar kendi yorumlarını güncelleyebilir" ON public.comments;
    CREATE POLICY "Kullanıcılar kendi yorumlarını güncelleyebilir" ON public.comments
      FOR UPDATE USING (auth.uid() = author_id);

    DROP POLICY IF EXISTS "Kullanıcılar kendi yorumlarını silebilir" ON public.comments;
    CREATE POLICY "Kullanıcılar kendi yorumlarını silebilir" ON public.comments
      FOR DELETE USING (auth.uid() = author_id);
  END IF;
END $$;
