import 'package:flutter/material.dart';

class BaseField extends StatelessWidget {
  const BaseField({
    required this.label,
    required this.controller,
    this.validator,
    this.multiline = false,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool multiline;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 6 : 1,
        textInputAction:
            multiline ? TextInputAction.newline : TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
}
