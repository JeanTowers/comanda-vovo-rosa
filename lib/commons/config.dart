import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:comanda_vovo_rosa/firebase_options.dart';

const bool usarEmulador = bool.fromEnvironment('EMULADOR');

String get hostEmulador => !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';

// Projeto "demo-" garante que o emulador nunca alcance o Firebase real.
FirebaseOptions get opcoesFirebase => usarEmulador
    ? const FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: '1:000000000000:web:0000000000000000',
        messagingSenderId: '000000000000',
        projectId: 'demo-comanda-vovo-rosa',
      )
    : DefaultFirebaseOptions.currentPlatform;
