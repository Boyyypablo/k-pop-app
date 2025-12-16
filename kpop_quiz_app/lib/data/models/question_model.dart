import 'package:equatable/equatable.dart';
import 'answer_model.dart';

/// Modelo de Pergunta do Quiz
class Question extends Equatable {
  final String id;
  final String categoryId;
  final String questionText;
  final String difficulty; // easy, medium, hard
  final String questionType; // multiple_choice, guess_artist, guess_song
  final String? mediaUrl; // URL para imagem ou áudio
  final List<Answer> answers;
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.categoryId,
    required this.questionText,
    required this.difficulty,
    required this.questionType,
    this.mediaUrl,
    required this.answers,
    required this.createdAt,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      questionText: json['question_text'] as String,
      difficulty: json['difficulty'] as String,
      questionType: json['question_type'] as String,
      mediaUrl: json['media_url'] as String?,
      answers: (json['answers'] as List<dynamic>?)
              ?.map((e) => Answer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'question_text': questionText,
      'difficulty': difficulty,
      'question_type': questionType,
      'media_url': mediaUrl,
      'answers': answers.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Answer? get correctAnswer {
    try {
      return answers.firstWhere((a) => a.isCorrect);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        id,
        categoryId,
        questionText,
        difficulty,
        questionType,
        mediaUrl,
        answers,
        createdAt,
      ];
}




