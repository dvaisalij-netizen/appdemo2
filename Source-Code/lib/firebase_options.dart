import 'package:firebase_core/firebase_core.dart';

/// Reads Android Firebase options from `--dart-define` values when supplied.
/// Build with:
///   flutter build apk --dart-define=FIREBASE_API_KEY=... etc.
/// Without these values CostFlow runs in offline mode with hashed-password
/// local accounts and on-device storage.
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static const String _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  static bool get hasDartDefineConfig =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _messagingSenderId.isNotEmpty &&
      _projectId.isNotEmpty;

  static FirebaseOptions? get androidOptionsOrNull {
    if (!hasDartDefineConfig) return null;
    return FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
      storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
      authDomain: _authDomain.isEmpty ? null : _authDomain,
    );
  }
}
