import 'package:flutter/material.dart';
import 'package:latache/core/theme/app_palette.dart';

/// The colours the screens are built with, read from the palette of the theme
/// on screen ([AppPalette.current]), so every screen follows light and dark.
///
/// Each name keeps the light value it always had. Where one old colour did two
/// jobs, the job decides the name: [primary] is terracotta as text, icons and
/// outlines, [brand] is terracotta as a fill under white text; [surface] is the
/// white of cards, and white text on a coloured fill stays `Colors.white`.
/// See `docs/DARK_THEME.md`.
///
/// These are getters, not constants, so they cannot be used inside `const`.
class AppColor {
  AppColor._();

  static AppPalette get _p => AppPalette.current;

  /// True while the dark theme is on screen. For the rare widget that must
  /// change something other than a colour token, such as Apple's button.
  static bool get isDark => _p.isDark;

  // Legacy tokens, from the original template: one use each, light only.
  static const headingTextColor = Color(0xFF994328);
  static const backgroundColor = Color(0xFFF0EDF3);
  static const buttoncolor = Color(0xFF73CAEB);
  static final buttonColor1 = Color(0xFF086FC4);
  static final fieldsColor = Color(0xFFE6F1F9);
  static final darkmodeColor = Color(0xFF141029);

  // Surfaces
  static Color get cream => _p.background;

  /// A page's own scaffold colour: always clear, so the ground painted behind
  /// every page (cream with soft colour by day, the terracotta gradient by
  /// night: `PageBackdrop`) shows through and the glass cards have something
  /// to blur.
  static Color get page => Colors.transparent;
  static Color get surface => _p.surface;
  static Color get surfaceRaised => _p.surfaceRaised;
  static Color get fieldFill => _p.fieldFill;
  static Color get fieldBorder => _p.border;
  static Color get tan => _p.tintStrong;
  static Color get tanLight => _p.tint;
  static Color get tanBorder => _p.borderStrong;
  static Color get disabledFill => _p.disabledFill;

  // Text
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get disabledText => _p.disabledText;

  /// White in both themes: text and icons on terracotta, green or red fills.
  static Color get onBrand => _p.onBrand;

  // Brand
  static Color get primary => _p.primary;
  static Color get primaryDark => _p.primaryStrong;
  static Color get primaryLight => _p.primaryLight;
  static Color get brand => _p.brand;
  static Color get brandDeep => _p.brandDeep;
  static Color get headerDark => _p.header;
  static Color get sand => _p.gold;
  static Color get sandLight => _p.goldOnHeader;
  static Color get goldSoft => _p.goldSoft;
  static Color get link => _p.link;
  static Color get star => _p.star;

  // Status
  static Color get success => _p.success;
  static Color get successLight => _p.successSoft;
  static Color get danger => _p.danger;
  static Color get dangerLight => _p.dangerSoft;
  static Color get warning => _p.warning;
  static Color get warningLight => _p.warningSoft;
  static Color get completeGreen => _p.completeGreen;

  /// Dimming behind sheets, dialogs and photos.
  static Color get scrim => _p.scrim;

  static Color get cardBorder => _p.cardBorder;
  static Color get blush => _p.blush;
  static Color get neutralSoft => _p.neutralSoft;
  static Color get pending => _p.pending;
  static Color get pendingSoft => _p.pendingSoft;
  static Color get pendingBorder => _p.pendingBorder;
  static Color get amber => _p.amber;
  static Color get amberSoft => _p.amberSoft;
  static Color get infoSoft => _p.infoSoft;
  static Color get shimmerBase => _p.shimmerBase;
  static Color get shimmerHighlight => _p.shimmerHighlight;

  /// The background of a success toast.
  ///
  /// Brand terracotta rather than [success] green: a confirmation is the app
  /// speaking, not a status signal. [success] stays green for the places where
  /// green *means* something — a wallet credit, an online dot, a strong
  /// password.
  static Color get toastSuccess => _p.brand;

  /// Terracotta wash behind every page header.
  static LinearGradient get headerGradient => _p.headerGradient;

  /// Warm terracotta wash used behind the verify / register cards.
  static LinearGradient get authBackdrop => _p.authGradient;

  /// Fill for the primary call-to-action buttons.
  static LinearGradient get primaryGradient => _p.brandGradient;

  /// The big terracotta panel behind a dashboard's greeting and balance.
  static LinearGradient get heroGradient => _p.heroGradient;

  /// Terracotta band behind headers.
  static LinearGradient get bandGradient => _p.bandGradient;

  /// Dark brown text and icons on a gold fill, the same in both themes.
  static const Color onGold = Color(0xFF7A331F);

  /// Dark text on a white pill that stays white in both themes (the buttons
  /// on a terracotta card).
  static const Color onLight = Color(0xFF2A2320);

  /// Gold sweep used on the wordmark over dark imagery.
  static LinearGradient get goldGradient => _p.goldGradient;
}
