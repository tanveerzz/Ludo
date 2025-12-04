import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_state.dart';
import 'folder_picker_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    if (state.currentUser == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('DriveWallpaper', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
                onPressed: state.signIn,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('DriveWallpaper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: state.signOut,
          ),
        ],
      ),
      body: Column(
        children: [
          // Controls
          Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          state.selectedFolderName != null
                              ? 'Folder: ${state.selectedFolderName}'
                              : 'No folder selected',
                          style: const TextStyle(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const FolderPickerScreen()),
                          );
                        },
                        child: const Text('Choose'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('Rotation: '),
                      Switch(
                        value: state.isRotationActive,
                        onChanged: state.selectedFolderName == null
                            ? null
                            : (val) => state.toggleRotation(val),
                      ),
                      const Spacer(),
                      const Text('Interval: '),
                      DropdownButton<int>(
                        value: state.intervalMinutes,
                        items: [15, 30, 60, 120, 1440].map((int value) {
                          return DropdownMenuItem<int>(
                            value: value,
                            child: Text(value >= 60 ? '${value ~/ 60}h' : '${value}m'),
                          );
                        }).toList(),
                        onChanged: state.isRotationActive
                            ? (val) {
                                if (val != null) state.setInterval(val);
                              }
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Image Grid
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.images.isEmpty
                    ? const Center(child: Text('No images found in selected folder.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(4),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemCount: state.images.length,
                        itemBuilder: (context, index) {
                          final file = state.images[index];
                          // Use thumbnailLink if available, but it might be small.
                          // Actually, CachedNetworkImage with headers works if we use the download URL?
                          // But Google Drive images require auth for download.
                          // 'thumbnailLink' is usually public for a short time or requires auth?
                          // The `thumbnailLink` provided by Drive API is usually accessible without headers if the session is active in browser, but here we are in app.
                          // Actually, `thumbnailLink` works without headers usually?
                          // Let's try thumbnailLink first.
                          final url = file.thumbnailLink;

                          if (url == null) return const Icon(Icons.broken_image);

                          // To get high res, we might need to modify the URL (remove =s220 or similar).
                          // thumbnailLink typically looks like: https://...=s220
                          final highResUrl = url.replaceAll(RegExp(r'=s\d+$'), '=s1024');

                          return CachedNetworkImage(
                            imageUrl: highResUrl,
                            httpHeaders: state.authHeaders,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(color: Colors.grey[200]),
                            errorWidget: (context, url, error) => const Icon(Icons.error),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
