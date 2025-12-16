# Configuração do Supabase para K-pop Quiz App

Este guia mostra como configurar o Supabase como backend do aplicativo.

## Passo 1: Criar conta no Supabase

1. Acesse [supabase.com](https://supabase.com)
2. Clique em "Start your project"
3. Faça login com GitHub ou crie uma conta

## Passo 2: Criar novo projeto

1. Clique em "New Project"
2. Escolha sua organização
3. Preencha os dados:
   - **Name**: kpop-quiz-app
   - **Database Password**: (guarde esta senha!)
   - **Region**: South America (São Paulo) ou mais próximo de você
4. Clique em "Create new project"
5. Aguarde a criação (pode levar alguns minutos)

## Passo 3: Obter credenciais

1. No painel do projeto, vá em **Settings** (ícone de engrenagem)
2. Clique em **API**
3. Copie:
   - **Project URL** (ex: `https://xxxxx.supabase.co`)
   - **anon public key** (chave longa que começa com `eyJ...`)

## Passo 4: Configurar no aplicativo

1. Abra o arquivo `lib/core/constants/supabase_constants.dart`
2. Substitua os valores:

```dart
class SupabaseConstants {
  static const String supabaseUrl = 'https://SEU-PROJETO.supabase.co';
  static const String supabaseAnonKey = 'SUA-ANON-KEY-AQUI';
}
```

## Passo 5: Criar tabelas no banco de dados

1. No painel do Supabase, vá em **SQL Editor**
2. Clique em "New query"
3. Copie todo o conteúdo do arquivo `supabase/schema.sql`
4. Cole no editor SQL
5. Clique em "Run" para executar

Isso criará:
- ✅ Tabela `users` (perfis de usuários)
- ✅ Tabela `categories` (categorias de perguntas)
- ✅ Tabela `questions` (perguntas do quiz)
- ✅ Tabela `answers` (respostas)
- ✅ Tabela `game_sessions` (histórico de jogos)
- ✅ Políticas de segurança (RLS)
- ✅ Triggers automáticos
- ✅ Dados iniciais de exemplo

## Passo 6: Habilitar autenticação

1. Vá em **Authentication** > **Providers**
2. Verifique se **Email** está habilitado
3. (Opcional) Configure outros providers como Google, Apple, etc.

## Passo 7: Testar a conexão

Execute o aplicativo:

```bash
cd kpop_quiz_app
flutter pub get
flutter run
```

## Estrutura do Banco de Dados

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   users     │    │ categories  │    │  questions  │
├─────────────┤    ├─────────────┤    ├─────────────┤
│ id (PK)     │    │ id (PK)     │    │ id (PK)     │
│ username    │    │ name        │    │ category_id │──▶ categories
│ email       │    │ description │    │ question    │
│ avatar_url  │    │ icon_url    │    │ difficulty  │
│ total_score │    │ color       │    │ type        │
│ games_played│    │ created_at  │    │ media_url   │
│ correct_ans │    └─────────────┘    │ created_at  │
│ created_at  │                        └─────────────┘
└─────────────┘                               │
       │                                      ▼
       │         ┌─────────────┐    ┌─────────────┐
       │         │game_sessions│    │   answers   │
       │         ├─────────────┤    ├─────────────┤
       └────────▶│ user_id     │    │ id (PK)     │
                 │ category_id │    │ question_id │──▶ questions
                 │ score       │    │ answer_text │
                 │ correct_ans │    │ is_correct  │
                 │ total_quest │    └─────────────┘
                 │ game_mode   │
                 │ played_at   │
                 └─────────────┘
```

## Adicionando novas perguntas

Para adicionar novas perguntas, use o SQL Editor:

```sql
-- 1. Primeiro, obtenha o ID da categoria
SELECT id, name FROM categories;

-- 2. Insira a pergunta
INSERT INTO questions (category_id, question_text, difficulty, question_type)
VALUES (
    'ID-DA-CATEGORIA-AQUI',
    'Sua pergunta aqui?',
    'easy', -- ou 'medium' ou 'hard'
    'multiple_choice'
);

-- 3. Pegue o ID da pergunta recém-criada
SELECT id FROM questions WHERE question_text = 'Sua pergunta aqui?';

-- 4. Insira as respostas (uma correta, três incorretas)
INSERT INTO answers (question_id, answer_text, is_correct) VALUES
    ('ID-DA-PERGUNTA', 'Resposta correta', true),
    ('ID-DA-PERGUNTA', 'Resposta errada 1', false),
    ('ID-DA-PERGUNTA', 'Resposta errada 2', false),
    ('ID-DA-PERGUNTA', 'Resposta errada 3', false);
```

## Suporte

Se tiver problemas:
1. Verifique se as credenciais estão corretas
2. Verifique se o SQL foi executado sem erros
3. Verifique os logs no Supabase Dashboard


