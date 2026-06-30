import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Platform tidak didukung');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDunEfGVmnOFIriEFzYfvevTFYEOhk7r8c',
    appId: '1:1036397417682:android:db66af646855c2a6e3090b',
    messagingSenderId: '1036397417682',
    projectId: 'aiqu-iot-d3ff1',
    storageBucket: 'aiqu-iot-d3ff1.appspot.com',
    databaseURL: 'https://aiqu-iot-d3ff1-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDunEfGVmnOFIriEFzYfvevTFYEOhk7r8c',
    appId: '1:1036397417682:android:db66af646855c2a6e3090b',
    messagingSenderId: '1036397417682',
    projectId: 'aiqu-iot-d3ff1',
    storageBucket: 'aiqu-iot-d3ff1.appspot.com',
    databaseURL: 'https://aiqu-iot-d3ff1-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
}


