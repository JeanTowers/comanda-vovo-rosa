import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Plataforma sem configuração do Firebase. Rode flutterfire configure.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCTCRDVrWplcKtamPl-euyfDbPGeDNC-Cw',
    appId: '1:245847457470:web:6566e547f52a7987a8a8ef',
    messagingSenderId: '245847457470',
    projectId: 'cafeteria-357c5',
    authDomain: 'cafeteria-357c5.firebaseapp.com',
    storageBucket: 'cafeteria-357c5.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCnUKIhYwat2Brjf5mA6iJOoeqsCUwWP3I',
    appId: '1:245847457470:android:180267fb2f1800bca8a8ef',
    messagingSenderId: '245847457470',
    projectId: 'cafeteria-357c5',
    storageBucket: 'cafeteria-357c5.firebasestorage.app',
  );
}
