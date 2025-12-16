import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/auth_service.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Provider do serviço de autenticação
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// Provider do repositório de perguntas
final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepository();
});

/// Provider do repositório de usuários
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});




