import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import '../providers/app_state.dart';
import '../services/drive_service.dart';
import '../services/auth_service.dart';

class FolderPickerScreen extends StatefulWidget {
  const FolderPickerScreen({super.key});

  @override
  State<FolderPickerScreen> createState() => _FolderPickerScreenState();
}

class _FolderPickerScreenState extends State<FolderPickerScreen> {
  // We need a local DriveService or use the one from provider logic?
  // Ideally, DriveService should be accessible.
  // We can create a temporary one or expose it from AppState.
  // But AppState logic is tied to "selected folder".
  // Let's instantiate a DriveService here using the auth service from global state/service.

  late DriveService _driveService;
  List<drive.File> _folders = [];
  bool _isLoading = true;
  List<Breadcrumb> _breadcrumbs = [Breadcrumb(id: null, name: 'Root')]; // null parentId means root or equivalent

  @override
  void initState() {
    super.initState();
    _driveService = DriveService(AuthService()); // Re-instantiating Auth Service is fine as it uses singleton GoogleSignIn internally usually, or we can just pass it.
    _loadFolders(null);
  }

  Future<void> _loadFolders(String? parentId) async {
    setState(() => _isLoading = true);
    try {
      final folders = await _driveService.listFolders(parentId);
      setState(() {
        _folders = folders;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _navigateToFolder(String id, String name) {
    setState(() {
      _breadcrumbs.add(Breadcrumb(id: id, name: name));
    });
    _loadFolders(id);
  }

  void _navigateBack(int index) {
    if (index == _breadcrumbs.length - 1) return;
    final target = _breadcrumbs[index];
    setState(() {
      _breadcrumbs = _breadcrumbs.sublist(0, index + 1);
    });
    _loadFolders(target.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Folder')),
      body: Column(
        children: [
          // Breadcrumbs
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _breadcrumbs.length,
              itemBuilder: (context, index) {
                final crumb = _breadcrumbs[index];
                return TextButton(
                  onPressed: () => _navigateBack(index),
                  child: Text(crumb.name),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _folders.length,
                    itemBuilder: (context, index) {
                      final folder = _folders[index];
                      return ListTile(
                        leading: const Icon(Icons.folder, color: Colors.amber),
                        title: Text(folder.name ?? 'Untitled'),
                        trailing: IconButton(
                          icon: const Icon(Icons.check),
                          onPressed: () {
                            Provider.of<AppState>(context, listen: false)
                                .selectFolder(folder.id!, folder.name ?? 'Untitled');
                            Navigator.pop(context);
                          },
                        ),
                        onTap: () {
                          if (folder.id != null) {
                            _navigateToFolder(folder.id!, folder.name ?? 'Untitled');
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class Breadcrumb {
  final String? id;
  final String name;
  Breadcrumb({required this.id, required this.name});
}
