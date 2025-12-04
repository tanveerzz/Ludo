import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import '../services/auth_service.dart';
import '../services/drive_service.dart';
import '../services/storage_service.dart';
import '../services/background_service.dart';

class AppState with ChangeNotifier {
  final AuthService _authService = AuthService();
  late final DriveService _driveService; // Initialized after auth
  final StorageService _storageService = StorageService();
  final BackgroundService _backgroundService = BackgroundService();

  GoogleSignInAccount? _currentUser;
  List<drive.File> _images = [];
  String? _selectedFolderId;
  String? _selectedFolderName;
  bool _isLoading = false;
  bool _isRotationActive = false;
  int _intervalMinutes = 15;

  GoogleSignInAccount? get currentUser => _currentUser;
  List<drive.File> get images => _images;
  String? get selectedFolderName => _selectedFolderName;
  bool get isLoading => _isLoading;
  bool get isRotationActive => _isRotationActive;
  int get intervalMinutes => _intervalMinutes;
  Map<String, String> _authHeaders = {};
  Map<String, String> get authHeaders => _authHeaders;

  AppState() {
    _driveService = DriveService(_authService);
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    _authService.onCurrentUserChanged.listen((account) async {
      _currentUser = account;
      if (account != null) {
        _authHeaders = await _authService.getAuthHeaders();
        await _loadSettings();
        if (_selectedFolderId != null) {
          await _fetchImages(_selectedFolderId!);
        }
      } else {
        _images = [];
        _selectedFolderId = null;
        _selectedFolderName = null;
      }
      _isLoading = false;
      notifyListeners();
    });

    await _authService.signInSilently();
  }

  Future<void> signIn() async {
    try {
      await _authService.signIn();
    } catch (e) {
      print(e);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _images = [];
    _selectedFolderId = null;
    _selectedFolderName = null;
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    _selectedFolderId = await _storageService.getSelectedFolderId();
    _selectedFolderName = await _storageService.getSelectedFolderName();
    _intervalMinutes = await _storageService.getInterval();
    _isRotationActive = await _storageService.isRotationActive();
  }

  Future<void> selectFolder(String id, String name) async {
    _selectedFolderId = id;
    _selectedFolderName = name;
    await _storageService.saveSelectedFolder(id, name);
    await _fetchImages(id);

    // If rotation is active, maybe restart it to ensure it uses new folder?
    // The background task reads from storage every time, so no need to restart,
    // unless we want to trigger immediately.
  }

  Future<void> _fetchImages(String folderId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _images = await _driveService.listImages(folderId);
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleRotation(bool active) async {
    _isRotationActive = active;
    await _storageService.setRotationActive(active);

    if (active) {
      await _backgroundService.registerPeriodicTask(_intervalMinutes);
    } else {
      await _backgroundService.cancelTask();
    }
    notifyListeners();
  }

  Future<void> setInterval(int minutes) async {
    _intervalMinutes = minutes;
    await _storageService.saveInterval(minutes);
    if (_isRotationActive) {
      // Re-register to update interval
      await _backgroundService.registerPeriodicTask(minutes);
    }
    notifyListeners();
  }
}
