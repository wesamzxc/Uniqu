import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const sageRadius = BorderRadius.all(Radius.circular(9));
const brandSage = Color(0xFF95B88B);
const actionSage = Color(0xFF799E70);
const onBrandSage = Color(0xFF141414);

class Appearance extends InheritedWidget {
  const Appearance({
    super.key,
    required this.dark,
    required this.change,
    required super.child,
  });

  final bool dark;
  final ValueChanged<bool> change;

  static Appearance? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Appearance>();

  @override
  bool updateShouldNotify(Appearance oldWidget) => dark != oldWidget.dark;
}

ThemeData appTheme(bool dark) {
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF244834),
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        surface: dark ? const Color(0xFF1A231E) : const Color(0xFFFFFFFF),
        onSurface: dark ? const Color(0xFFF1F5F2) : const Color(0xFF14241D),
        onSurfaceVariant: dark
            ? const Color(0xFF94A698)
            : const Color(0xFF55675E),
        outline: dark ? const Color(0xFF2B3830) : const Color(0xFFDFE6DE),
        primary: dark ? brandSage : const Color(0xFF244834),
        primaryContainer: dark
            ? const Color(0xFF4E8D68)
            : const Color(0xFF384638),
        surfaceContainerHighest: dark
            ? const Color(0xFF26362C)
            : const Color(0xFFE8EDDF),
        error: dark ? const Color(0xFFFFABA0) : const Color(0xFFA33930),
        errorContainer: dark
            ? const Color(0xFF422520)
            : const Color(0xFFFAEAE7),
      );
  // In our RTL screens the trailing edge is the left of the label.
  const actionStyle = ButtonStyle(iconAlignment: IconAlignment.end);
  return ThemeData(
    elevatedButtonTheme: const ElevatedButtonThemeData(style: actionStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: actionStyle),
    filledButtonTheme: const FilledButtonThemeData(style: actionStyle),
    textButtonTheme: const TextButtonThemeData(style: actionStyle),
    colorScheme: colors,
    fontFamily: 'UniquTajawal',
    scaffoldBackgroundColor: dark
        ? const Color(0xFF111713)
        : const Color(0xFFF7F8F4),
    dividerColor: colors.outline,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      hintStyle: TextStyle(color: colors.onSurfaceVariant),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.outline),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: colors.primary),
  );
}

extension AppColors on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get dark => colors.brightness == Brightness.dark;
  Color get canvasColor => Theme.of(this).scaffoldBackgroundColor;
  Color get heading => dark ? colors.onSurface : colors.primary;
  SystemUiOverlayStyle get systemBars =>
      dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
}
