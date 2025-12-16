import 'package:equatable/equatable.dart';

/// Modelo de Categoria de perguntas
class Category extends Equatable {
  final String id;
  final String name;
  final String? iconUrl;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    this.iconUrl,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      iconUrl: json['icon_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_url': iconUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, iconUrl, createdAt];
}




