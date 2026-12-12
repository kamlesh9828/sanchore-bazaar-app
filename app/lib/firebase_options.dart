import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration for the Flutter Web client.
///
/// Keep the Android key in android/app/google-services.json and the web key
/// separate. Supply the browser-restricted Firebase Web API key at build time:
/// --dart-define=FIREBASE_WEB_API_KEY=YOUR_WEB_FIREBASE_API_KEY
class DefaultFirebaseOptions {
  // Do not silently fall back to the Android-restricted key. Flutter Web
  // must be built with its own Browser-restricted API key.
  static const String _webApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
    defaultValue: '',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _webApiKey,
    appId: '1:427408783867:web:f3d1ad4f2138573bbaf35e',
    messagingSenderId: '427408783867',
    projectId: 'sanchore-bazaar',
    authDomain: 'sanchore-bazaar.firebaseapp.com',
    storageBucket: 'sanchore-bazaar.firebasestorage.app',
  );

  static const bool isWebConfigured = _webApiKey.isNotEmpty;
}
