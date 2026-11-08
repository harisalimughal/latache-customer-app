import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latache/Utils/colors.dart';

/// The brand call-to-action: gradient fill, soft terracotta shadow, a subtle
/// press-in scale, and a built-in loading state so callers never have to swap
/// the button out for a spinner (which makes the layout jump).
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;
  final double borderRadius;

  /// Solid fill. When null the button uses [AppColor.primaryGradient].
  final Color? color;

  /// Terracotta glow under the button. Off for the flat login CTA.
  final bool shadow;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 54,
    this.borderRadius = 16,
    this.color,
    this.shadow = true,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
      onTap: _enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _enabled ? 1 : 0.65,
          duration: const Duration(milliseconds: 160),
          child: Container(
            height: widget.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.color,
              gradient: widget.color == null ? AppColor.primaryGradient : null,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: _enabled && widget.shadow
                  ? [
                      BoxShadow(
                        color: AppColor.primary.withValues(
                          alpha: _pressed ? 0.18 : 0.32,
                        ),
                        blurRadius: _pressed ? 10 : 20,
                        offset: Offset(0, _pressed ? 4 : 10),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.loading
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.4,
                      ),
                    )
                  : Row(
                      key: const ValueKey('label'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // A long label on a narrow button (or at a large text
                        // scale) shrinks to fit rather than overflowing — a
                        // clipped call-to-action is worse than a smaller one.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              style: AppFonts.body(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                        if (widget.icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(widget.icon, color: Colors.white, size: 19),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined/filled secondary button used for the social providers.
class SocialButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  final Widget leading;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double height;
  final double borderRadius;
  final double labelSize;
  final FontWeight labelWeight;
  final double gap;

  const SocialButton({
    super.key,
    required this.onTap,
    required this.label,
    required this.leading,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.height = 52,
    this.borderRadius = 14,
    this.labelSize = 15,
    this.labelWeight = FontWeight.w600,
    this.gap = 10,
  });

  /// The official multi-colour Google "G".
  static Widget googleMark({double size = 22}) =>
      SvgPicture.asset('assets/svg/googleLogo.svg', height: size, width: size);

  /// The Apple mark, tinted (white on the black button).
  static Widget appleMark({double size = 22, Color color = Colors.white}) =>
      SvgPicture.asset(
        'assets/svg/appleLogo.svg',
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );

  @override
  Widget build(BuildContext context) {
    final Color textColor = this.textColor ?? AppColor.textPrimary;
    final Color backgroundColor = this.backgroundColor ?? AppColor.surface;
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          side: BorderSide(color: borderColor ?? AppColor.fieldBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            SizedBox(width: gap),
            Text(
              label,
              style: AppFonts.body(
                fontSize: labelSize,
                fontWeight: labelWeight,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
