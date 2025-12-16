# K-pop Quiz App 🎤

Um aplicativo de quiz interativo sobre K-pop para fãs testarem seus conhecimentos sobre grupos, artistas, músicas, história e cultura do gênero.

## Funcionalidades

- **Quiz Clássico**: Perguntas de múltipla escolha sobre diversos temas de K-pop
- **Adivinhe a Música**: Ouça um trecho e adivinhe qual é a música
- **Quem é Quem**: Identifique o idol pela foto
- **Desafio Diário**: Novas perguntas todo dia com ranking global

## Tecnologias

- **Flutter** - Framework de desenvolvimento multiplataforma
- **Supabase** - Backend as a Service (autenticação, banco de dados, storage)
- **Riverpod** - Gerenciamento de estado
- **Go Router** - Navegação

## Configuração

### Pré-requisitos

1. Flutter SDK 3.x instalado
2. Conta no Supabase

### Instalação

1. Clone o repositório
2. Instale as dependências:
   ```bash
   flutter pub get
   ```

3. Configure as credenciais do Supabase em `lib/core/constants/supabase_constants.dart`

4. Execute o aplicativo:
   ```bash
   flutter run
   ```

## Estrutura do Projeto

```
lib/
├── main.dart                 # Entry point
├── core/
│   ├── constants/            # Constantes da aplicação
│   ├── theme/                # Temas e estilos
│   └── utils/                # Utilitários
├── data/
│   ├── models/               # Modelos de dados
│   ├── repositories/         # Repositórios
│   └── services/             # Serviços (Supabase, etc)
├── features/
│   ├── auth/                 # Autenticação
│   ├── home/                 # Tela inicial
│   ├── quiz/                 # Quiz clássico
│   ├── guess_song/           # Adivinhe a música
│   └── profile/              # Perfil do usuário
└── shared/
    └── widgets/              # Widgets compartilhados
```

## Licença

MIT License




