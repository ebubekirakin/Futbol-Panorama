-- Keep row-level security enabled. Backend operations must use the service_role
-- key only on the server; Supabase bypasses RLS for that role automatically.

-- Analyses tablosu için INSERT policy'sini genişlet
DROP POLICY IF EXISTS "Kullanıcılar kendi analizlerini ekleyebilir" ON public.analyses;
CREATE POLICY "Kullanıcılar kendi analizlerini ekleyebilir" ON public.analyses
  FOR INSERT WITH CHECK (
    auth.uid() = author_id
  );

-- Analyses UPDATE policy'sini genişlet (AI score için)
DROP POLICY IF EXISTS "Backend can update ai_score" ON public.analyses;
CREATE POLICY "Backend can update ai_score" ON public.analyses
  FOR UPDATE TO authenticated
  USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);
