import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:comanda_vovo_rosa/commons/config.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/login/pages/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: opcoesFirebase);
  await initializeDateFormatting('pt_BR');

  if (usarEmulador) {
    await FirebaseAuth.instance.useAuthEmulator(hostEmulador, 9099);
    // No navegador, uma sessão salva faz o Auth consultar o servidor real ao
    // recarregar a página, antes de o emulador estar ligado.
    if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.NONE);
    FirebaseFirestore.instance.useFirestoreEmulator(hostEmulador, 8080);
  }

  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);

  runApp(const ComandaApp());
}

class ComandaApp extends StatelessWidget {
  const ComandaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comanda Vovó Rosa',
      debugShowCheckedModeBanner: false,
      theme: temaCafe(),
      home: const AuthGate(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR'), Locale('en', '')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
