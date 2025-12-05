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
    apiKey: 'AIzaSyB4hiHhmKVmNAD-eLkOyGU5Dn-M1VPG7qk',
    appId: '1:873229631472:web:6e2f7d8fa23546733b2735',
    messagingSenderId: '873229631472',
    projectId: 'chat-app-5ec93',
    authDomain: 'chat-app-5ec93.firebaseapp.com',
    storageBucket: 'chat-app-5ec93.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAozAYwSNRNOI17A50ofUHaGjcJUmuNAss',
    appId: '1:873229631472:android:4046f6cd5393113c3b2735',
    messagingSenderId: '873229631472',
    projectId: 'chat-app-5ec93',
    storageBucket: 'chat-app-5ec93.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBtoXEPw58UI3OI1kkairMVTbTgXLpMGHI',
    appId: '1:873229631472:ios:e10d5759c06db3083b2735',
    messagingSenderId: '873229631472',
    projectId: 'chat-app-5ec93',
    storageBucket: 'chat-app-5ec93.firebasestorage.app',
    iosBundleId: 'com.example.finalProjectMobilecomp',
  );
}
