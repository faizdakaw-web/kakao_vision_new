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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions tidak mendukung platform ini.',
        );
    }
  }

  // --- RE-INSTALASI CONFIG WEB RESMI ---
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDH9cvEE0hygCJuFr-jAG4XOtOMgvguVic',
    appId: '1:125879736877:web:1e8df40e16cfcac11836a4',
    messagingSenderId: '125879736877',
    projectId: 'deteksikakaoapp',
    authDomain: 'deteksikakaoapp.firebaseapp.com',
    storageBucket: 'deteksikakaoapp.firebasestorage.app',
    databaseURL:
        'https://deteksikakaoapp-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  // --- RE-INSTALASI CONFIG ANDROID (Disamakan agar bypass lokal lancar) ---
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDH9cvEE0hygCJuFr-jAG4XOtOMgvguVic',
    appId: '1:125879736877:web:1e8df40e16cfcac11836a4',
    messagingSenderId: '125879736877',
    projectId: 'deteksikakaoapp',
    storageBucket: 'deteksikakaoapp.firebasestorage.app',
    databaseURL:
        'https://deteksikakaoapp-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
}
