import 'package:flutter/material.dart';
import 'dart:ui' show FontFeature;

const _seed = Color(0xFF007A54);
const _seedDark = Color(0xFF00BC7C);
const _scaffoldLight = Color(0xFFFAFCFA);
const _scaffoldDark = Color(0xFF070F0C);
const _cardLight = Color(0xFFFFFFFF);
const _cardDark = Color(0xFF101B16);
const _borderLight = Color(0xFFDDE4DE);
const _ringLight = Color(0xFF2EAA79);
const _ringDark = Color(0xFF009965);

ThemeData get lightTheme {
  final cs = ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light).copyWith(
    surface: _cardLight,
    primary: _seed,
    secondary: const Color(0xFFE9F3EC),
    onSecondary: const Color(0xFF1B3527),
    surfaceContainerHighest: const Color(0xFFEEF3EF),
    onSurfaceVariant: const Color(0xFF576B60),
    error: const Color(0xFFE7000B),
    outline: _borderLight,
    outlineVariant: _borderLight,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: _scaffoldLight,
    textSelectionTheme: const TextSelectionThemeData(selectionColor: Color(0x4700BC7C), cursorColor: _seed, selectionHandleColor: _seed),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(const Color(0x9900BC7C)),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(999),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white.withOpacity(0.85),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0C191D), letterSpacing: -0.4, fontFeatures: [FontFeature.tabularFigures()]),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.black.withOpacity(0.06))),
      margin: EdgeInsets.zero,
      color: _cardLight,
      shadowColor: Colors.black.withOpacity(0.06),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: Colors.black.withOpacity(0.07)),
      backgroundColor: Colors.white,
      selectedColor: cs.primaryContainer,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF576B60), fontFeatures: [FontFeature.tabularFigures()]),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: _seed, textColor: Colors.white, smallSize: 16, largeSize: 16),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.black.withOpacity(0.08))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.black.withOpacity(0.08))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _ringLight, width: 1.6)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE7000B), width: 1)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE7000B), width: 1.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade500),
      helperStyle: const TextStyle(fontSize: 12, color: Color(0xFF576B60)),
      errorStyle: const TextStyle(fontSize: 12, color: Color(0xFFE7000B), fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: cs.primaryContainer,
      elevation: 0,
      height: 44,
      labelTextStyle: WidgetStateProperty.resolveWith((s)=> TextStyle(fontSize: 11, fontWeight: s.contains(WidgetState.selected)? FontWeight.w700: FontWeight.w500, color: s.contains(WidgetState.selected)? cs.primary: Colors.grey.shade600, fontFeatures: const [FontFeature.tabularFigures()])),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]), backgroundColor: _seed, foregroundColor: Colors.white, elevation: 1)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), side: BorderSide(color: Colors.black.withOpacity(0.1)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
    dividerTheme: DividerThemeData(color: Colors.black.withOpacity(0.06), thickness: 1, space: 1),
    textTheme: _textTheme(Brightness.light),
    splashFactory: InkRipple.splashFactory,
  );
}

ThemeData get darkTheme {
  final cs = ColorScheme.fromSeed(seedColor: _seedDark, brightness: Brightness.dark).copyWith(
    surface: _cardDark,
    primary: _seedDark,
    secondary: const Color(0xFF1E2A23),
    onSecondary: const Color(0xFFF9FAF9),
    surfaceContainerHighest: const Color(0xFF1E2A23),
    onSurfaceVariant: const Color(0xFF9BA99F),
    error: const Color(0xFFFF6467),
    outline: Colors.white.withOpacity(0.12),
    outlineVariant: Colors.white.withOpacity(0.16),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: _scaffoldDark,
    textSelectionTheme: TextSelectionThemeData(selectionColor: const Color(0x80009965), cursorColor: _seedDark, selectionHandleColor: _seedDark),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(const Color(0x99007754)),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(999),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF101B16).withOpacity(0.9),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.4, fontFeatures: [FontFeature.tabularFigures()]),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.white.withOpacity(0.12))),
      margin: EdgeInsets.zero,
      color: _cardDark,
      shadowColor: Colors.black.withOpacity(0.3),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: Colors.white.withOpacity(0.1)),
      backgroundColor: const Color(0xFF101B16),
      selectedColor: cs.primaryContainer,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()]),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: _seedDark, textColor: Color(0xFF05100B), smallSize: 16, largeSize: 16),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF101B16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withOpacity(0.16))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withOpacity(0.12))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _ringDark, width: 1.6)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFFF6467), width: 1)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFFF6467), width: 1.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white70),
      hintStyle: const TextStyle(fontSize: 12, color: Colors.white38),
      helperStyle: const TextStyle(fontSize: 12, color: Color(0xFF9BA99F)),
      errorStyle: const TextStyle(fontSize: 12, color: Color(0xFFFF6467), fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF101B16),
      indicatorColor: cs.primaryContainer.withOpacity(0.4),
      elevation: 0,
      height: 44,
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), backgroundColor: _seedDark, foregroundColor: const Color(0xFF05100B))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), side: BorderSide(color: Colors.white.withOpacity(0.12)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
    dividerTheme: DividerThemeData(color: Colors.white.withOpacity(0.12), thickness: 1, space: 1),
    textTheme: _textTheme(Brightness.dark),
  );
}

