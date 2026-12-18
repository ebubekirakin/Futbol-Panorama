-- Backend service_role için RLS bypass policy
-- Backend'den gelen istekler için özel policy

-- Analyses tablosu için service_role bypass
DROP POLICY IF EXISTS "Service role can insert analyses" ON public.analyses;
CREATE POLICY "Service role can insert analyses" ON public.analyses
  FOR INSERT 
  TO service_role
  WITH CHECK (true);

DROP POLICY IF EXISTS "Service role can update analyses" ON public.analyses;
CREATE POLICY "Service role can update analyses" ON public.analyses
  FOR UPDATE
  TO service_role
  USING (true);

-- Comments tablosu için service_role bypass
DROP POLICY IF EXISTS "Service role can insert comments" ON public.comments;
CREATE POLICY "Service role can insert comments" ON public.comments
  FOR INSERT 
  TO service_role
  WITH CHECK (true);

DROP POLICY IF EXISTS "Service role can delete comments" ON public.comments;
CREATE POLICY "Service role can delete comments" ON public.comments
  FOR DELETE
  TO service_role
  USING (true);
