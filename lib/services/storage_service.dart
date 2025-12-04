import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String keyFolderId = 'selected_folder_id';
  static const String keyFolderName = 'selected_folder_name';
  static const String keyInterval = 'wallpaper_interval_minutes';
  static const String keyIsActive = 'is_rotation_active';

  Future<void> saveSelectedFolder(String id, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyFolderId, id);
    await prefs.setString(keyFolderName, name);
  }

  Future<String?> getSelectedFolderId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFolderId);
  }

  Future<String?> getSelectedFolderName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFolderName);
  }

  Future<void> saveInterval(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyInterval, minutes);
  }

  Future<int> getInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyInterval) ?? 15; // Default 15 minutes
  }

  Future<void> setRotationActive(bool isActive) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsActive, isActive);
  }

  Future<bool> isRotationActive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsActive) ?? false;
  }
}
