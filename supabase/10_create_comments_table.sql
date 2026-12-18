-- Comments Tablosu Oluşturma
-- Kullanıcılar analizlere yorum yapabilir

CREATE TABLE IF NOT EXISTS public.comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  analysis_id UUID NOT NULL,
  author_id UUID NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),

  -- Foreign Key İlişkisi 1: analysis_id -> analyses(id)
  CONSTRAINT fk_comments_analysis 
    FOREIGN KEY (analysis_id) 
    REFERENCES public.analyses (id) 
    ON DELETE CASCADE,

  -- Foreign Key İlişkisi 2: author_id -> users(id)
  CONSTRAINT fk_comments_author 
    FOREIGN KEY (author_id) 
    REFERENCES public.users (id) 
    ON DELETE CASCADE
);

-- Index oluştur (performans için)
CREATE INDEX IF NOT EXISTS idx_comments_analysis ON public.comments(analysis_id);
CREATE INDEX IF NOT EXISTS idx_comments_author ON public.comments(author_id);

-- Yorum: Bu tablo analizlere yapılan yorumları saklar
