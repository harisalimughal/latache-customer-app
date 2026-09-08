import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';

/// Two soft light blooms that stop the flat terracotta wash from banding on
/// large screens. Sits behind the card on every full-screen auth step.
class AuthBackdropGlow extends StatelessWidget {
  const AuthBackdropGlow({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _blob(240, AppColor.sandLight.withValues(alpha: 0.20)),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: _blob(280, AppColor.primaryDark.withValues(alpha: 0.35)),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
