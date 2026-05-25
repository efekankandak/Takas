// File generated based on google-services.json
// DO NOT EDIT - Replace by running: flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web platform not configured.');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS platform not configured yet.');
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAShjr0FGVkn3gsRzw3l26sPFX1nui3pl4',
    appId: '1:1014436285465:android:0863683e9aaa03f45aae88',
    messagingSenderId: '1014436285465',
    projectId: 'takas-marketplace',
    storageBucket: 'takas-marketplace.firebasestorage.app',
  );
}
