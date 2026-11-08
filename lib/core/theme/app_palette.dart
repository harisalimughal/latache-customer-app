import 'package:flutter/material.dart';

/// The app's colours as named roles, in a light and a dark version.
///
/// Read it from the theme, never from a constant, so a screen follows the
/// theme the person picked:
///
/// ```dart
/// final AppPalette palette = context.palette;
/// Container(color: palette.surface, child: Text('Hi', style: TextStyle(color: palette.textPrimary)));
/// ```
///
/// The light values are exactly the old `AppColor` constants, so a screen
/// moved over to the palette looks the same in light mode as before. The
/// dark values keep the terracotta identity on a warm near-black, and every
/// text colour passes WCAG AA on the surfaces it is meant for
/// (`test/app_palette_test.dart` checks this).
///
/// The same tokens, names and values exist in both Latache apps. Change one
/// and change the other. See `docs/DARK_THEME.md`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.fieldFill,
    required this.tint,
    required this.tintStrong,
    required this.border,
    required this.borderStrong,
    required this.cardBorder,
    required this.blush,
    required this.neutralSoft,
    required this.disabledFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.disabledText,
    required this.onBrand,
    required this.primary,
    required this.primaryStrong,
    required this.primaryLight,
    required this.primarySoft,
    required this.brand,
    required this.brandDeep,
    required this.header,
    required this.gold,
    required this.goldSoft,
    required this.goldOnHeader,
    required this.star,
    required this.link,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.pending,
    required this.pendingSoft,
    required this.pendingBorder,
    required this.amber,
    required this.amberSoft,
    required this.infoSoft,
    required this.completeGreen,
    required this.shadow,
    required this.scrim,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.brandGradient,
    required this.headerGradient,
    required this.authGradient,
    required this.heroGradient,
    required this.bandGradient,
    required this.goldGradient,
  });

  /// True for the dark palette. For the rare case a widget must branch, such
  /// as picking a different illustration; colours should come from tokens.
  final bool isDark;

  // Surfaces

  /// Page ground behind everything. Was `AppColor.cream`.
  final Color background;

  /// Cards, list rows, the white panels. Was `Colors.white` used as a surface.
  final Color surface;

  /// Sheets, dialogs, popup menus: things that sit above a surface.
  final Color surfaceRaised;

  /// Text fields and other inset areas. Was `AppColor.fieldFill`.
  final Color fieldFill;

  /// Warm brand wash: selected rows, chips, soft panels. Was `AppColor.tanLight`.
  final Color tint;

  /// A stronger warm wash. Was `AppColor.tan`.
  final Color tintStrong;

  /// Hairlines, dividers, field outlines. Was `AppColor.fieldBorder`.
  final Color border;

  /// Warm outline of brand-tinted controls. Was `AppColor.tanBorder`.
  final Color borderStrong;

  /// Hairline around a card. Was `kCardBorder`.
  final Color cardBorder;

  /// Soft terracotta-cream panel inside a card or header.
  final Color blush;

  /// Grey chip behind a neutral status.
  final Color neutralSoft;

  /// Fill of a disabled button. Was `AppColor.disabledFill`.
  final Color disabledFill;

  // Text

  /// Headings and body text. Was `AppColor.textPrimary`.
  final Color textPrimary;

  /// Supporting text, captions, inactive icons. Was `AppColor.textSecondary`.
  final Color textSecondary;

  /// Text and icons on a disabled control. Was `AppColor.disabledText`.
  final Color disabledText;

  /// Text and icons on [brand], [brandGradient] and the headers: white in both themes.
  final Color onBrand;

  // Brand

  /// Terracotta as an accent on a surface: links, icons, selected text, outlines. Lifted in dark so it reads on near-black. Was `AppColor.primary`.
  final Color primary;

  /// Emphasised accent text. Was `AppColor.primaryDark` when used for text or icons.
  final Color primaryStrong;

  /// Soft terracotta accents. Was `AppColor.primaryLight`.
  final Color primaryLight;

  /// Faint terracotta wash behind a selected item. Replaces `AppColor.primary.withValues(alpha: 0.05-0.10)`.
  final Color primarySoft;

  /// Solid fill of a filled brand control that carries [onBrand] text. Was `AppColor.primary` used as a background.
  final Color brand;

  /// Deeper terracotta fill, with [onBrand] text. Was `AppColor.primaryDark` used as a background.
  final Color brandDeep;

  /// Solid header colour. Was `AppColor.headerDark` (tasker) used as a fill.
  final Color header;

  // Accents

  /// Sand accent. Was `AppColor.sand`.
  final Color gold;

  /// Pale sand fill. Was `AppColor.sandLight` used as a background.
  final Color goldSoft;

  /// Sand text or icons on a terracotta header. Was `AppColor.sandLight` used on a header.
  final Color goldOnHeader;

  /// Rating stars.
  final Color star;

  /// Inline links. Was `AppColor.link`.
  final Color link;

  // Status

  /// Was `AppColor.success`.
  final Color success;

  /// Was `AppColor.successLight`.
  final Color successSoft;

  /// Was `AppColor.danger`.
  final Color danger;

  /// Was `AppColor.dangerLight`.
  final Color dangerSoft;

  /// Was `AppColor.warning`.
  final Color warning;

  /// Was `AppColor.warningLight`.
  final Color warningSoft;

  /// Dark gold for waiting states: payment due, paused, pending.
  final Color pending;

  /// Pale gold note behind [pending] text.
  final Color pendingSoft;

  /// Outline of a [pendingSoft] note.
  final Color pendingBorder;

  /// Amber status text.
  final Color amber;

  /// Amber status chip.
  final Color amberSoft;

  /// Pale blue chip behind [link]-coloured text.
  final Color infoSoft;

  /// Fill of the green completion buttons, with [onBrand] text. Was `AppColor.completeGreen`.
  final Color completeGreen;

  // Effects

  /// Colour of drop shadows. Use [cardShadow] for the standard card shadow.
  final Color shadow;

  /// Dimming behind sheets, dialogs and image overlays.
  final Color scrim;

  /// Loading skeleton fill.
  final Color shimmerBase;

  /// Loading skeleton shine.
  final Color shimmerHighlight;

  // Gradients

  /// Fill of the primary buttons, with [onBrand] text. Was `AppColor.primaryGradient`.
  final LinearGradient brandGradient;

  /// Terracotta wash behind page headers; deeper in dark so it does not glare. Was `AppColor.headerGradient`.
  final LinearGradient headerGradient;

  /// Backdrop of the sign-in and verify cards. Was `AppColor.authBackdrop`.
  final LinearGradient authGradient;

  /// The big terracotta panel behind a dashboard's greeting and balance.
  final LinearGradient heroGradient;

  /// Terracotta band behind the customer app's headers: the button colours in light, deep in dark.
  final LinearGradient bandGradient;

  /// Gold sweep on the wordmark. Was `AppColor.goldGradient`.
  final LinearGradient goldGradient;

  /// The standard soft shadow under a card. On a dark ground a shadow barely
  /// shows, so in dark mode give cards a [border] as well: that is what
  /// separates them there.
  List<BoxShadow> get cardShadow => [
        BoxShadow(color: shadow, blurRadius: isDark ? 18 : 16, offset: const Offset(0, 6)),
      ];

  static const AppPalette light = AppPalette(
    isDark: false,
    background: Color(0xFFFAF6F1),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    fieldFill: Color(0xFFF7F3EE),
    tint: Color(0xFFF6EDE1),
    tintStrong: Color(0xFFEBDCC4),
    border: Color(0xFFE7E1D8),
    borderStrong: Color(0xFFE3CFAE),
    cardBorder: Color(0xFFF0E8DE),
    blush: Color(0xFFF1E2D6),
    neutralSoft: Color(0xFFEFEDEA),
    disabledFill: Color(0xFFE9D8BC),
    textPrimary: Color(0xFF2A2320),
    textSecondary: Color(0xFF837B73),
    disabledText: Color(0xFFB08B62),
    onBrand: Color(0xFFFFFFFF),
    primary: Color(0xFF994328),
    primaryStrong: Color(0xFF7A331F),
    primaryLight: Color(0xFFC9825A),
    primarySoft: Color(0x14994328),
    brand: Color(0xFF994328),
    brandDeep: Color(0xFF7A331F),
    header: Color(0xFF7E3520),
    gold: Color(0xFFE0A15C),
    goldSoft: Color(0xFFF3D9A4),
    goldOnHeader: Color(0xFFF3D9A4),
    star: Color(0xFFF5B301),
    link: Color(0xFF2F6FDB),
    success: Color(0xFF2E9E6B),
    successSoft: Color(0xFFE4F5EC),
    danger: Color(0xFFD2523F),
    dangerSoft: Color(0xFFFDECE9),
    warning: Color(0xFFE08A1E),
    warningSoft: Color(0xFFFFF1DF),
    pending: Color(0xFF9A6B21),
    pendingSoft: Color(0xFFFFFBEB),
    pendingBorder: Color(0xFFF3E2B3),
    amber: Color(0xFF8A5A00),
    amberSoft: Color(0xFFFFF1BF),
    infoSoft: Color(0xFFE7F0FC),
    completeGreen: Color(0xFF16A34A),
    shadow: Color(0x1A2A2320),
    scrim: Color(0x73000000),
    shimmerBase: Color(0xFFE8DFD4),
    shimmerHighlight: Color(0xFFF9F4ED),
    brandGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFA84E2F), Color(0xFF7A331F)]),
    headerGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF8E3D24), Color(0xFF7E3520)]),
    authGradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF7A331F), Color(0xFF994328), Color(0xFFC9825A)], stops: [0.0, 0.45, 1.0]),
    heroGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFA9583A), Color(0xFF7E3520)]),
    bandGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFA84E2F), Color(0xFF7A331F)]),
    goldGradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xFFE0A15C), Color(0xFFF3D9A4)]),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    background: Color(0xFF15110E),
    surface: Color(0xFF1E1915),
    surfaceRaised: Color(0xFF28211C),
    fieldFill: Color(0xFF241D19),
    tint: Color(0xFF2C221B),
    tintStrong: Color(0xFF3A2C21),
    border: Color(0xFF352C26),
    borderStrong: Color(0xFF4A3A2D),
    cardBorder: Color(0xFF2E2621),
    blush: Color(0xFF33261E),
    neutralSoft: Color(0xFF2A2420),
    disabledFill: Color(0xFF3A2F27),
    textPrimary: Color(0xFFF2EBE4),
    textSecondary: Color(0xFFADA196),
    disabledText: Color(0xFF7D6A5A),
    onBrand: Color(0xFFFFFFFF),
    primary: Color(0xFFE2865F),
    primaryStrong: Color(0xFFF0A583),
    primaryLight: Color(0xFFC9825A),
    primarySoft: Color(0x24E2865F),
    brand: Color(0xFFB4542F),
    brandDeep: Color(0xFF8E3E22),
    header: Color(0xFF8E3E22),
    gold: Color(0xFFE8AE6C),
    goldSoft: Color(0xFF4A3A22),
    goldOnHeader: Color(0xFFF3D9A4),
    star: Color(0xFFF5B301),
    link: Color(0xFF8AB0F7),
    success: Color(0xFF4CC38A),
    successSoft: Color(0xFF17301F),
    danger: Color(0xFFF07A66),
    dangerSoft: Color(0xFF3B1D18),
    warning: Color(0xFFF2A54A),
    warningSoft: Color(0xFF3A2A14),
    pending: Color(0xFFE3B65E),
    pendingSoft: Color(0xFF33281A),
    pendingBorder: Color(0xFF4A3A22),
    amber: Color(0xFFE8BE6A),
    amberSoft: Color(0xFF3A2E14),
    infoSoft: Color(0xFF1B2638),
    completeGreen: Color(0xFF16A34A),
    shadow: Color(0x80000000),
    scrim: Color(0x99000000),
    shimmerBase: Color(0xFF2A231E),
    shimmerHighlight: Color(0xFF362D27),
    brandGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFB85A35), Color(0xFF8E3E22)]),
    headerGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF5E2615), Color(0xFF3E1A0F)]),
    authGradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2E140B), Color(0xFF5E2615), Color(0xFF8E3E22)], stops: [0.0, 0.45, 1.0]),
    heroGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF6E2E1B), Color(0xFF3E1A0F)]),
    bandGradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF5E2615), Color(0xFF3E1A0F)]),
    goldGradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xFFE0A15C), Color(0xFFF3D9A4)]),
  );

  /// The palette of the theme on screen, kept up to date by [PaletteScope].
  /// `AppColor` reads from it, which is how the screens built on `AppColor`
  /// follow light and dark. New code can use `context.palette` instead.
  static AppPalette current = light;

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? fieldFill,
    Color? tint,
    Color? tintStrong,
    Color? border,
    Color? borderStrong,
    Color? cardBorder,
    Color? blush,
    Color? neutralSoft,
    Color? disabledFill,
    Color? textPrimary,
    Color? textSecondary,
    Color? disabledText,
    Color? onBrand,
    Color? primary,
    Color? primaryStrong,
    Color? primaryLight,
    Color? primarySoft,
    Color? brand,
    Color? brandDeep,
    Color? header,
    Color? gold,
    Color? goldSoft,
    Color? goldOnHeader,
    Color? star,
    Color? link,
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? warningSoft,
    Color? pending,
    Color? pendingSoft,
    Color? pendingBorder,
    Color? amber,
    Color? amberSoft,
    Color? infoSoft,
    Color? completeGreen,
    Color? shadow,
    Color? scrim,
    Color? shimmerBase,
    Color? shimmerHighlight,
    LinearGradient? brandGradient,
    LinearGradient? headerGradient,
    LinearGradient? authGradient,
    LinearGradient? heroGradient,
    LinearGradient? bandGradient,
    LinearGradient? goldGradient,
  }) =>
      AppPalette(
        isDark: isDark ?? this.isDark,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        surfaceRaised: surfaceRaised ?? this.surfaceRaised,
        fieldFill: fieldFill ?? this.fieldFill,
        tint: tint ?? this.tint,
        tintStrong: tintStrong ?? this.tintStrong,
        border: border ?? this.border,
        borderStrong: borderStrong ?? this.borderStrong,
        cardBorder: cardBorder ?? this.cardBorder,
        blush: blush ?? this.blush,
        neutralSoft: neutralSoft ?? this.neutralSoft,
        disabledFill: disabledFill ?? this.disabledFill,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        disabledText: disabledText ?? this.disabledText,
        onBrand: onBrand ?? this.onBrand,
        primary: primary ?? this.primary,
        primaryStrong: primaryStrong ?? this.primaryStrong,
        primaryLight: primaryLight ?? this.primaryLight,
        primarySoft: primarySoft ?? this.primarySoft,
        brand: brand ?? this.brand,
        brandDeep: brandDeep ?? this.brandDeep,
        header: header ?? this.header,
        gold: gold ?? this.gold,
        goldSoft: goldSoft ?? this.goldSoft,
        goldOnHeader: goldOnHeader ?? this.goldOnHeader,
        star: star ?? this.star,
        link: link ?? this.link,
        success: success ?? this.success,
        successSoft: successSoft ?? this.successSoft,
        danger: danger ?? this.danger,
        dangerSoft: dangerSoft ?? this.dangerSoft,
        warning: warning ?? this.warning,
        warningSoft: warningSoft ?? this.warningSoft,
        pending: pending ?? this.pending,
        pendingSoft: pendingSoft ?? this.pendingSoft,
        pendingBorder: pendingBorder ?? this.pendingBorder,
        amber: amber ?? this.amber,
        amberSoft: amberSoft ?? this.amberSoft,
        infoSoft: infoSoft ?? this.infoSoft,
        completeGreen: completeGreen ?? this.completeGreen,
        shadow: shadow ?? this.shadow,
        scrim: scrim ?? this.scrim,
        shimmerBase: shimmerBase ?? this.shimmerBase,
        shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
        brandGradient: brandGradient ?? this.brandGradient,
        headerGradient: headerGradient ?? this.headerGradient,
        authGradient: authGradient ?? this.authGradient,
        heroGradient: heroGradient ?? this.heroGradient,
        bandGradient: bandGradient ?? this.bandGradient,
        goldGradient: goldGradient ?? this.goldGradient,
      );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      tintStrong: Color.lerp(tintStrong, other.tintStrong, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      blush: Color.lerp(blush, other.blush, t)!,
      neutralSoft: Color.lerp(neutralSoft, other.neutralSoft, t)!,
      disabledFill: Color.lerp(disabledFill, other.disabledFill, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      header: Color.lerp(header, other.header, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      goldOnHeader: Color.lerp(goldOnHeader, other.goldOnHeader, t)!,
      star: Color.lerp(star, other.star, t)!,
      link: Color.lerp(link, other.link, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      pendingSoft: Color.lerp(pendingSoft, other.pendingSoft, t)!,
      pendingBorder: Color.lerp(pendingBorder, other.pendingBorder, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      completeGreen: Color.lerp(completeGreen, other.completeGreen, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
      brandGradient: LinearGradient.lerp(brandGradient, other.brandGradient, t)!,
      headerGradient: LinearGradient.lerp(headerGradient, other.headerGradient, t)!,
      authGradient: LinearGradient.lerp(authGradient, other.authGradient, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      bandGradient: LinearGradient.lerp(bandGradient, other.bandGradient, t)!,
      goldGradient: LinearGradient.lerp(goldGradient, other.goldGradient, t)!,
    );
  }
}

/// `context.palette` — the palette of the theme in effect here.
extension AppPaletteContext on BuildContext {
  /// Falls back to the light palette where no app theme is above, such as a
  /// bare test, rather than failing.
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  bool get isDarkMode => palette.isDark;
}
