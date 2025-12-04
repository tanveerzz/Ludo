import 'dart:io';
import 'package:async_wallpaper/async_wallpaper.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:share_plus/share_plus.dart';
import 'package:logger/logger.dart';

class WallpaperService {
  final Logger _logger = Logger();

  Future<bool> setWallpaper(File file, {required bool home, required bool lock}) async {
    try {
      if (Platform.isAndroid) {
        if (home && lock) {
          await AsyncWallpaper.setWallpaperFromFile(
            filePath: file.path,
            wallpaperLocation: AsyncWallpaper.BOTH_SCREENS,
          );
        } else if (home) {
          await AsyncWallpaper.setWallpaperFromFile(
            filePath: file.path,
            wallpaperLocation: AsyncWallpaper.HOME_SCREEN,
          );
        } else if (lock) {
          await AsyncWallpaper.setWallpaperFromFile(
            filePath: file.path,
            wallpaperLocation: AsyncWallpaper.LOCK_SCREEN,
          );
        }
        _logger.i('Wallpaper set on Android');
        return true;
      } else if (Platform.isIOS) {
        // iOS Fallback
        await _saveAndShare(file);
        return true;
      }
      return false;
    } catch (e) {
      _logger.e('Error setting wallpaper', error: e);
      return false;
    }
  }

  Future<void> _saveAndShare(File file) async {
    // Save to gallery
    final result = await ImageGallerySaver.saveFile(file.path);
    _logger.i('Saved to gallery: $result');

    // Share to let user set it manually
    await Share.shareXFiles([XFile(file.path)], text: 'Set this as your wallpaper');
  }
}
