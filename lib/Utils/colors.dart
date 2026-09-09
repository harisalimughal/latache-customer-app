import 'package:flutter/material.dart';

class AppColor {
  // Legacy tokens (kept for widgets that already depend on them)
  static const headingTextColor = Color(0xFF994328);
  static const backgroundColor = Color(0xFFF0EDF3);
  static const buttoncolor = Color(0xFF73CAEB);
  static final buttonColor1 = Color(0xFF086FC4);
  static final fieldsColor = Color(0xFFE6F1F9);
  static final darkmodeColor = Color(0xFF141029);

  // Brand palette (Latache terracotta identity)
  static const primary = Color(0xFF994328);
  static const primaryDark = Color(0xFF7A331F);
  static const primaryLight = Color(0xFFC9825A);
  static const sand = Color(0xFFE0A15C);
  static const sandLight = Color(0xFFF3D9A4);
  static const cream = Color(0xFFFAF6F1);
  static const fieldFill = Color(0xFFF7F3EE);
  static const fieldBorder = Color(0xFFE7E1D8);
  static const textPrimary = Color(0xFF2A2320);
  static const textSecondary = Color(0xFF837B73);
  static const link = Color(0xFF2F6FDB);
  static const success = Color(0xFF2E9E6B);
  static const danger = Color(0xFFD2523F);

  /// The background of a success toast.
  ///
  /// Brand terracotta rather than [success] green: a confirmation is the app
  /// speaking, not a status signal, and a green slab is the one thing on
  /// screen that belongs to no other part of the palette. [success] stays
  /// green for the places where green *means* something — a wallet credit
  /// against a red debit, an online dot, a strong password.
  static const toastSuccess = primary;

  /// Warm terracotta wash used behind the verify / register cards.
  static const authBackdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryDark, primary, primaryLight],
    stops: [0.0, 0.45, 1.0],
  );

  /// Fill for the primary call-to-action buttons.
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA84E2F), primaryDark],
  );

  /// Gold sweep used on the wordmark over dark imagery.
  static const goldGradient = LinearGradient(colors: [sand, sandLight]);
}
