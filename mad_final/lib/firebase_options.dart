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
    apiKey: 'AIzaSyA2ikKIDaDgvGY8xr8555huAlGt0wA8vug',
    appId: '1:882951804711:web:32708d9b8561032947fb02',
    messagingSenderId: '882951804711',
    projectId: 'mad-firebase-1-617e1',
    authDomain: 'mad-firebase-1-617e1.firebaseapp.com',
    storageBucket: 'mad-firebase-1-617e1.firebasestorage.app',
    measurementId: 'G-HBMJZJSTM6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBaiC_Takuq3n3c8IElFnBW2gGF5ttf4gU',
    appId: '1:882951804711:android:bfadf7e943a93ddb47fb02',
    messagingSenderId: '882951804711',
    projectId: 'mad-firebase-1-617e1',
    storageBucket: 'mad-firebase-1-617e1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAqG10R7l_NKvGPMDUk58ie6Gl0tesvRLU',
    appId: '1:882951804711:ios:4f936dd03e0b199047fb02',
    messagingSenderId: '882951804711',
    projectId: 'mad-firebase-1-617e1',
    storageBucket: 'mad-firebase-1-617e1.firebasestorage.app',
    iosClientId: '882951804711-4s3pt0rtvo30rka0jclmoudci7cs0qmn.apps.googleusercontent.com',
    iosBundleId: 'com.example.madFinal',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAqG10R7l_NKvGPMDUk58ie6Gl0tesvRLU',
    appId: '1:882951804711:ios:4f936dd03e0b199047fb02',
    messagingSenderId: '882951804711',
    projectId: 'mad-firebase-1-617e1',
    storageBucket: 'mad-firebase-1-617e1.firebasestorage.app',
    iosClientId: '882951804711-4s3pt0rtvo30rka0jclmoudci7cs0qmn.apps.googleusercontent.com',
    iosBundleId: 'com.example.madFinal',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA2ikKIDaDgvGY8xr8555huAlGt0wA8vug',
    appId: '1:882951804711:web:e1a31e3307a1dd7947fb02',
    messagingSenderId: '882951804711',
    projectId: 'mad-firebase-1-617e1',
    authDomain: 'mad-firebase-1-617e1.firebaseapp.com',
    storageBucket: 'mad-firebase-1-617e1.firebasestorage.app',
    measurementId: 'G-CW9693LVR9',
  );
}