TextTheme _textTheme(Brightness b){
  final base = b==Brightness.dark? Colors.white: const Color(0xFF0C191D);
  final muted = b==Brightness.dark? const Color(0xFF9BA99F): const Color(0xFF576B60);
  return TextTheme(
    headlineLarge: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8, fontFeatures: [FontFeature.tabularFigures()]),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.8, color: base, fontFeatures: const [FontFeature.tabularFigures()]),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: base, fontFeatures: const [FontFeature.tabularFigures()]),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: base, fontFeatures: const [FontFeature.tabularFigures()]),
    titleSmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: base, fontFeatures: const [FontFeature.tabularFigures()]),
    bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: base, height: 1.45, fontFeatures: const [FontFeature.tabularFigures()]),
    bodyMedium: TextStyle(fontSize: 13, color: muted, height: 1.5),
    bodySmall: TextStyle(fontSize: 12, color: muted, height: 1.5),
    labelLarge: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: muted, fontFeatures: const [FontFeature.tabularFigures()]),
    labelMedium: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: muted),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: muted, fontFeatures: const [FontFeature.tabularFigures()]),
    displayLarge: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -1.2, fontFeatures: [FontFeature.tabularFigures()]),
  ).apply(bodyColor: base, displayColor: base);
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
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: fg.withOpacity(0.2))),
    child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(icon, size:12, color: fg), const SizedBox(width:4), Text(label, style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: fg))]),
  );
}

// ── Semantic color systems §3 ──

class SeverityStyle {
  final Color chipBg, chipText, chipBorder, text, dot, border;
  final String label;
  const SeverityStyle({required this.chipBg, required this.chipText, required this.chipBorder, required this.text, required this.dot, required this.border, required this.label});
}

const severityStyles = {
  'normal': SeverityStyle(chipBg: Color(0xFFDCFCE7), chipText: Color(0xFF166534), chipBorder: Color(0xFF86EFAC), text: Color(0xFF15803D), dot: Color(0xFF22C55E), border: Color(0xFF4ADE80), label: 'Normal'),
  'borderline': SeverityStyle(chipBg: Color(0xFFF0F9E8), chipText: Color(0xFF3F6212), chipBorder: Color(0xFFBEF264), text: Color(0xFF65A30D), dot: Color(0xFF84CC16), border: Color(0xFFA3E635), label: 'Borderline'),
  'mild': SeverityStyle(chipBg: Color(0xFFFEF3C7), chipText: Color(0xFF92400E), chipBorder: Color(0xFFFCD34D), text: Color(0xFFD97706), dot: Color(0xFFF59E0B), border: Color(0xFFFBBF24), label: 'Mild'),
  'moderate': SeverityStyle(chipBg: Color(0xFFFFEDD5), chipText: Color(0xFF9A3412), chipBorder: Color(0xFFFDBA74), text: Color(0xFFEA580C), dot: Color(0xFFF97316), border: Color(0xFFFB923C), label: 'Moderate'),
  'severe': SeverityStyle(chipBg: Color(0xFFFFE4E6), chipText: Color(0xFF881337), chipBorder: Color(0xFFFDA4AF), text: Color(0xFFE11D48), dot: Color(0xFFF43F5E), border: Color(0xFFFB7185), label: 'Severe'),
  'info': SeverityStyle(chipBg: Color(0xFFF1F5F9), chipText: Color(0xFF334155), chipBorder: Color(0xFFCBD5E1), text: Color(0xFF475569), dot: Color(0xFF94A3B8), border: Color(0xFFCBD5E1), label: 'Result'),
};

