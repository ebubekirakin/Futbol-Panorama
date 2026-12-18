-- Futbol Panorama Database Schema
-- Bu SQL dosyasını Supabase SQL Editor'de çalıştırın

-- Users tablosu (Supabase auth.users ile ilişkili)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  trust_score NUMERIC DEFAULT 50,
  badges TEXT[] DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Analyses tablosu
CREATE TABLE IF NOT EXISTS public.analyses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  author_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('pre-match', 'post-match', 'player')),
  content TEXT NOT NULL,
  ai_score NUMERIC,
  community_score NUMERIC DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Comments tablosu
CREATE TABLE IF NOT EXISTS public.comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  analysis_id UUID NOT NULL REFERENCES public.analyses(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- İndeksler (Performans için)
CREATE INDEX IF NOT EXISTS idx_analyses_author_id ON public.analyses(author_id);
CREATE INDEX IF NOT EXISTS idx_analyses_created_at ON public.analyses(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_analyses_type ON public.analyses(type);
CREATE INDEX IF NOT EXISTS idx_analyses_community_score ON public.analyses(community_score DESC);
CREATE INDEX IF NOT EXISTS idx_comments_analysis_id ON public.comments(analysis_id);
CREATE INDEX IF NOT EXISTS idx_comments_author_id ON public.comments(author_id);

-- Row Level Security (RLS) Politikaları

-- Users tablosu RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view all profiles" 
  ON public.users FOR SELECT 
  USING (true);

CREATE POLICY "Users can update own profile" 
  ON public.users FOR UPDATE 
  USING (auth.uid() = id);

-- Analyses tablosu RLS
ALTER TABLE public.analyses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view analyses" 
  ON public.analyses FOR SELECT 
  USING (true);

CREATE POLICY "Authenticated users can create analyses" 
  ON public.analyses FOR INSERT 
  WITH CHECK (auth.uid() = author_id);

CREATE POLICY "Users can update own analyses" 
  ON public.analyses FOR UPDATE 
  USING (auth.uid() = author_id);

CREATE POLICY "Users can delete own analyses" 
  ON public.analyses FOR DELETE 
  USING (auth.uid() = author_id);

-- Comments tablosu RLS
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view comments" 
  ON public.comments FOR SELECT 
  USING (true);

CREATE POLICY "Authenticated users can create comments" 
  ON public.comments FOR INSERT 
  WITH CHECK (auth.uid() = author_id);

CREATE POLICY "Users can delete own comments" 
  ON public.comments FOR DELETE 
  USING (auth.uid() = author_id);

-- Trigger: Yeni kullanıcı kaydında otomatik users tablosuna ekleme
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, name, trust_score, badges)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'name', 'Anonim Kullanıcı'),
    50,
    '{}'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger'ı auth.users tablosuna bağla
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger: updated_at otomatik güncelleme
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_updated_at_users ON public.users;
CREATE TRIGGER set_updated_at_users
  BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_analyses ON public.analyses;
CREATE TRIGGER set_updated_at_analyses
  BEFORE UPDATE ON public.analyses
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Örnek veri (Test için - isteğe bağlı)
-- NOT: Bu kısmı production'da çalıştırmayın!

-- INSERT INTO public.users (id, name, trust_score, badges) VALUES
--   ('00000000-0000-0000-0000-000000000001', 'Ahmet Yılmaz', 85, ARRAY['Uzman Analist']),
--   ('00000000-0000-0000-0000-000000000002', 'Mehmet Demir', 72, ARRAY['Yeni Yetenek']);

-- INSERT INTO public.analyses (title, author_id, type, content, ai_score, community_score) VALUES
--   ('Bayern Münih Taktik Analizi', '00000000-0000-0000-0000-000000000001', 'pre-match', 
--    'Bayern Münih''in 4-2-3-1 dizilişi...', 88, 4.5),
--   ('Messi Performans Değerlendirmesi', '00000000-0000-0000-0000-000000000002', 'player',
--    'Messi''nin son 5 maçtaki performansı...', 92, 4.8);
