import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/Utils/colors.dart';

/// Six-box verification code input.
///
/// Beyond the plain per-digit fields it handles the three things people
/// actually do with an OTP: pasting the whole code at once, backspacing across
/// box boundaries, and finishing the last digit (which fires [onCompleted] so
/// the caller can submit without a second tap). Call [OtpInputState.shake] via
/// a [GlobalKey] to reject a wrong code.
class OtpInput extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool enabled;

  const OtpInput({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
  });

  @override
  State<OtpInput> createState() => OtpInputState();
}

class OtpInputState extends State<OtpInput>
    with SingleTickerProviderStateMixin {
  late final List<TextEditingController> _controllers = List.generate(
    widget.length,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _nodes = List.generate(
    widget.length,
    (_) => FocusNode(),
  );

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final Animation<double> _shake = TweenSequence<double>(
    [
      TweenSequenceItem(tween: Tween(begin: 0, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: -10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 0), weight: 1),
    ],
  ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

  bool _invalid = false;

  String get code => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    for (final node in _nodes) {
      node.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _shakeController.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.removeListener(_onFocusChanged);
      n.dispose();
    }
    super.dispose();
  }

  /// Rejects the current code: flashes the boxes red and shakes them.
  void shake() {
    setState(() => _invalid = true);
    HapticFeedback.mediumImpact();
    _shakeController.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _invalid = false);
    });
  }

  void clear({bool focusFirst = true}) {
    for (final c in _controllers) {
      c.clear();
    }
    if (focusFirst) _nodes.first.requestFocus();
    setState(() {});
    widget.onChanged?.call('');
  }

  void _emit() {
    final value = code;
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      FocusScope.of(context).unfocus();
      widget.onCompleted?.call(value);
    }
  }

  void _onDigitChanged(int index, String raw) {
    // A paste (or an SMS autofill) lands as a multi-character string in one
    // box; spread it across the remaining boxes instead of truncating it.
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var i = 0; i < widget.length; i++) {
        final target = index + i;
        if (target >= widget.length || i >= digits.length) break;
        _controllers[target].text = digits[i];
      }
      final next = (index + digits.length).clamp(0, widget.length - 1);
      _nodes[next].requestFocus();
      setState(() {});
      _emit();
      return;
    }

    _controllers[index].text = digits;
    _controllers[index].selection = TextSelection.collapsed(
      offset: digits.length,
    );

    if (digits.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    }
    setState(() {});
    _emit();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.backspace) {
      return KeyEventResult.ignored;
    }
    final index = _nodes.indexWhere((n) => n.hasFocus);
    if (index > 0 && _controllers[index].text.isEmpty) {
      _controllers[index - 1].clear();
      _nodes[index - 1].requestFocus();
      setState(() {});
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _box(int index) {
    final filled = _controllers[index].text.isNotEmpty;
    final focused = _nodes[index].hasFocus;

    final Color borderColor = _invalid
        ? AppColor.danger
        : focused
        ? AppColor.primary
        : filled
        ? AppColor.primaryLight
        : AppColor.fieldBorder;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 58,
          decoration: BoxDecoration(
            color: _invalid
                ? AppColor.danger.withValues(alpha: 0.06)
                : focused
                ? AppColor.surface
                : AppColor.fieldFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: focused || _invalid ? 1.8 : 1.2,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: AppColor.primary.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: _controllers[index],
            focusNode: _nodes[index],
            enabled: widget.enabled,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            // Not capped at 1 so a pasted code arrives whole in `onChanged`.
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            showCursor: false,
            autofillHints: index == 0
                ? const [AutofillHints.oneTimeCode]
                : null,
            style: AppFonts.body(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _invalid ? AppColor.danger : AppColor.textPrimary,
            ),
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (v) => _onDigitChanged(index, v),
            onTap: () {
              _controllers[index].selection = TextSelection.collapsed(
                offset: _controllers[index].text.length,
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onKeyEvent: _onKey,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) =>
            Transform.translate(offset: Offset(_shake.value, 0), child: child),
        child: Row(children: List.generate(widget.length, _box)),
      ),
    );
  }
}
