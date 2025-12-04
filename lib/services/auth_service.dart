import 'package:google_sign_in/google_sign_in.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:logger/logger.dart';

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveReadonlyScope,
    ],
  );
  final Logger _logger = Logger();

  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
  Stream<GoogleSignInAccount?> get onCurrentUserChanged => _googleSignIn.onCurrentUserChanged;

  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      _logger.i('Signed in: ${account?.email}');
      return account;
    } catch (e) {
      _logger.e('Sign in failed', error: e);
      rethrow;
    }
  }

  Future<GoogleSignInAccount?> signInSilently() async {
    try {
      final account = await _googleSignIn.signInSilently();
      _logger.i('Signed in silently: ${account?.email}');
      return account;
    } catch (e) {
      _logger.e('Silent sign in failed', error: e);
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _logger.i('Signed out');
  }

  Future<AuthClient?> getAuthenticatedClient() async {
    if (_googleSignIn.currentUser == null) {
      // Try silent sign-in if current user is null but we might have a session
      await signInSilently();
    }

    if (_googleSignIn.currentUser == null) {
      return null;
    }
    return await _googleSignIn.authenticatedClient();
  }

  Future<Map<String, String>> getAuthHeaders() async {
    if (_googleSignIn.currentUser == null) {
       await signInSilently();
    }

    if (_googleSignIn.currentUser == null) return {};
    return await _googleSignIn.currentUser!.authHeaders;
  }
}
