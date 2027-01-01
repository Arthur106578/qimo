import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 「安排本」的视觉语言：清爽的纸面笔记本——纸白、墨字、一抹蓝绿强调色。
///
/// 浅色是设计 token：primary #2F7CF6 / paper #F6F7F9 / card #FFFFFF /
/// ink #1E2430 / ink.secondary #6B7280 / line #E5E8EE。
/// 深色按同一套明度关系反相，背景 #14181F。
abstract final class BookText {
  static const display = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const headline = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const body = TextStyle(fontSize: 16, height: 1.55);
  static const callout = TextStyle(fontSize: 15, height: 1.5);
  static const caption = TextStyle(fontSize: 13, height: 1.4);
}

/// 一组随主题变化的颜色，页面里通过 `BookPalette.of(context)` 取。
class BookPalette {
  const BookPalette({
    required this.ink,
    required this.inkSoft,
    required this.paper,
    required this.card,
    required this.line,
    required this.accent,
    required this.accentDeep,
    required this.accentWash,
    required this.danger,
  });

  final Color ink;
  final Color inkSoft;
  final Color paper;
  final Color card;
  final Color line;
  final Color accent;
  final Color accentDeep;
  final Color accentWash;
  final Color danger;

  static const light = BookPalette(
    ink: Color(0xFF1E2430),
    inkSoft: Color(0xFF6B7280),
    paper: Color(0xFFF6F7F9),
    card: Color(0xFFFFFFFF),
    line: Color(0xFFE5E8EE),
    accent: Color(0xFF2F7CF6),
    accentDeep: Color(0xFF1F66D6),
    accentWash: Color(0xFFE8F1FF),
    danger: Color(0xFFB3261E),
  );

  static const dark = BookPalette(
    ink: Color(0xFFE6EAF0),
    inkSoft: Color(0xFF9AA3B0),
    paper: Color(0xFF14181F),
    card: Color(0xFF1E242D),
    line: Color(0xFF2C333D),
    accent: Color(0xFF6FA8FF),
    accentDeep: Color(0xFF8CBDFF),
    accentWash: Color(0xFF1E2E45),
    danger: Color(0xFFF2B8B5),
  );

  static BookPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

ThemeData buildBookTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final p = dark ? BookPalette.dark : BookPalette.light;
  final base = ThemeData(useMaterial3: true, brightness: brightness);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
        surface: p.paper,
      ).copyWith(
        primary: p.accent,
        onPrimary: dark ? const Color(0xFF14181F) : Colors.white,
        error: p.danger,
        outline: p.line,
      );

  final textTheme = base.textTheme
      .apply(bodyColor: p.ink, displayColor: p.ink)
      .copyWith(
        displaySmall: BookText.display.copyWith(color: p.ink),
        titleLarge: BookText.title.copyWith(color: p.ink),
        titleMedium: BookText.headline.copyWith(color: p.ink),
        bodyLarge: BookText.body.copyWith(color: p.ink),
        bodyMedium: BookText.callout.copyWith(color: p.ink),
        bodySmall: BookText.caption.copyWith(color: p.inkSoft),
      );

  const r12 = BorderRadius.all(Radius.circular(12));
  const r20 = BorderRadius.all(Radius.circular(20));

  return base.copyWith(
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: p.paper,
    appBarTheme: AppBarTheme(
      backgroundColor: p.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 20,
      foregroundColor: p.ink,
      systemOverlayStyle: dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.paper,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accentWash,
      height: 64,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, color: p.inkSoft),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            backgroundColor: p.accent,
            foregroundColor: scheme.onPrimary,
            minimumSize: const Size.fromHeight(52),
            shape: const RoundedRectangleBorder(borderRadius: r20),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ).copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.pressed)
                  ? p.accentDeep
                  : p.accent,
            ),
          ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.line),
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(borderRadius: r20),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: r12,
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: r12,
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: r12,
        borderSide: BorderSide(color: p.accent, width: 1.6),
      ),
    ),
    dividerTheme: DividerThemeData(color: p.line, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFFE6EAF0) : p.ink,
      contentTextStyle: TextStyle(color: dark ? p.paper : Colors.white),
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: p.accent,
      scaffoldBackgroundColor: p.paper,
      textTheme: CupertinoTextThemeData(
        primaryColor: p.ink,
        textStyle: BookText.body.copyWith(color: p.ink),
      ),
    ),
  );
}
