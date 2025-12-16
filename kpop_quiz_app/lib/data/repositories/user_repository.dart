import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/game_session_model.dart';
import '../services/supabase_service.dart';

/// Repositório de Usuários
class UserRepository {
  final SupabaseClient _client = SupabaseService.client;

  /// Busca perfil do usuário
  Future<AppUser?> getUserProfile(String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    
    if (response == null) return null;
    return AppUser.fromJson(response);
  }

  /// Atualiza pontuação do usuário
  Future<void> updateUserScore({
    required String userId,
    required int scoreToAdd,
    required int correctAnswersToAdd,
  }) async {
    // Busca dados atuais
    final currentUser = await getUserProfile(userId);
    if (currentUser == null) return;

    await _client.from('users').update({
      'total_score': currentUser.totalScore + scoreToAdd,
      'games_played': currentUser.gamesPlayed + 1,
      'correct_answers': currentUser.correctAnswers + correctAnswersToAdd,
    }).eq('id', userId);
  }

  /// Salva sessão de jogo
  Future<void> saveGameSession(GameSession session) async {
    await _client.from('game_sessions').insert(session.toJson());
    
    // Atualiza estatísticas do usuário
    await updateUserScore(
      userId: session.userId,
      scoreToAdd: session.score,
      correctAnswersToAdd: session.correctAnswers,
    );
  }

  /// Busca histórico de jogos do usuário
  Future<List<GameSession>> getUserGameHistory(String userId, {int limit = 20}) async {
    final response = await _client
        .from('game_sessions')
        .select()
        .eq('user_id', userId)
        .order('played_at', ascending: false)
        .limit(limit);
    
    return (response as List)
        .map((json) => GameSession.fromJson(json))
        .toList();
  }

  /// Busca ranking global
  Future<List<AppUser>> getLeaderboard({int limit = 50}) async {
    final response = await _client
        .from('users')
        .select()
        .order('total_score', ascending: false)
        .limit(limit);
    
    return (response as List)
        .map((json) => AppUser.fromJson(json))
        .toList();
  }

  /// Busca posição do usuário no ranking
  Future<int> getUserRankPosition(String userId) async {
    final response = await _client
        .from('users')
        .select('id')
        .order('total_score', ascending: false);
    
    final users = response as List;
    for (int i = 0; i < users.length; i++) {
      if (users[i]['id'] == userId) {
        return i + 1;
      }
    }
    return -1;
  }
}




