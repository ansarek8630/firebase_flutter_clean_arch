import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyBh6R-MN3o_Q44PrTHFc32Nc870W4Bjy1s',
    appId: '1:589813081179:web:764de5ff00e72fe97c4b7e',
    messagingSenderId: '589813081179',
    projectId: 'flutter-firebase-clean-arch',
    authDomain: 'flutter-firebase-clean-arch.firebaseapp.com',
    storageBucket: 'flutter-firebase-clean-arch.firebasestorage.app',
    measurementId: 'G-ZQ351L4WW2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyACD0anNd8fge8BAK3XhOXi4vcrZnvR7N4',
    appId: '1:589813081179:android:66a44084d7dd67887c4b7e',
    messagingSenderId: '589813081179',
    projectId: 'flutter-firebase-clean-arch',
    storageBucket: 'flutter-firebase-clean-arch.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD0N8W3wunAAuAfw2uv1w3tNAungss30C0',
    appId: '1:589813081179:ios:d3afb64c356bcd187c4b7e',
    messagingSenderId: '589813081179',
    projectId: 'flutter-firebase-clean-arch',
    storageBucket: 'flutter-firebase-clean-arch.firebasestorage.app',
    iosBundleId: 'com.example.firebaseFlutterCleanArch',
  );
}
