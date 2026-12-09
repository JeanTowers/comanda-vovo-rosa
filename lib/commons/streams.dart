import 'dart:async';

extension TrocaDeStream<T> on Stream<T> {
  // Diferente de asyncExpand, que só passa ao próximo evento quando o stream
  // interno termina (e um snapshots() do Firestore nunca termina).
  Stream<R> switchMap<R>(Stream<R> Function(T valor) criar) {
    StreamSubscription<T>? externa;
    StreamSubscription<R>? interna;
    late final StreamController<R> controle;
    controle = StreamController<R>(
      onListen: () {
        externa = listen(
          (valor) {
            interna?.cancel();
            interna = criar(valor).listen(controle.add, onError: controle.addError);
          },
          onError: controle.addError,
          onDone: () async {
            await interna?.cancel();
            await controle.close();
          },
        );
      },
      onCancel: () async {
        await interna?.cancel();
        await externa?.cancel();
      },
    );
    return controle.stream;
  }
}
