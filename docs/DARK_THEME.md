# Dark theme

Customer app. The same palette, names and values are in the tasker app; keep the two in step.

## Status

Dark mode is **on** (`kDarkModeReady = true` in `lib/core/theme/theme_controller.dart`).
Every screen follows the theme.

- **Header toggle:** on the Home header between the language globe and the bell (`ThemeToggleButton` in `lib/Home/widgets/brand_top_bar.dart`). A sun in light mode, a crescent moon with stars
  in dark. Tapping it morphs one into the other while the new theme spreads
  across the screen in a circle from the button (`theme_reveal.dart`). With
  "reduce motion" on, it switches instantly.
- **Profile → Appearance:** System / Light / Dark, with live previews.

## The page gradient

By night every page stands on a terracotta → warm-black gradient with an
orange glow and a soft cream glow, painted by `lib/core/theme/page_backdrop.dart`
(its colours are the constants at the top of that file). Pages opt in by using
`AppColor.page` as their scaffold colour (clear in dark, flat cream in light);
the theme's default scaffold colour is clear in dark too. The gradient is
painted once behind the whole app (`MaterialApp.builder`) and again behind each
page that slides in (`PageBackdropTransitions` for Material routes, and
`PageBackdrop(child: …)` around the pages of `PageTransition` routes in
`router.dart`), so a see-through page never shows the one beneath it.

New pages: `Scaffold(backgroundColor: AppColor.page, …)`. Custom routes:
wrap the page in `PageBackdrop`. Keep glows soft: a test checks the grey
caption text still passes WCAG AA on the lightest points.

## How it works

```
AppPalette.light / AppPalette.dark        lib/core/theme/app_palette.dart
      │  ThemeExtension inside AppTheme.light / AppTheme.dark
      ▼
MaterialApp(theme, darkTheme, themeMode: ThemeController.themeMode)
      │  builder: ThemeReveal(child: PaletteScope(child: …))
      ▼
PaletteScope sets AppPalette.current and rebuilds every screen on a change
      ▼
AppColor.x  →  AppPalette.current.x       lib/Utils/colors.dart (getters)
```

`AppColor` names keep their light values exactly, so light mode looks as it
always did. They are getters, so they **cannot be used inside `const`**.

## Writing new UI

- Use `AppColor` (or `context.palette`). Never `Color(0xFF…)`, never
  `Colors.white` as a surface.
- Pick by job, not by look:

| Job | Use |
|---|---|
| Page ground | `AppColor.cream` |
| Card, panel, field background | `AppColor.surface` / `AppColor.fieldFill` |
| Sheet, dialog | `AppColor.surfaceRaised` (the theme already does this) |
| Text | `AppColor.textPrimary` / `AppColor.textSecondary` |
| Terracotta text, icon, outline | `AppColor.primary` (`primaryDark` for stronger) |
| Terracotta fill under white text | `AppColor.brand` / `AppColor.brandDeep` / `AppColor.primaryGradient` |
| Text on terracotta, green or red fills | `Colors.white` (same in both themes) |
| Text on a gold fill | `AppColor.onGold` |
| Text on a white pill that stays white | `AppColor.onLight` |
| Hairlines, card edges | `AppColor.fieldBorder`, `AppColor.cardBorder` |
| Waiting / pending | `AppColor.pending` on `AppColor.pendingSoft` |
| Header bands | `AppColor.headerGradient`, `AppColor.heroGradient`, `AppColor.bandGradient` |

- A widget parameter that defaults to a colour cannot have `= AppColor.x`
  (not constant): make it `Color?` and resolve it at the top of `build`:
  `final Color color = this.color ?? AppColor.primary;`
- Glass on a terracotta header stays `Colors.white.withValues(alpha: …)`.
- The call screens stay dark in both themes.

## Changing the palette

Edit both apps' `app_palette.dart` (identical files). `test/dark_theme_setup_test.dart`
checks that light still equals the original colours and that dark text passes
WCAG AA on every surface it is used on.

## Testing

Pump with `theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: ThemeMode.dark`
and `builder: (_, child) => PaletteScope(child: child!)`. If a test switches
theme and trips a `debugSize == size` text assertion, call
`await tester.runAsync(GoogleFonts.pendingFonts);` after the first pump.
