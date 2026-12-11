// File generated as placeholder scaffolding for Firebase initialization.
// Run `dart pub global activate flutterfire_cli` and then
// `flutterfire configure` in the project root to replace this file with your
// real Firebase project credentials.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Replace the placeholder values below by running `flutterfire configure`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDFqTdlUtGEqpJsBxSIts_EpTcTU3fG_PA',
    appId: '1:717540420942:web:a83c0fb5930f0d6f01421f',
    messagingSenderId: '717540420942',
    projectId: 'smart-campus-app-20261210',
    authDomain: 'smart-campus-app-20261210.firebaseapp.com',
    databaseURL:
        'https://smart-campus-app-20261210-default-rtdb.firebaseio.com',
    storageBucket: 'smart-campus-app-20261210.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-smart-campus-project',
    databaseURL:
        'https://your-smart-campus-project-default-rtdb.firebaseio.com',
    storageBucket: 'your-smart-campus-project.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-smart-campus-project',
    databaseURL:
        'https://your-smart-campus-project-default-rtdb.firebaseio.com',
    storageBucket: 'your-smart-campus-project.firebasestorage.app',
    iosBundleId: 'com.example.smartCampusApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-smart-campus-project',
    databaseURL:
        'https://your-smart-campus-project-default-rtdb.firebaseio.com',
    storageBucket: 'your-smart-campus-project.firebasestorage.app',
    iosBundleId: 'com.example.smartCampusApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-smart-campus-project',
    authDomain: 'your-smart-campus-project.firebaseapp.com',
    databaseURL:
        'https://your-smart-campus-project-default-rtdb.firebaseio.com',
    storageBucket: 'your-smart-campus-project.firebasestorage.app',
  );
}
