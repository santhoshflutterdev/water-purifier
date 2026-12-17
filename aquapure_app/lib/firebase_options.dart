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
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC5ye42ykmb722FUDzUCwSg1oQhDp5FMqE',
    appId: '1:239925639933:android:b54ecf54a5328c13781c94',
    messagingSenderId: '239925639933',
    projectId: 'aquapure-ecommerce-san26',
    storageBucket: 'aquapure-ecommerce-san26.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBHZmZv8qmdPLC3waF4gtHa4lVMTbYFIRY',
    appId: '1:239925639933:web:5a687402f1f33d34781c94',
    messagingSenderId: '239925639933',
    projectId: 'aquapure-ecommerce-san26',
    authDomain: 'aquapure-ecommerce-san26.firebaseapp.com',
    storageBucket: 'aquapure-ecommerce-san26.firebasestorage.app',
  );
}

