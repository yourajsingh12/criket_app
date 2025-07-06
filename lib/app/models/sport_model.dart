// lib/models/sport_model.dart
class SportModel {
  final String id;
  final String title;
  final String iconUrl;
  final String createdBy;
  final DateTime createdAt;

  SportModel({
    required this.id,
    required this.title,
    required this.iconUrl,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'iconUrl': iconUrl,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SportModel.fromMap(String id, Map<String, dynamic> map) {
    return SportModel(
      id: id,
      title: map['title'] ?? '',
      iconUrl: map['iconUrl'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}