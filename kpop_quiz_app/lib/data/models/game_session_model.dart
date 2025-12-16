import 'package:equatable/equatable.dart';

/// Modelo de Sessão de Jogo
class GameSession extends Equatable {
  final String id;
  final String userId;
  final String? categoryId;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final String gameMode; // quiz, guess_song, guess_artist
  final DateTime playedAt;

  const GameSession({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.gameMode,
    required this.playedAt,
  });

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String?,
      score: json['score'] as int,
      correctAnswers: json['correct_answers'] as int,
      totalQuestions: json['total_questions'] as int,
      gameMode: json['game_mode'] as String,
      playedAt: DateTime.parse(json['played_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'score': score,
      'correct_answers': correctAnswers,
      'total_questions': totalQuestions,
      'game_mode': gameMode,
      'played_at': playedAt.toIso8601String(),
    };
  }

  double get accuracy => totalQuestions > 0 ? correctAnswers / totalQuestions : 0;

  @override
  List<Object?> get props => [
        id,
        userId,
        categoryId,
        score,
        correctAnswers,
        totalQuestions,
        gameMode,
        playedAt,
      ];
}