const severityStylesDark = {
  'normal': SeverityStyle(chipBg: Color(0xFF052E16), chipText: Color(0xFFBBF7D0), chipBorder: Color(0xFF166534), text: Color(0xFF4ADE80), dot: Color(0xFF22C55E), border: Color(0xFF166534), label: 'Normal'),
  'borderline': SeverityStyle(chipBg: Color(0xFF052E16), chipText: Color(0xFFBEF264), chipBorder: Color(0xFF3F6212), text: Color(0xFF84CC16), dot: Color(0xFF84CC16), border: Color(0xFF3F6212), label: 'Borderline'),
  'mild': SeverityStyle(chipBg: Color(0xFF451A03), chipText: Color(0xFFFEF3C7), chipBorder: Color(0xFF92400E), text: Color(0xFFFBBF24), dot: Color(0xFFF59E0B), border: Color(0xFF92400E), label: 'Mild'),
  'moderate': SeverityStyle(chipBg: Color(0xFF431407), chipText: Color(0xFFFFEDD5), chipBorder: Color(0xFF9A3412), text: Color(0xFFFB923C), dot: Color(0xFFF97316), border: Color(0xFF9A3412), label: 'Moderate'),
  'severe': SeverityStyle(chipBg: Color(0xFF4C0519), chipText: Color(0xFFFECDD3), chipBorder: Color(0xFF9F1239), text: Color(0xFFFB7185), dot: Color(0xFFF43F5E), border: Color(0xFF9F1239), label: 'Severe'),
  'info': SeverityStyle(chipBg: Color(0xFF1E293B), chipText: Color(0xFFCBD5E1), chipBorder: Color(0xFF334155), text: Color(0xFF94A3B8), dot: Color(0xFF94A3B8), border: Color(0xFF334155), label: 'Result'),
};

SeverityStyle severityFor(BuildContext context, String key) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final map = isDark ? severityStylesDark : severityStyles;
  return map[key] ?? (isDark ? severityStylesDark['info']! : severityStyles['info']!);
}

const categoryTints = {
  'general': {'bg': Color(0xFFDCFCE7), 'text': Color(0xFF166534)},
  'cardiology': {'bg': Color(0xFFFFE4E6), 'text': Color(0xFF881337)},
  'gastro': {'bg': Color(0xFFFFEDD5), 'text': Color(0xFF9A3412)},
  'paediatrics': {'bg': Color(0xFFF0F9E8), 'text': Color(0xFF3F6212)},
  'renal': {'bg': Color(0xFFCCFBF1), 'text': Color(0xFF0F766E)},
  'emergency': {'bg': Color(0xFFFEF2F2), 'text': Color(0xFF991B1B)},
  'respiratory': {'bg': Color(0xFFF5F3FF), 'text': Color(0xFF6D28D9)},
  'neuro': {'bg': Color(0xFFFDF4FF), 'text': Color(0xFF86198F)},
  'obg': {'bg': Color(0xFFFCE7F3), 'text': Color(0xFF9D174D)},
  'surgery': {'bg': Color(0xFFF5F5F4), 'text': Color(0xFF44403C)},
  'pulmonary': {'bg': Color(0xFFEDE9FE), 'text': Color(0xFF5B21B6)},
};

const categoryTintsDark = {
  'general': {'bg': Color(0xFF052E16), 'text': Color(0xFF86EFAC)},
  'cardiology': {'bg': Color(0xFF4C0519), 'text': Color(0xFFFECDD3)},
  'gastro': {'bg': Color(0xFF431407), 'text': Color(0xFFFFEDD5)},
  'paediatrics': {'bg': Color(0xFF052E16), 'text': Color(0xFFBBF7D0)},
  'renal': {'bg': Color(0xFF042F2E), 'text': Color(0xFF99F6E4)},
  'emergency': {'bg': Color(0xFF450A0A), 'text': Color(0xFFFECACA)},
  'respiratory': {'bg': Color(0xFF2E1065), 'text': Color(0xFFDDD6FE)},
  'neuro': {'bg': Color(0xFF701A75), 'text': Color(0xFFF5D0FE)},
  'obg': {'bg': Color(0xFF831843), 'text': Color(0xFFFBCFE8)},
  'surgery': {'bg': Color(0xFF292524), 'text': Color(0xFFD6D3D1)},
  'pulmonary': {'bg': Color(0xFF2E1065), 'text': Color(0xFFC4B5FD)},
};

Map<String, Color> categoryTintFor(BuildContext context, String key) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final map = isDark ? categoryTintsDark : categoryTints;
  return map[key] ?? (isDark ? {'bg': const Color(0xFF1E2A23), 'text': const Color(0xFF9BA99F)} : {'bg': const Color(0xFFF5F5F4), 'text': const Color(0xFF64748B)});
}

Color catTintColor(BuildContext context, String key) => categoryTintFor(context, key)['text']!;
Color catTintBg(BuildContext context, String key) => categoryTintFor(context, key)['bg']!;

// ── Drug category tints (keyed by DrugCategoryId.name) ──

