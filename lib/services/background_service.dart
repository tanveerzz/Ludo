import 'package:workmanager/workmanager.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'storage_service.dart';
import 'wallpaper_service.dart';
import 'auth_service.dart';

// Top-level function for WorkManager
@pragma('vm:entry-point')
void callbackDispatcher() {
  WorkManager().executeTask((task, inputData) async {
    final logger = Logger();
    logger.i('Native called background task: $task');

    try {
      if (Platform.isAndroid) {
         await _handleAndroidBackground();
      }
    } catch (e) {
      logger.e('Background task failed', error: e);
      return false;
    }

    return true;
  });
}

Future<void> _handleAndroidBackground() async {
  final storage = StorageService();
  final isActive = await storage.isRotationActive();
  if (!isActive) return;

  final folderId = await storage.getSelectedFolderId();
  if (folderId == null) return;

  // Re-auth
  final authService = AuthService();
  final client = await authService.getAuthenticatedClient();
  if (client == null) {
    // If we can't get a client silently in background, we can't proceed.
    // Note: GoogleSignIn might cache tokens, but if they are expired and need UI, this fails.
    // Ideally we should use a persistent token storage, but GoogleSignIn manages its own.
    // On Android, silentSignIn might work if the user has signed in before.
    return;
  }

  final driveApi = drive.DriveApi(client);

  // List images
  final query = "'$folderId' in parents and mimeType contains 'image/' and trashed = false";
  final fileList = await driveApi.files.list(
    q: query,
    $fields: 'files(id, name, mimeType)',
  );

  final files = fileList.files;
  if (files == null || files.isEmpty) return;

  // Pick a random image or next? Random is easier for now.
  // Or we could store index. Let's do random.
  files.shuffle();
  final selectedFile = files.first;

  // Download
  final media = await driveApi.files.get(
    selectedFile.id!,
    downloadOptions: drive.DownloadOptions.fullMedia,
  ) as drive.Media;

  final tempDir = await getTemporaryDirectory();
  final file = File('${tempDir.path}/${selectedFile.name}');
  final sink = file.openWrite();
  await media.stream.pipe(sink);
  await sink.close();

  // Set Wallpaper
  final wallpaperService = WallpaperService();
  await wallpaperService.setWallpaper(file, home: true, lock: true);
}

class BackgroundService {
  static const String simpleTaskKey = "com.example.drive_wallpaper.rotation";

  Future<void> initialize() async {
    await WorkManager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Set true for testing
    );
  }

  Future<void> registerPeriodicTask(int frequencyMinutes) async {
    if (Platform.isAndroid) {
      await WorkManager().registerPeriodicTask(
        simpleTaskKey,
        simpleTaskKey,
        frequency: Duration(minutes: frequencyMinutes),
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
        existingWorkPolicy: ExistingWorkPolicy.replace,
      );
    }
  }

  Future<void> cancelTask() async {
    await WorkManager().cancelByUniqueName(simpleTaskKey);
  }
}
