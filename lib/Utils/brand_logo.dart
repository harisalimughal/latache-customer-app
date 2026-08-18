import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latache/Utils/colors.dart';

const String _camelAsset = 'assets/images/camel.png';
const String _textLogoAsset = 'assets/svg/text_logo.svg';

/// Native aspect ratio of `text_logo.svg` (width / height), used so callers
/// only have to pick a height and the wordmark keeps its proportions.
const double kTextLogoAspectRatio = 185 / 74;

/// The camel emblem, cropped to a circle. `camel.png` already ships on its own
/// warm cream backdrop, so clipping it to a circle is all that's needed to
/// read as a badge — no extra background painting.
class CamelMark extends StatelessWidget {
  final double size;
  final bool glow;

  const CamelMark({super.key, required this.size, this.glow = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColor.sand.withValues(alpha: 0.35),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ClipOval(child: Image.asset(_camelAsset, fit: BoxFit.cover)),
    );
  }
}

/// The "Latache" wordmark + Arabic tagline, vectorised in `text_logo.svg`.
/// Its fills are already brand browns/golds, so it reads on both the cream
/// auth cards and the dark splash backdrop without any extra tinting.
class TextLogo extends StatelessWidget {
  final double height;

  /// Flattens the wordmark to a single colour. Left null the SVG keeps its own
  /// brown/gold fills, which is right on cream but muddy on the terracotta
  /// dashboard header — that caller passes white.
  final Color? color;

  const TextLogo({super.key, this.height = 32, this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _textLogoAsset,
      height: height,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}

/// Camel emblem + wordmark side by side, in that order. This is the lockup
/// used at the top of the auth cards (login, verify, register).
class BrandLockup extends StatelessWidget {
  final double height;
  final double gap;

  const BrandLockup({super.key, this.height = 46, this.gap = 12});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CamelMark(size: height * 1.15),
        SizedBox(width: gap),
        TextLogo(height: height * 0.62),
      ],
    );
  }
}
