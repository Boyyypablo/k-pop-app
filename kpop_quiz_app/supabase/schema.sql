-- ============================================
-- K-POP QUIZ APP - Supabase Database Schema
-- ============================================
-- Execute este script no SQL Editor do Supabase
-- para criar todas as tabelas necessárias.
-- ============================================

-- Habilitar UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- TABELA: users (Perfil dos usuários)
-- ============================================
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username TEXT UNIQUE,
    email TEXT,
    avatar_url TEXT,
    total_score INTEGER DEFAULT 0,
    games_played INTEGER DEFAULT 0,
    correct_answers INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS (Row Level Security)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança para users
CREATE POLICY "Users podem ver todos os perfis" ON public.users
    FOR SELECT USING (true);

CREATE POLICY "Users podem atualizar seu próprio perfil" ON public.users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users podem inserir seu próprio perfil" ON public.users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- ============================================
-- TABELA: categories (Categorias de perguntas)
-- ============================================
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon_url TEXT,
    color TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança para categories (leitura pública)
CREATE POLICY "Categories são públicas para leitura" ON public.categories
    FOR SELECT USING (true);

-- ============================================
-- TABELA: questions (Perguntas do quiz)
-- ============================================
CREATE TABLE IF NOT EXISTS public.questions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES public.categories(id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    difficulty TEXT NOT NULL CHECK (difficulty IN ('easy', 'medium', 'hard')),
    question_type TEXT NOT NULL CHECK (question_type IN ('multiple_choice', 'guess_song', 'guess_artist', 'trivia')),
    media_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança para questions (leitura pública)
CREATE POLICY "Questions são públicas para leitura" ON public.questions
    FOR SELECT USING (true);

-- ============================================
-- TABELA: answers (Respostas das perguntas)
-- ============================================
CREATE TABLE IF NOT EXISTS public.answers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    question_id UUID REFERENCES public.questions(id) ON DELETE CASCADE,
    answer_text TEXT NOT NULL,
    is_correct BOOLEAN NOT NULL DEFAULT false
);

-- Habilitar RLS
ALTER TABLE public.answers ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança para answers (leitura pública)
CREATE POLICY "Answers são públicas para leitura" ON public.answers
    FOR SELECT USING (true);

-- ============================================
-- TABELA: game_sessions (Sessões de jogo)
-- ============================================
CREATE TABLE IF NOT EXISTS public.game_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    category_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
    score INTEGER NOT NULL DEFAULT 0,
    correct_answers INTEGER NOT NULL DEFAULT 0,
    total_questions INTEGER NOT NULL DEFAULT 0,
    game_mode TEXT NOT NULL CHECK (game_mode IN ('quiz', 'guess_song', 'guess_artist', 'daily_challenge')),
    played_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS
ALTER TABLE public.game_sessions ENABLE ROW LEVEL SECURITY;

-- Políticas de segurança para game_sessions
CREATE POLICY "Users podem ver suas próprias sessões" ON public.game_sessions
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users podem inserir suas próprias sessões" ON public.game_sessions
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================
-- ÍNDICES para melhor performance
-- ============================================
CREATE INDEX IF NOT EXISTS idx_questions_category ON public.questions(category_id);
CREATE INDEX IF NOT EXISTS idx_questions_difficulty ON public.questions(difficulty);
CREATE INDEX IF NOT EXISTS idx_questions_type ON public.questions(question_type);
CREATE INDEX IF NOT EXISTS idx_answers_question ON public.answers(question_id);
CREATE INDEX IF NOT EXISTS idx_game_sessions_user ON public.game_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_users_score ON public.users(total_score DESC);

-- ============================================
-- DADOS INICIAIS: Categorias
-- ============================================
INSERT INTO public.categories (name, description, color) VALUES
    ('BTS', 'Perguntas sobre o grupo BTS', '#9933FF'),
    ('BLACKPINK', 'Perguntas sobre o grupo BLACKPINK', '#FF1493'),
    ('TWICE', 'Perguntas sobre o grupo TWICE', '#FF6B81'),
    ('EXO', 'Perguntas sobre o grupo EXO', '#C0C0C0'),
    ('NCT', 'Perguntas sobre o grupo NCT', '#00FF7F'),
    ('SEVENTEEN', 'Perguntas sobre o grupo SEVENTEEN', '#FFB6C1'),
    ('Stray Kids', 'Perguntas sobre o grupo Stray Kids', '#FF0000'),
    ('ITZY', 'Perguntas sobre o grupo ITZY', '#FF69B4'),
    ('aespa', 'Perguntas sobre o grupo aespa', '#7B68EE'),
    ('NewJeans', 'Perguntas sobre o grupo NewJeans', '#87CEEB'),
    ('LE SSERAFIM', 'Perguntas sobre o grupo LE SSERAFIM', '#000080'),
    ('IVE', 'Perguntas sobre o grupo IVE', '#FF1493'),
    ('História do K-pop', 'Perguntas sobre a história do K-pop', '#FFD700'),
    ('Curiosidades Gerais', 'Curiosidades diversas sobre K-pop', '#00CED1')
