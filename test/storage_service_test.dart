import 'package:flutter_test/flutter_test.dart';
import 'package:drive_wallpaper/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('StorageService', () {
    late StorageService storageService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storageService = StorageService();
    });

    test('should save and get selected folder', () async {
      await storageService.saveSelectedFolder('folder123', 'My Folder');
      expect(await storageService.getSelectedFolderId(), 'folder123');
      expect(await storageService.getSelectedFolderName(), 'My Folder');
    });

    test('should default to 15 minutes interval', () async {
      expect(await storageService.getInterval(), 15);
    });

    test('should save and get interval', () async {
      await storageService.saveInterval(60);
      expect(await storageService.getInterval(), 60);
    });

    test('should toggle rotation active', () async {
      expect(await storageService.isRotationActive(), false);
      await storageService.setRotationActive(true);
      expect(await storageService.isRotationActive(), true);
    });
  });
}
