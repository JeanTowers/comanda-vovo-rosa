# Comanda Vovó Rosa

App Flutter de comanda digital do Café da Vovó Rosa (Programação para Dispositivos Móveis — IFMT).
Firebase Authentication (e-mail/senha) + Cloud Firestore.

Perfis: **Garçom** (mesas e pedidos), **Cozinha** (painel de preparo e estoque) e **Administrador** (tudo,
incluindo fechar comanda e cadastros).

## Pré-requisitos

- Flutter 3.x (nesta máquina: `C:\src\flutter\bin`, adicionar ao PATH)
- Node.js + Firebase CLI: `npm install -g firebase-tools`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`

## Firebase

O app já está ligado ao projeto **Cafeteria** (`cafeteria-357c5`): apps Web e Android registrados,
`lib/firebase_options.dart` e `android/app/google-services.json` gerados e regras publicadas.

Para republicar as regras depois de alterar `firestore.rules`:

```
firebase.cmd deploy --only firestore
```

(No PowerShell, `firebase` sozinho é bloqueado pela política de scripts; `firebase.cmd` funciona.)

Para ligar em outro projeto: `flutterfire configure --project=<id>` e `firebase use --add`.

### Primeiro uso

1. `flutter pub get` e `flutter run`.
2. No primeiro uso, tocar em **"Primeiro acesso: criar administrador"** na tela de login.
   Isso só funciona enquanto o sistema não tiver administrador (as regras do Firestore garantem).
3. Em **Cadastros → Carregar dados de exemplo** dá para popular cardápio e 8 mesas.
   Garçons e cozinha são criados em **Cadastros → Usuários**.

## Rodar com o emulador (sem tocar no Firebase real)

Precisa de JDK 21+.

```
firebase.cmd emulators:start --only auth,firestore --project demo-comanda-vovo-rosa
flutter run --dart-define=EMULADOR=true
```

UI do emulador: http://localhost:4000. No Android Emulator o app usa `10.0.2.2` automaticamente.

Contas usadas nos testes do emulador (senha `senha123`): `admin@cafe.test`, `garcom@cafe.test`,
`cozinha@cafe.test`. Os dados do emulador somem ao fechá-lo, então é preciso refazer o primeiro acesso.

## Estrutura

Mesmo padrão do projeto base da disciplina (uma pasta por funcionalidade, `models/`, `pages/`, `services/`):

```
lib/
  commons/      enums, tema, formatação, MyTextField, mensagens
  login/        AuthGate, login, primeiro acesso
  home/         navegação por perfil, cadastros, dados de exemplo
  usuarios/ mesas/ categorias/ produtos/ pedidos/ cozinha/
firestore.rules permissões por perfil (RNF001)
```

Coleções: `usuarios`, `mesas`, `categorias`, `produtos`, `pedidos`, `itens`, `config`.