ON CONFLICT (name) DO NOTHING;

-- ============================================
-- DADOS INICIAIS: Perguntas de exemplo
-- ============================================

-- BTS Questions
WITH bts_cat AS (SELECT id FROM public.categories WHERE name = 'BTS')
INSERT INTO public.questions (category_id, question_text, difficulty, question_type)
SELECT bts_cat.id, q.question_text, q.difficulty, q.question_type
FROM bts_cat, (VALUES
    ('Qual é o nome do fandom oficial do BTS?', 'easy', 'multiple_choice'),
    ('Em que ano o BTS debutou?', 'easy', 'multiple_choice'),
    ('Qual é a música de debut do BTS?', 'medium', 'multiple_choice'),
    ('Quantos membros tem o BTS?', 'easy', 'multiple_choice'),
    ('Qual membro do BTS é conhecido como o "Golden Maknae"?', 'easy', 'multiple_choice')
) AS q(question_text, difficulty, question_type);

-- BLACKPINK Questions
WITH bp_cat AS (SELECT id FROM public.categories WHERE name = 'BLACKPINK')
INSERT INTO public.questions (category_id, question_text, difficulty, question_type)
SELECT bp_cat.id, q.question_text, q.difficulty, q.question_type
FROM bp_cat, (VALUES
    ('Em que ano o BLACKPINK debutou?', 'easy', 'multiple_choice'),
    ('Qual é o nome do fandom do BLACKPINK?', 'easy', 'multiple_choice'),
    ('Qual é a música de debut do BLACKPINK?', 'medium', 'multiple_choice'),
    ('Qual membro do BLACKPINK é australiana?', 'easy', 'multiple_choice'),
    ('Quantas integrantes tem o BLACKPINK?', 'easy', 'multiple_choice')
) AS q(question_text, difficulty, question_type);

-- Answers for BTS questions
INSERT INTO public.answers (question_id, answer_text, is_correct)
SELECT q.id, a.answer_text, a.is_correct
FROM public.questions q
JOIN public.categories c ON q.category_id = c.id
CROSS JOIN LATERAL (
    VALUES
    -- Answers for "Qual é o nome do fandom oficial do BTS?"
    (CASE WHEN q.question_text = 'Qual é o nome do fandom oficial do BTS?' THEN 'ARMY' END, true),
    (CASE WHEN q.question_text = 'Qual é o nome do fandom oficial do BTS?' THEN 'BLINK' END, false),
    (CASE WHEN q.question_text = 'Qual é o nome do fandom oficial do BTS?' THEN 'ONCE' END, false),
    (CASE WHEN q.question_text = 'Qual é o nome do fandom oficial do BTS?' THEN 'EXO-L' END, false),
    -- Answers for "Em que ano o BTS debutou?"
    (CASE WHEN q.question_text = 'Em que ano o BTS debutou?' THEN '2013' END, true),
    (CASE WHEN q.question_text = 'Em que ano o BTS debutou?' THEN '2012' END, false),
    (CASE WHEN q.question_text = 'Em que ano o BTS debutou?' THEN '2014' END, false),
    (CASE WHEN q.question_text = 'Em que ano o BTS debutou?' THEN '2015' END, false),
    -- Answers for "Qual é a música de debut do BTS?"
    (CASE WHEN q.question_text = 'Qual é a música de debut do BTS?' THEN 'No More Dream' END, true),
    (CASE WHEN q.question_text = 'Qual é a música de debut do BTS?' THEN 'Boy In Luv' END, false),
    (CASE WHEN q.question_text = 'Qual é a música de debut do BTS?' THEN 'Danger' END, false),
    (CASE WHEN q.question_text = 'Qual é a música de debut do BTS?' THEN 'Dope' END, false),
    -- Answers for "Quantos membros tem o BTS?"
    (CASE WHEN q.question_text = 'Quantos membros tem o BTS?' THEN '7' END, true),
    (CASE WHEN q.question_text = 'Quantos membros tem o BTS?' THEN '6' END, false),
    (CASE WHEN q.question_text = 'Quantos membros tem o BTS?' THEN '8' END, false),
    (CASE WHEN q.question_text = 'Quantos membros tem o BTS?' THEN '5' END, false),
    -- Answers for Golden Maknae
    (CASE WHEN q.question_text LIKE '%Golden Maknae%' THEN 'Jungkook' END, true),
    (CASE WHEN q.question_text LIKE '%Golden Maknae%' THEN 'V' END, false),
    (CASE WHEN q.question_text LIKE '%Golden Maknae%' THEN 'Jimin' END, false),
    (CASE WHEN q.question_text LIKE '%Golden Maknae%' THEN 'Jin' END, false)
) AS a(answer_text, is_correct)
WHERE c.name = 'BTS' AND a.answer_text IS NOT NULL;

