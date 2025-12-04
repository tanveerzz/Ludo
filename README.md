# DriveWallpaper

A cross-platform Flutter app that automatically rotates home/lock screen wallpapers on Android using images from a selected Google Drive folder. On iOS, it provides a fallback to download and share images for manual wallpaper setting.

## Features

- **Google Drive Integration**: Browse and select a folder containing wallpapers.
- **Android Wallpaper Rotation**: Automatically updates wallpaper in the background at user-defined intervals (WorkManager).
- **iOS Support**: Browse and download images to Gallery, or open Share Sheet (System limitations prevent automatic wallpaper setting).
- **Minimalist UI**: Simple setup and control.

## Downloading the APK

Every push to this repository triggers a GitHub Action workflow that builds a debug APK.
1.  Go to the **Actions** tab in the GitHub repository.
2.  Click on the latest workflow run (e.g., "Build Android APK").
3.  Scroll down to the **Artifacts** section.
4.  Click on `app-debug` to download the APK zip file.

## Setup Instructions

Since this is a Flutter project, you need the Flutter SDK installed.

### 1. Generate Platform Projects

Run the following command to generate the `android` and `ios` folders (if missing):

```bash
flutter create .
```

### 2. Google Cloud Console Setup

1.  Go to [Google Cloud Console](https://console.cloud.google.com/).
2.  Create a new project.
3.  Enable **Google Drive API**.
4.  Configure **OAuth Consent Screen**:
    *   Add test users (your email).
    *   Scopes: `../auth/drive.readonly`.
5.  Create Credentials:
    *   **Android**: Create an OAuth 2.0 Client ID for Android.
        *   Package name: `com.example.drive_wallpaper` (or match your `AndroidManifest.xml`).
        *   SHA-1 fingerprint: Run `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android` to get your debug SHA-1.
        *   Download `google-services.json` and place it in `android/app/`.
    *   **iOS**: Create an OAuth 2.0 Client ID for iOS.
        *   Bundle ID: `com.example.driveWallpaper` (or match your `Info.plist`).
        *   Download `GoogleService-Info.plist` and add it to your iOS Runner project in Xcode.

### 3. Platform Specific Configuration

#### Android (`android/app/src/main/AndroidManifest.xml`)

Add the following permissions:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.SET_WALLPAPER"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

**WorkManager Configuration**:
Add the provider inside the `<application>` tag (usually automatically added by the plugin, but verify):

```xml
<provider
    android:name="androidx.startup.InitializationProvider"
    android:authorities="${applicationId}.androidx-startup"
    android:exported="false"
    tools:node="merge">
    <meta-data
        android:name="androidx.work.WorkManagerInitializer"
        android:value="androidx.startup"
        tools:node="remove" />
</provider>
```
*Note: The WorkManager plugin documentation suggests default initialization is fine for most cases. If you use custom initialization, follow the plugin docs.*

#### iOS (`ios/Runner/Info.plist`)

Add the following keys:

```xml
<key>CFBundleURLTypes</key>
<array>
	<dict>
		<key>CFBundleTypeRole</key>
		<string>Editor</string>
		<key>CFBundleURLSchemes</key>
		<array>
			<!-- Copied from GoogleService-Info.plist key REVERSED_CLIENT_ID -->
			<string>com.googleusercontent.apps.YOUR-CLIENT-ID</string>
		</array>
	</dict>
</array>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>We need permission to save wallpapers to your gallery.</string>
```

### 4. Build and Run

*   **Android**: `flutter run`
*   **iOS**: `flutter run` (needs macOS)

## Limitations

*   **iOS**: Apple does not allow third-party apps to change the wallpaper programmatically without user interaction or via Shortcuts (which is complex to integrate). This app falls back to saving/sharing the image.
*   **Background Execution**: Android WorkManager runs periodically (min 15 mins). Exact timing is subject to OS optimizations (Doze mode).

## Tests

Run unit tests:

```bash
flutter test
```
