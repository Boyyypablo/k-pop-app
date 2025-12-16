/// Constantes gerais do aplicativo
class AppConstants {
  // Configurações do Quiz
  static const int questionsPerRound = 10;
  static const int timePerQuestion = 30; // segundos
  static const int pointsPerCorrectAnswer = 100;
  static const int bonusPointsForSpeed = 50;
  
  // Níveis de dificuldade
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';
  
  // Tipos de pergunta
  static const String typeMultipleChoice = 'multiple_choice';
  static const String typeGuessArtist = 'guess_artist';
  static const String typeGuessSong = 'guess_song';
  static const String typeTrivia = 'trivia';
  
  // Categorias
  static const List<String> categories = [
    'BTS',
    'BLACKPINK',
    'TWICE',
    'EXO',
    'NCT',
    'SEVENTEEN',
    'Stray Kids',
    'ITZY',
    'aespa',
    'NewJeans',
    'LE SSERAFIM',
    'IVE',
    'História do K-pop',
    'Curiosidades Gerais',
  ];
}




