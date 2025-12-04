import 'package:googleapis/drive/v3.dart' as drive;
import 'package:logger/logger.dart';
import 'auth_service.dart';

class DriveService {
  final AuthService _authService;
  final Logger _logger = Logger();

  DriveService(this._authService);

  Future<drive.DriveApi?> _getDriveApi() async {
    final client = await _authService.getAuthenticatedClient();
    if (client == null) return null;
    return drive.DriveApi(client);
  }

  /// Lists folders. If [parentId] is null, lists root folders.
  Future<List<drive.File>> listFolders([String? parentId]) async {
    final api = await _getDriveApi();
    if (api == null) throw Exception('Not authenticated');

    final query = StringBuffer("mimeType = 'application/vnd.google-apps.folder' and trashed = false");
    if (parentId != null) {
      query.write(" and '$parentId' in parents");
    } else {
      // By default, list everything or just root? Usually 'root' in parents.
      // But user might want to browse. Let's start with root if parentId is null.
      // Actually, if parentId is null, maybe we should look for 'root'
      // but 'root' is a special alias.
      // query.write(" and 'root' in parents"); // Use this for top level
    }

    // However, if we just want to browse, maybe we shouldn't restrict to root immediately if not specified?
    // Let's enforce 'root' if parentId is null to avoid listing *all* folders in Drive.
    if (parentId == null) {
       query.write(" and 'root' in parents");
    }

    try {
      final fileList = await api.files.list(
        q: query.toString(),
        $fields: 'files(id, name, parents)',
        orderBy: 'name',
      );
      return fileList.files ?? [];
    } catch (e) {
      _logger.e('Failed to list folders', error: e);
      rethrow;
    }
  }

  /// Lists image files in a specific folder.
  Future<List<drive.File>> listImages(String folderId) async {
    final api = await _getDriveApi();
    if (api == null) throw Exception('Not authenticated');

    // Mime types for images
    final query = "'$folderId' in parents and mimeType contains 'image/' and trashed = false";

    try {
      final fileList = await api.files.list(
        q: query,
        $fields: 'files(id, name, mimeType, webContentLink, thumbnailLink)',
        orderBy: 'name',
      );
      return fileList.files ?? [];
    } catch (e) {
      _logger.e('Failed to list images', error: e);
      rethrow;
    }
  }
}
