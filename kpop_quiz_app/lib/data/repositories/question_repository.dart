import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';
import '../models/category_model.dart';
import '../services/supabase_service.dart';

/// Repositório de Perguntas
class QuestionRepository {
  final SupabaseClient _client = SupabaseService.client;

  /// Busca todas as categorias
  Future<List<Category>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .order('name');
    
    return (response as List)
        .map((json) => Category.fromJson(json))
        .toList();
  }

  /// Busca perguntas por categoria
  Future<List<Question>> getQuestionsByCategory(
    String categoryId, {
    int limit = 10,
    String? difficulty,
  }) async {
    var query = _client
        .from('questions')
        .select('*, answers(*)')
        .eq('category_id', categoryId);
    
    if (difficulty != null) {
      query = query.eq('difficulty', difficulty);
    }
    
    final response = await query.limit(limit);
    
    return (response as List)
        .map((json) => Question.fromJson(json))
        .toList()
      ..shuffle();
  }

  /// Busca perguntas aleatórias
  Future<List<Question>> getRandomQuestions({
    int limit = 10,
    String? difficulty,
    String? questionType,
  }) async {
    var query = _client
        .from('questions')
        .select('*, answers(*)');
    
    if (difficulty != null) {
      query = query.eq('difficulty', difficulty);
    }
    
    if (questionType != null) {
      query = query.eq('question_type', questionType);
    }
    
    final response = await query.limit(limit * 2); // Busca mais para embaralhar
    
    final questions = (response as List)
        .map((json) => Question.fromJson(json))
        .toList()
      ..shuffle();
    
    return questions.take(limit).toList();
  }

  /// Busca perguntas do tipo "Adivinhe a Música"
  Future<List<Question>> getGuessSongQuestions({int limit = 10}) async {
    return getRandomQuestions(
      limit: limit,
      questionType: 'guess_song',
    );
  }

  /// Busca perguntas do tipo "Quem é Quem"
  Future<List<Question>> getGuessArtistQuestions({int limit = 10}) async {
    return getRandomQuestions(
      limit: limit,
      questionType: 'guess_artist',
    );
  }

  /// Adiciona nova pergunta (para admins)
  Future<void> addQuestion(Question question) async {
    await _client.from('questions').insert({
      'category_id': question.categoryId,
      'question_text': question.questionText,
      'difficulty': question.difficulty,
      'question_type': question.questionType,
      'media_url': question.mediaUrl,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}




