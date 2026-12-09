import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:comanda_vovo_rosa/commons/config.dart';
import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';

class UsuarioService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _usuarios => _db.collection('usuarios');
  DocumentReference<Map<String, dynamic>> get _setup => _db.collection('config').doc('setup');

  // Cada login troca o listener do documento do usuário; o anterior é cancelado
  // para não segurar a sessão antiga depois do logout.
  Stream<Usuario?> usuarioLogado() {
    StreamSubscription<User?>? authSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? docSub;
    late final StreamController<Usuario?> controle;
    controle = StreamController<Usuario?>(
      onListen: () {
        authSub = _auth.authStateChanges().listen((user) {
          docSub?.cancel();
          docSub = null;
          if (user == null) {
            controle.add(null);
            return;
          }
          // Liberar o app antes do servidor confirmar o documento faz as consultas
          // seguintes serem negadas pelas regras (caso do primeiro acesso).
          docSub = _usuarios.doc(user.uid).snapshots(includeMetadataChanges: true).listen(
            (doc) {
              if (doc.metadata.hasPendingWrites) return;
              controle.add(doc.exists ? Usuario.fromMap(doc.data()!, docId: doc.id) : null);
            },
            onError: (_) => controle.add(null),
          );
        });
      },
      onCancel: () async {
        await docSub?.cancel();
        await authSub?.cancel();
      },
    );
    return controle.stream;
  }

  Future<void> login(String email, String senha) async {
    if (email.trim().isEmpty || senha.isEmpty) {
      throw RegraNegocioException('Informe e-mail e senha.');
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: senha);
      final doc = await _usuarios.doc(cred.user!.uid).get();
      if (!doc.exists || doc.data()?['ativo'] != true) {
        await _auth.signOut();
        throw RegraNegocioException('Usuário sem acesso ou desativado. Procure o administrador.');
      }
    } on FirebaseAuthException catch (e) {
      throw RegraNegocioException(_mensagemAuth(e));
    }
  }

  Future<void> sair() => _auth.signOut();

  Future<bool> sistemaConfigurado() async {
    final doc = await _setup.get();
    return doc.exists;
  }

  Future<void> criarPrimeiroAdmin(String nome, String email, String senha) async {
    _validar(nome, email, senha);
    if (await sistemaConfigurado()) {
      throw RegraNegocioException('O sistema já tem administrador. Entre com seu login.');
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: senha);
      final admin = Usuario(nome: nome.trim(), email: email.trim(), tipo: TipoUsuario.admin);
      final batch = _db.batch();
      batch.set(_usuarios.doc(cred.user!.uid), admin.toMap());
      batch.set(_setup, {'criadoEm': FieldValue.serverTimestamp(), 'adminUid': cred.user!.uid});
      await batch.commit();
    } on FirebaseAuthException catch (e) {
      throw RegraNegocioException(_mensagemAuth(e));
    }
  }

  Stream<List<Usuario>> listarTodos() {
    return _usuarios
        .orderBy('nome')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Usuario.fromMap(d.data(), docId: d.id)).toList());
  }

  // Criar a conta pela instância principal trocaria a sessão do administrador
  // pela do usuário novo; por isso o cadastro usa um app Firebase secundário.
  Future<void> criar(Usuario usuario, String senha) async {
    _validar(usuario.nome, usuario.email, senha);
    final app = await _appSecundario();
    final authSecundario = FirebaseAuth.instanceFor(app: app);
    if (usarEmulador) await authSecundario.useAuthEmulator(hostEmulador, 9099);
    try {
      final cred = await authSecundario.createUserWithEmailAndPassword(email: usuario.email.trim(), password: senha);
      await _usuarios.doc(cred.user!.uid).set(usuario.toMap());
      await authSecundario.signOut();
    } on FirebaseAuthException catch (e) {
      throw RegraNegocioException(_mensagemAuth(e));
    }
  }

  Future<void> atualizar(Usuario usuario) async {
    if (usuario.nome.trim().isEmpty) throw RegraNegocioException('Informe o nome.');
    if (usuario.id == _auth.currentUser?.uid && (!usuario.ativo || usuario.tipo != TipoUsuario.admin)) {
      throw RegraNegocioException('Você não pode desativar nem rebaixar o próprio usuário.');
    }
    await _usuarios.doc(usuario.id).update({
      'nome': usuario.nome.trim(),
      'tipo': usuario.tipo.valor,
      'ativo': usuario.ativo,
    });
  }

  Future<FirebaseApp> _appSecundario() async {
    const nome = 'cadastroUsuarios';
    try {
      return Firebase.app(nome);
    } on FirebaseException {
      return Firebase.initializeApp(name: nome, options: Firebase.app().options);
    }
  }

  void _validar(String nome, String email, String senha) {
    if (nome.trim().isEmpty || email.trim().isEmpty) {
      throw RegraNegocioException('Nome e e-mail são obrigatórios.');
    }
    if (senha.length < 6) {
      throw RegraNegocioException('A senha precisa ter pelo menos 6 caracteres.');
    }
  }

  String _mensagemAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-disabled':
        return 'Usuário desativado.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Já existe um usuário com esse e-mail.';
      case 'weak-password':
        return 'Senha fraca: use pelo menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Erro de autenticação (${e.code}).';
    }
  }
}
