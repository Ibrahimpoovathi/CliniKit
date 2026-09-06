import 'package:flutter/material.dart';

const _seed = Color(0xFF059669);
const _seedDark = Color(0xFF10B981);
const _scaffoldLight = Color(0xFFFAFAF9);
const _scaffoldDark = Color(0xFF0F172A);

ThemeData get lightTheme {
  final cs = ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light);
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: _scaffoldLight,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white.withOpacity( 0.85),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), letterSpacing: -0.4),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.black.withOpacity( 0.06))),
      margin: EdgeInsets.zero,
      color: Colors.white,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: Colors.black.withOpacity( 0.07)),
      backgroundColor: Colors.white,
      selectedColor: cs.primaryContainer,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.black.withOpacity( 0.08))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.black.withOpacity( 0.08))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.primary, width: 1.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: cs.primaryContainer,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((s)=> TextStyle(fontSize: 11, fontWeight: s.contains(WidgetState.selected)? FontWeight.w700: FontWeight.w500, color: s.contains(WidgetState.selected)? cs.primary: Colors.grey.shade600)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14), textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), side: BorderSide(color: Colors.black.withOpacity( 0.1)), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14), textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
    textTheme: _textTheme(Brightness.light),
    dividerTheme: DividerThemeData(color: Colors.black.withOpacity( 0.06), thickness: 1, space: 1),
  );
}

ThemeData get darkTheme {
  final cs = ColorScheme.fromSeed(seedColor: _seedDark, brightness: Brightness.dark);
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: _scaffoldDark,
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1E293B).withOpacity( 0.9),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.4),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.white.withOpacity( 0.08))),
      margin: EdgeInsets.zero,
      color: const Color(0xFF1E293B),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: Colors.white.withOpacity( 0.1)),
      backgroundColor: const Color(0xFF1E293B),
      selectedColor: cs.primaryContainer,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity( 0.1))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity( 0.08))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.primary, width: 1.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70),
      hintStyle: const TextStyle(fontSize: 13, color: Colors.white38),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1E293B),
      indicatorColor: cs.primaryContainer.withOpacity( 0.4),
      elevation: 0,
      height: 72,
    ),
    textTheme: _textTheme(Brightness.dark),
  );
}

TextTheme _textTheme(Brightness b){
  final base = b==Brightness.dark? Colors.white: const Color(0xFF0F172A);
  final muted = b==Brightness.dark? Colors.white70: const Color(0xFF64748B);
  return TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: base),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: base),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: base),
    titleSmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.2, color: base),
    bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: base, height: 1.45),
    bodyMedium: TextStyle(fontSize: 13, color: muted, height: 1.5),
    labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: muted),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted),
  );
}

extension ThemeX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
}

class SeverityChip extends StatelessWidget {
  final String label; final Color bg; final Color fg; final IconData icon;
  const SeverityChip({super.key, required this.label, required this.bg, required this.fg, required this.icon});
  @override Widget build(BuildContext context)=> Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(icon, size:12, color: fg), const SizedBox(width:4), Text(label, style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: fg))]),
  );
}
