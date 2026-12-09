import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyTextField extends StatelessWidget {
  const MyTextField({
    super.key,
    this.controller,
    required this.labelText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String labelText;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    const borda = OutlineInputBorder(
      borderSide: BorderSide(width: 1.5),
      borderRadius: BorderRadius.all(Radius.elliptical(15, 15)),
    );
    return TextField(
      enabled: enabled,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      obscureText: obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      autofocus: autofocus,
      decoration: InputDecoration(label: Text(labelText), border: borda, enabledBorder: borda, focusedBorder: borda),
    );
  }
}
