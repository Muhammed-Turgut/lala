import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lala/core/constants/app_colors.dart';

import 'custom_text_filed.dart'; // dosya yolunu kendi projenize göre düzeltin

class CustomPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final Widget? prefixIcon;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  const CustomPasswordField({
    super.key,
    this.controller,
    this.hintText = 'Şifre',
    this.labelText,
    this.textInputAction,
    this.onChanged,
    this.validator,
    this.prefixIcon = const Icon(Icons.lock_outline),
    this.focusNode,
    this.inputFormatters,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: widget.controller,
      hintText: widget.hintText,
      labelText: widget.labelText,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      validator: widget.validator,
      prefixIcon: widget.prefixIcon,
      focusNode: widget.focusNode,
      inputFormatters: widget.inputFormatters,
      autofillHints: const [AutofillHints.password],
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: TextCapitalization.none,
      enabled: widget.enabled,
      suffixIcon: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.activeBorderColor,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}
