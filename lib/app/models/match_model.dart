import 'package:cloud_firestore/cloud_firestore.dart';

class MatchModel {
  final String id;
  final String sport;
  final DateTime dateTime;
  final String location;
  final String description;
  final String access;
  final String format;
  final String createdBy;
  final Timestamp createdAt;
  final double lat;
  final double lng;

  MatchModel({
    required this.id,
    required this.sport,
    required this.dateTime,
    required this.location,
    required this.description,
    required this.access,
    required this.format,
    required this.createdBy,
    required this.createdAt,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toMap() {
    return {
      'sport': sport,
      'dateTime': dateTime.toIso8601String(),
      'location': location,
      'description': description,
      'access': access,
      'format': format,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'lat': lat,
      'lng': lng,
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map, String docId) {
    return MatchModel(
      id: docId,
      sport: map['sport'] ?? '',
      dateTime: DateTime.tryParse(map['dateTime'] ?? '') ?? DateTime.now(),
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      access: map['access'] ?? 'public',
      format: map['format'] ?? 'Mixed',
      createdBy: map['createdBy'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
    );
  }
}
