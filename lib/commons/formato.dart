import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final _dataHora = DateFormat('dd/MM HH:mm', 'pt_BR');
final _hora = DateFormat('HH:mm', 'pt_BR');

String formatarMoeda(double valor) => _moeda.format(valor);
String formatarDataHora(DateTime? d) => d == null ? '' : _dataHora.format(d);
String formatarHora(DateTime? d) => d == null ? '' : _hora.format(d);

double? lerValor(String texto) => double.tryParse(texto.trim().replaceAll(',', '.'));

final soNumeros = [FilteringTextInputFormatter.digitsOnly];