-- Answers for BLACKPINK questions
INSERT INTO public.answers (question_id, answer_text, is_correct)
SELECT q.id, a.answer_text, a.is_correct
FROM public.questions q
JOIN public.categories c ON q.category_id = c.id
CROSS JOIN LATERAL (
    VALUES
    -- Answers for "Em que ano o BLACKPINK debutou?"
    (CASE WHEN q.question_text = 'Em que ano o BLACKPINK debutou?' THEN '2016' END, true),
    (CASE WHEN q.question_text = 'Em que ano o BLACKPINK debutou?' THEN '2015' END, false),
    (CASE WHEN q.question_text = 'Em que ano o BLACKPINK debutou?' THEN '2017' END, false),
    (CASE WHEN q.question_text = 'Em que ano o BLACKPINK debutou?' THEN '2018' END, false),
    -- Answers for fandom name
    (CASE WHEN q.question_text LIKE '%nome do fandom do BLACKPINK%' THEN 'BLINK' END, true),
    (CASE WHEN q.question_text LIKE '%nome do fandom do BLACKPINK%' THEN 'ARMY' END, false),
    (CASE WHEN q.question_text LIKE '%nome do fandom do BLACKPINK%' THEN 'ONCE' END, false),
    (CASE WHEN q.question_text LIKE '%nome do fandom do BLACKPINK%' THEN 'MIDZY' END, false),
    -- Answers for debut song
    (CASE WHEN q.question_text LIKE '%música de debut do BLACKPINK%' THEN 'Boombayah / Whistle' END, true),
    (CASE WHEN q.question_text LIKE '%música de debut do BLACKPINK%' THEN 'DDU-DU DDU-DU' END, false),
    (CASE WHEN q.question_text LIKE '%música de debut do BLACKPINK%' THEN 'Kill This Love' END, false),
    (CASE WHEN q.question_text LIKE '%música de debut do BLACKPINK%' THEN 'How You Like That' END, false),
    -- Answers for australian member
    (CASE WHEN q.question_text LIKE '%australiana%' THEN 'Rosé' END, true),
    (CASE WHEN q.question_text LIKE '%australiana%' THEN 'Lisa' END, false),
    (CASE WHEN q.question_text LIKE '%australiana%' THEN 'Jennie' END, false),
    (CASE WHEN q.question_text LIKE '%australiana%' THEN 'Jisoo' END, false),
    -- Answers for member count
    (CASE WHEN q.question_text LIKE '%integrantes tem o BLACKPINK%' THEN '4' END, true),
    (CASE WHEN q.question_text LIKE '%integrantes tem o BLACKPINK%' THEN '5' END, false),
    (CASE WHEN q.question_text LIKE '%integrantes tem o BLACKPINK%' THEN '6' END, false),
    (CASE WHEN q.question_text LIKE '%integrantes tem o BLACKPINK%' THEN '3' END, false)
) AS a(answer_text, is_correct)
WHERE c.name = 'BLACKPINK' AND a.answer_text IS NOT NULL;

-- ============================================
-- FUNÇÃO: Atualizar estatísticas do usuário
-- ============================================
CREATE OR REPLACE FUNCTION update_user_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.users
    SET 
        total_score = total_score + NEW.score,
        games_played = games_played + 1,
        correct_answers = correct_answers + NEW.correct_answers
    WHERE id = NEW.user_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger para atualizar stats automaticamente
DROP TRIGGER IF EXISTS on_game_session_insert ON public.game_sessions;
CREATE TRIGGER on_game_session_insert
    AFTER INSERT ON public.game_sessions
    FOR EACH ROW EXECUTE FUNCTION update_user_stats();

-- ============================================
-- FUNÇÃO: Criar perfil ao registrar usuário
-- ============================================
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, email, username, created_at)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'username', 'Player' || substr(NEW.id::text, 1, 8)),
        NOW()
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger para criar perfil automaticamente
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- ============================================
-- FIM DO SCRIPT
-- ============================================


