-- =====================================================
-- Script para configurar Storage de Avatares no Supabase
-- Execute este script no SQL Editor do Supabase
-- =====================================================

-- 1. Criar bucket para avatares (se não existir)
-- NOTA: Isso deve ser feito manualmente no Dashboard do Supabase:
-- Storage -> New Bucket -> Nome: "avatars" -> Public: true

-- 2. Políticas de acesso para o bucket "avatars"

-- Permitir que qualquer pessoa veja as imagens (público)
CREATE POLICY "Avatares são públicos" ON storage.objects
  FOR SELECT
  USING (bucket_id = 'avatars');

-- Permitir que usuários autenticados façam upload de suas próprias imagens
CREATE POLICY "Usuários podem fazer upload de seu avatar" ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Permitir que usuários atualizem suas próprias imagens
CREATE POLICY "Usuários podem atualizar seu avatar" ON storage.objects
  FOR UPDATE
  USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Permitir que usuários deletem suas próprias imagens
CREATE POLICY "Usuários podem deletar seu avatar" ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- =====================================================
-- INSTRUÇÕES MANUAIS:
-- =====================================================
-- 
-- 1. Vá para o Dashboard do Supabase
-- 2. Clique em "Storage" no menu lateral
-- 3. Clique em "New Bucket"
-- 4. Configure:
--    - Name: avatars
--    - Public bucket: ATIVADO (toggle para verde)
-- 5. Clique em "Create bucket"
-- 6. Volte ao SQL Editor e execute este script
--
-- =====================================================



