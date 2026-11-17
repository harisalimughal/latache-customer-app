import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/Utils/colors.dart';

/// The single text input used across the auth flow.
///
/// It tracks focus itself so the fill, border and prefix icon can warm up when
/// the field is active — that focus cue is what makes a stack of identical
/// fields readable at a glance.
class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  final bool isPassword;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final IconData? icon;
  final Widget? prefix;
  final FocusNode? focusNode;
  final void Function(String)? onFieldSubmitted;
  final void Function(String)? onChanged;
  final double borderRadius;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool enabled;

  /// Resting fill. Defaults to the warm cream used on the register/verify
  /// cards; the login screen passes white for its flat, outlined look.
  final Color? fillColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? contentPadding;
  final double fontSize;

  /// Text colour, for a field that should read as quieter than the rest, like
  /// a value that cannot be edited.
  final Color? textColor;

  /// Shown at the end of the field. A password field keeps its show/hide eye.
  final Widget? suffix;

  /// More than one for a free-text box such as a bio.
  final int maxLines;
  final int? minLines;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.validator,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.icon,
    this.prefix,
    this.focusNode,
    this.onFieldSubmitted,
    this.onChanged,
    this.borderRadius = 16,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.enabled = true,
    this.fillColor,
    this.borderColor,
    this.contentPadding,
    this.fontSize = 15,
    this.textColor,
    this.suffix,
    this.maxLines = 1,
    this.minLines,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _ownsFocusNode = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus != _focused) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color fill = widget.fillColor ?? AppColor.fieldFill;
    final Color borderColor = widget.borderColor ?? AppColor.fieldBorder;
    final Widget? prefix =
        widget.prefix ??
        (widget.icon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: _focused ? AppColor.primary : AppColor.textSecondary,
                ),
              ));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: AppColor.primary.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        obscureText: widget.isPassword && _obscure,
        maxLines: widget.isPassword ? 1 : widget.maxLines,
        minLines: widget.isPassword ? 1 : widget.minLines,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        onFieldSubmitted: widget.onFieldSubmitted,
        onChanged: widget.onChanged,
        validator: widget.validator,
        style: AppFonts.body(
          fontSize: widget.fontSize,
          fontWeight: FontWeight.w500,
          color: widget.textColor ?? AppColor.textPrimary,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              widget.contentPadding ??
              const EdgeInsets.symmetric(vertical: 17, horizontal: 18),
          filled: true,
          fillColor: _focused ? AppColor.surface : fill,
          hintText: widget.hintText,
          hintStyle: AppFonts.body(
            fontSize: widget.fontSize - 0.5,
            fontWeight: FontWeight.w400,
            color: AppColor.textSecondary,
          ),
          errorStyle: AppFonts.body(fontSize: 12, fontWeight: FontWeight.w500),
          // A narrow field, like the phone number beside its dial code, would
          // otherwise cut the message off after a word or two.
          errorMaxLines: 3,
          prefixIcon: prefix,
          prefixIconConstraints: widget.icon == null
              ? null
              : const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: widget.isPassword
              ? IconButton(
                  splashRadius: 20,
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColor.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : widget.suffix,
          border: _border(borderColor),
          enabledBorder: _border(borderColor),
          disabledBorder: _border(borderColor),
          focusedBorder: _border(AppColor.primary, width: 1.4),
          errorBorder: _border(AppColor.danger, width: 1.2),
          focusedErrorBorder: _border(AppColor.danger, width: 1.4),
        ),
      ),
    );
  }
}