const drugCategoryTints = {
  'analgesic': {'bg': Color(0xFFDCFCE7), 'text': Color(0xFF166534)},
  'antibiotic': {'bg': Color(0xFFE0F2FE), 'text': Color(0xFF0369A1)},
  'antiemetic': {'bg': Color(0xFFF5F3FF), 'text': Color(0xFF6D28D9)},
  'respiratory': {'bg': Color(0xFFCFFAFE), 'text': Color(0xFF0E7490)},
  'steroid': {'bg': Color(0xFFFFEDD5), 'text': Color(0xFF9A3412)},
  'antihistamine': {'bg': Color(0xFFFCE7F3), 'text': Color(0xFF9D174D)},
  'gi': {'bg': Color(0xFFF0F9E8), 'text': Color(0xFF3F6212)},
  'emergency': {'bg': Color(0xFFFEF2F2), 'text': Color(0xFF991B1B)},
  'cardio': {'bg': Color(0xFFFFE4E6), 'text': Color(0xFF881337)},
  'anthelmintic': {'bg': Color(0xFFFEF3C7), 'text': Color(0xFF92400E)},
  'antiviral': {'bg': Color(0xFFE0E7FF), 'text': Color(0xFF3730A3)},
  'supplement': {'bg': Color(0xFFF5F5F4), 'text': Color(0xFF44403C)},
};

const drugCategoryTintsDark = {
  'analgesic': {'bg': Color(0xFF052E16), 'text': Color(0xFF86EFAC)},
  'antibiotic': {'bg': Color(0xFF0C4A6E), 'text': Color(0xFFBAE6FD)},
  'antiemetic': {'bg': Color(0xFF2E1065), 'text': Color(0xFFDDD6FE)},
  'respiratory': {'bg': Color(0xFF083344), 'text': Color(0xFFA5F3FC)},
  'steroid': {'bg': Color(0xFF431407), 'text': Color(0xFFFFEDD5)},
  'antihistamine': {'bg': Color(0xFF831843), 'text': Color(0xFFFBCFE8)},
  'gi': {'bg': Color(0xFF1A2E05), 'text': Color(0xFFBEF264)},
  'emergency': {'bg': Color(0xFF450A0A), 'text': Color(0xFFFECACA)},
  'cardio': {'bg': Color(0xFF4C0519), 'text': Color(0xFFFECDD3)},
  'anthelmintic': {'bg': Color(0xFF451A03), 'text': Color(0xFFFDE68A)},
  'antiviral': {'bg': Color(0xFF1E1B4B), 'text': Color(0xFFC7D2FE)},
  'supplement': {'bg': Color(0xFF292524), 'text': Color(0xFFD6D3D1)},
};

Map<String, Color> drugTintFor(BuildContext context, String key) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final map = isDark ? drugCategoryTintsDark : drugCategoryTints;
  return map[key] ?? (isDark ? {'bg': const Color(0xFF1E2A23), 'text': const Color(0xFF9BA99F)} : {'bg': const Color(0xFFF5F5F4), 'text': const Color(0xFF64748B)});
}

Color drugTintColor(BuildContext context, String key) => drugTintFor(context, key)['text']!;
Color drugTintBg(BuildContext context, String key) => drugTintFor(context, key)['bg']!;

// ── Custom utilities §16 ──

class DotGrid extends StatelessWidget {
  final Widget child;
  const DotGrid({super.key, required this.child});
  @override Widget build(BuildContext context){
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: _DotGridImage(isDark: isDark),
          repeat: ImageRepeat.repeat,
        ),
      ),
      child: child,
    );
  }
}
class _DotGridImage extends ImageProvider<_DotGridImage> {
  final bool isDark;
  const _DotGridImage({required this.isDark});
  @override ImageStreamCompleter loadImage(_DotGridImage key, ImageDecoderCallback decode) => throw UnimplementedError();
  @override Future<_DotGridImage> obtainKey(ImageConfiguration config) async => this;
}

class NiceScrollWrapper extends StatelessWidget {
  final Widget child;
  const NiceScrollWrapper({super.key, required this.child});
  @override Widget build(BuildContext context){
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: true),
      child: Scrollbar(
        thumbVisibility: false,
        thickness: 6,
        radius: const Radius.circular(999),
        child: child,
      ),
    );
  }
}

// ── CountUp §9.3 ──

class CountUp extends StatefulWidget {
  final int value;
  final Duration duration;
  const CountUp({super.key, required this.value, this.duration = const Duration(milliseconds: 600)});
  @override State<CountUp> createState()=> _CountUpState();
}
class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<int> _anim;
  @override void initState(){
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    _anim = IntTween(begin: 0, end: widget.value).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    // respect reduced motion
    final mq = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if(mq) { _c.value = 1; } else { _c.forward(); }
  }
  @override void didUpdateWidget(CountUp o){
    super.didUpdateWidget(o);
    if(o.value != widget.value){
      _anim = IntTween(begin: 0, end: widget.value).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
      _c.forward(from:0);
    }
  }
  @override void dispose(){ _c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context){
    return AnimatedBuilder(animation: _anim, builder: (_,__){
      return Text(_anim.value.toString(), style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFeatures: const [FontFeature.tabularFigures()]));
    });
  }
}
