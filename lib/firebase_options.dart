import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCVUfI_drZfL6gWiSDkagLnZvaApQLCaBA',
    appId: '1:196409774148:web:cb299f36607258e02d2c11',
    messagingSenderId: '196409774148',
    projectId: 'fitnesscalorietracker-175a1',
    authDomain: 'fitnesscalorietracker-175a1.firebaseapp.com',
    storageBucket: 'fitnesscalorietracker-175a1.firebasestorage.app',
    measurementId: 'G-WHHLH44CPC',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDk-EkjMvlSxRRARMRy110BRXE8mQlwcIw',
    appId: '1:196409774148:android:83f0f887d8e0a1062d2c11',
    messagingSenderId: '196409774148',
    projectId: 'fitnesscalorietracker-175a1',
    storageBucket: 'fitnesscalorietracker-175a1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAJOkmHWRxYbdq4uAXhH1sBpy5uaEmH9JM',
    appId: '1:196409774148:ios:642050daf0f3dc362d2c11',
    messagingSenderId: '196409774148',
    projectId: 'fitnesscalorietracker-175a1',
    storageBucket: 'fitnesscalorietracker-175a1.firebasestorage.app',
    iosClientId:
        '196409774148-aerdbeis61ahadr7btod9c0rpi4vv5mm.apps.googleusercontent.com',
    iosBundleId: 'com.example.flutterApplication2',
  );
}
