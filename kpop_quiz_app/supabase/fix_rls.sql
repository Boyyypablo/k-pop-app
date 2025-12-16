-- ============================================
-- FIX: Corrigir políticas RLS para a tabela users
-- Execute este script no SQL Editor do Supabase
-- ============================================

-- Remover políticas existentes
DROP POLICY IF EXISTS "Users podem inserir seu próprio perfil" ON public.users;
DROP POLICY IF EXISTS "Users podem ver todos os perfis" ON public.users;
DROP POLICY IF EXISTS "Users podem atualizar seu próprio perfil" ON public.users;

-- Recriar políticas corrigidas

-- Permitir que qualquer pessoa autenticada veja os perfis (para ranking)
CREATE POLICY "Perfis são públicos para leitura" ON public.users
    FOR SELECT USING (true);

-- Permitir que o próprio usuário atualize seu perfil
CREATE POLICY "Usuário pode atualizar próprio perfil" ON public.users
    FOR UPDATE USING (auth.uid() = id);

-- Permitir inserção via trigger (service role) - política mais permissiva
CREATE POLICY "Permitir inserção de perfil" ON public.users
    FOR INSERT WITH CHECK (true);

-- Verificar se a função do trigger existe e recriá-la
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER 
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.users (id, email, username, total_score, games_played, correct_answers, created_at)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'username', 'Player' || substr(NEW.id::text, 1, 8)),
        0,
        0,
        0,
        NOW()
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Recriar o trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Mensagem de sucesso
SELECT 'Políticas RLS corrigidas com sucesso!' as status;

