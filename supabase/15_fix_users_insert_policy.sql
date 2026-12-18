-- Users tablosu INSERT policy'sini düzelt
-- Authenticated users may create only their own profile. The server-side
-- service_role bypasses RLS by design and must never be exposed to clients.

DROP POLICY IF EXISTS "Yeni kullanıcılar profil oluşturabilir" ON public.users;
CREATE POLICY "Yeni kullanıcılar profil oluşturabilir" ON public.users
  FOR INSERT WITH CHECK (
    auth.uid() = id
  );
