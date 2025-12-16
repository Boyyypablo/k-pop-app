import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/supabase_constants.dart';

/// Serviço principal do Supabase
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  /// Inicializa o Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConstants.supabaseUrl,
      anonKey: SupabaseConstants.supabaseAnonKey,
    );
  }

  /// Retorna o usuário atual autenticado
  static User? get currentUser => client.auth.currentUser;

  /// Stream de mudanças de autenticação
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Verifica se o usuário está logado
  static bool get isAuthenticated => currentUser != null;
}




