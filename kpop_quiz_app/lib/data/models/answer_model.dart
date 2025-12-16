import 'package:equatable/equatable.dart';

/// Modelo de Resposta para uma pergunta
class Answer extends Equatable {
  final String id;
  final String questionId;
  final String answerText;
  final bool isCorrect;

  const Answer({
    required this.id,
    required this.questionId,
    required this.answerText,
    required this.isCorrect,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'] as String,
      questionId: json['question_id'] as String,
      answerText: json['answer_text'] as String,
      isCorrect: json['is_correct'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'answer_text': answerText,
      'is_correct': isCorrect,
    };
  }

  @override
  List<Object?> get props => [id, questionId, answerText, isCorrect];
}




