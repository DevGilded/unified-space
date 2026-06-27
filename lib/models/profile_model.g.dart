// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
  username: json['username'] as String,
  birthdate: json['birthdate'] as String,
  age: (json['age'] as num).toInt(),
  role: json['role'] as String,
  organization: json['organization'] as String,
  theme: json['theme'] as String,
  favoriteTools: (json['favoriteTools'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
    <String, dynamic>{
      'username': instance.username,
      'birthdate': instance.birthdate,
      'age': instance.age,
      'role': instance.role,
      'organization': instance.organization,
      'theme': instance.theme,
      'favoriteTools': instance.favoriteTools,
    };
