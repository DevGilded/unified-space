import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import '../models/profile_model.dart';

class StorageService {
  static const String _profileFile = 'profile.json';

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/$_profileFile');
  }

  // Save Profile
  Future<void> saveProfile(ProfileModel profile) async {
    final file = await _localFile;
    final jsonString = jsonEncode(profile.toJson());
    await file.writeAsString(jsonString);
  }

  // Load Profile
  Future<ProfileModel?> loadProfile() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        final Map<String, dynamic> jsonMap = jsonDecode(contents);
        return ProfileModel.fromJson(jsonMap);
      }
    } catch (e) {
      print('Error loading profile: $e');
    }
    return null; // No profile yet
  }

  // Delete / Reset
  Future<void> deleteProfile() async {
    final file = await _localFile;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
