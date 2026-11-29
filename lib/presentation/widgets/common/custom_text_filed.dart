import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final ValueChanged<String>? onSubmitted;
  final int maxLines;
  final bool enabled;
  final Color? borderColor;
  final Color? activeBorderColor;

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.inputFormatters,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onSubmitted,
    this.maxLines = 1,
    this.enabled = true,
    this.borderColor,
    this.activeBorderColor,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  // ignore: unused_field
  bool _focused = false;

  static const double _shadow = 3;
  static const double _radius = 16;

  @override
  void initState() {
    super.initState();
    _attachFocusNode();
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChange);
      if (_ownsFocusNode) _focusNode.dispose();
      _attachFocusNode();
    }
  }

  void _attachFocusNode() {
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_handleFocusChange);
    _focused = _focusNode.hasFocus;
  }

  void _handleFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, {double width = 3}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: BorderSide(width: width, color: color),
      );

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller?.text,
      validator: widget.validator,
      builder: (fieldState) {
        final hasError = fieldState.hasError;
        final errorColor = const Color(0xFFB3261E);
        final effectiveActiveColor =
            widget.activeBorderColor ?? AppColors.activeBorderColor;
        final effectiveBorderColor = widget.borderColor ??
            widget.activeBorderColor ??
            AppColors.activeBorderColor;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: _shadow, bottom: _shadow),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  boxShadow: [
                    BoxShadow(
                      color: hasError
                          ? errorColor
                          : (_focused
                              ? effectiveActiveColor
                              : effectiveBorderColor),
                      offset: const Offset(_shadow, _shadow),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  onChanged: (value) {
                    fieldState.didChange(value);
                    widget.onChanged?.call(value);
                  },
                  onSubmitted: widget.onSubmitted,
                  maxLines: widget.maxLines,
                  enabled: widget.enabled,
                  autocorrect: widget.autocorrect,
                  enableSuggestions: widget.enableSuggestions,
                  textCapitalization: widget.textCapitalization,
                  autofillHints: widget.autofillHints,
                  inputFormatters: widget.inputFormatters,
                  cursorColor: effectiveActiveColor,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    fontFamily: 'Sora',
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    labelText: widget.labelText,
                    labelStyle: TextStyle(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    floatingLabelStyle: TextStyle(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: hasError ? errorColor : effectiveActiveColor,
                    ),
                    hintStyle: TextStyle(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                    prefixIcon: widget.prefixIcon,
                    suffixIcon: widget.suffixIcon,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    enabledBorder: _border(effectiveBorderColor),
                    focusedBorder: _border(
                      hasError ? errorColor : effectiveActiveColor,
                      width: hasError ? 2 : 3,
                    ),
                    disabledBorder: _border(effectiveBorderColor),
                  ),
                ),
              ),
            ),
            if (fieldState.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 4, right: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 16,
                      color: errorColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        fieldState.errorText!,
                        style: const TextStyle(
                          color: Color(0xFFB3261E),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Sora',
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
