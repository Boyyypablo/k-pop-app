import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Serviço de Autenticação
class AuthService {
  final SupabaseClient _client = SupabaseService.client;

  /// Cadastro com email e senha
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? username,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
    
    // O perfil é criado automaticamente pelo trigger do Supabase (handle_new_user)
    // Não precisa criar manualmente aqui
    
    return response;
  }

  /// Login com email e senha
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Login anônimo (para jogar sem conta)
  Future<AuthResponse> signInAnonymously() async {
    return await _client.auth.signInAnonymously();
  }

  /// Logout
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Recuperar senha
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// Criar perfil do usuário na tabela users
  Future<void> _createUserProfile(String id, String email, String? username) async {
    await _client.from('users').insert({
      'id': id,
      'email': email,
      'username': username ?? 'Player${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      'total_score': 0,
      'games_played': 0,
      'correct_answers': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Atualizar perfil do usuário
  Future<void> updateProfile({
    required String userId,
    String? username,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (username != null) updates['username'] = username;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    
    if (updates.isNotEmpty) {
      await _client.from('users').update(updates).eq('id', userId);
    }
  }
}


