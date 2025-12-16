import 'package:equatable/equatable.dart';

/// Modelo de Usuário
class AppUser extends Equatable {
  final String id;
  final String? username;
  final String? email;
  final String? avatarUrl;
  final int totalScore;
  final int gamesPlayed;
  final int correctAnswers;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    this.username,
    this.email,
    this.avatarUrl,
    this.totalScore = 0,
    this.gamesPlayed = 0,
    this.correctAnswers = 0,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      username: json['username'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      totalScore: json['total_score'] as int? ?? 0,
      gamesPlayed: json['games_played'] as int? ?? 0,
      correctAnswers: json['correct_answers'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar_url': avatarUrl,
      'total_score': totalScore,
      'games_played': gamesPlayed,
      'correct_answers': correctAnswers,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    int? totalScore,
    int? gamesPlayed,
    int? correctAnswers,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalScore: totalScore ?? this.totalScore,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        avatarUrl,
        totalScore,
        gamesPlayed,
        correctAnswers,
        createdAt,
      ];
}




