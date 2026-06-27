import 'package:json_annotation/json_annotation.dart';

part 'profile_model.g.dart';

@JsonSerializable()
class ProfileModel {
  final String username;
  final String birthdate;
  final int age;
  final String role;
  final String organization;
  final String theme;
  final List<String> favoriteTools;

  ProfileModel({
    required this.username,
    required this.birthdate,
    required this.age,
    required this.role,
    required this.organization,
    required this.theme,
    required this.favoriteTools,
  });

  // 1. Convert from JSON Map to Dart Object
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      username:
          json['username'] ?? '', // Provide defaults to prevent null crashes
      birthdate: json['birthdate'] ?? '',
      age: json['age'] ?? 0,
      role: json['role'] ?? 'General User',
      organization: json['organization'] ?? '',
      theme: json['theme'] ?? 'system',
      // Lists require casting to ensure Dart knows what type is inside
      favoriteTools: List<String>.from(json['favoriteTools'] ?? []),
    );
  }

  // 2. Convert from Dart Object back to JSON Map
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'birthdate': birthdate,
      'age': age,
      'role': role,
      'organization': organization,
      'theme': theme,
      'favoriteTools': favoriteTools,
    };
  }
}
