import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'custom_text_field.dart';

class CustomTextArea extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;

  final String? label;
  final String? hintText;
  final String? helperText;

  final bool enabled;
  final bool readOnly;

  final int minLines;
  final int? maxLines;
  final int? maxLength;

  final List<TextInputFormatter>? inputFormatters;

  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const CustomTextArea({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 4,
    this.maxLines = 6,
    this.maxLength,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      focusNode: focusNode,
      label: label,
      hintText: hintText,
      helperText: helperText,
      enabled: enabled,
      readOnly: readOnly,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      validator: validator,
      onChanged: onChanged,
    );
  }
}
