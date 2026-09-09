import 'package:flutter/material.dart';

enum ChipVariant { dateRange, severity, category, selectable, quickAction }

class ChipGroup extends StatelessWidget {
  final ChipVariant variant;
  final List<String> options;
  final String? value;
  final Set<String>? values;
  final Function(String) onChanged;
  final Function(String)? onRemove;
  const ChipGroup({super.key, required this.variant, required this.options, this.value, this.values, required this.onChanged, this.onRemove});

  @override Widget build(BuildContext context){
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Wrap(spacing: 6, runSpacing: 6, children: options.map((o){
      final isActive = variant==ChipVariant.selectable ? (values?.contains(o) ?? false) : value==o;
      Color bg, fg, border;
      double h; BorderRadius radius; TextStyle ts;
      switch(variant){
        case ChipVariant.dateRange:
          h = 24; radius = BorderRadius.circular(6);
          if(isActive){ bg = Theme.of(context).colorScheme.primary.withOpacity(0.1); fg = Theme.of(context).colorScheme.primary; border = Theme.of(context).colorScheme.primary.withOpacity(0.6); }
          else { bg = Colors.transparent; fg = Theme.of(context).colorScheme.onSurfaceVariant; border = Theme.of(context).dividerColor.withOpacity(0.7); }
          ts = TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg, fontFeatures: const [FontFeature.tabularFigures()]);
          break;
        case ChipVariant.severity:
          h = 24; radius = BorderRadius.circular(999);
          if(o.toLowerCase().contains('severe') || o.toLowerCase().contains('danger')){
            bg = isActive ? const Color(0xFFFFE4E6) : Colors.transparent;
            fg = const Color(0xFF881337); border = const Color(0xFFFDA4AF);
            if(isDark){ bg = const Color(0xFF4C0519); fg = const Color(0xFFFECDD3); border = const Color(0xFF9F1239); }
          } else if(o.toLowerCase().contains('moderate')){
            bg = isActive ? const Color(0xFFFFEDD5) : Colors.transparent;
            fg = const Color(0xFF9A3412); border = const Color(0xFFFDBA74);
            if(isDark){ bg = const Color(0xFF431407); fg = const Color(0xFFFFEDD5); border = const Color(0xFF9A3412); }
          } else if(o.toLowerCase().contains('mild') || o.toLowerCase().contains('caution')){
            bg = isActive ? const Color(0xFFFEF3C7) : Colors.transparent;
            fg = const Color(0xFF92400E); border = const Color(0xFFFCD34D);
            if(isDark){ bg = const Color(0xFF451A03); fg = const Color(0xFFFEF3C7); border = const Color(0xFF92400E); }
          } else if(o.toLowerCase().contains('normal')){
            bg = isActive ? const Color(0xFFDCFCE7) : Colors.transparent;
            fg = const Color(0xFF166534); border = const Color(0xFF86EFAC);
            if(isDark){ bg = const Color(0xFF052E16); fg = const Color(0xFFBBF7D0); border = const Color(0xFF166534); }
          } else {
            bg = isActive ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.transparent;
            fg = Theme.of(context).colorScheme.primary; border = Theme.of(context).colorScheme.primary.withOpacity(0.6);
          }
          ts = TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isActive? fg : Theme.of(context).colorScheme.onSurfaceVariant);
          break;
        case ChipVariant.category:
          h = 30; radius = BorderRadius.circular(999);
          if(isActive){ bg = Theme.of(context).colorScheme.primary; fg = Theme.of(context).colorScheme.onPrimary; border = Theme.of(context).colorScheme.primary; }
          else { bg = Theme.of(context).colorScheme.surface; fg = Theme.of(context).colorScheme.onSurface.withOpacity(0.8); border = Theme.of(context).dividerColor; }
          ts = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg);
          break;
        case ChipVariant.selectable:
          h = 28; radius = BorderRadius.circular(999);
          if(isActive){ bg = Theme.of(context).colorScheme.primary; fg = Theme.of(context).colorScheme.onPrimary; border = Theme.of(context).colorScheme.primary; }
          else { bg = Theme.of(context).colorScheme.surface; fg = Theme.of(context).colorScheme.onSurface.withOpacity(0.8); border = Theme.of(context).dividerColor.withOpacity(0.7); }
          ts = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg);
          break;
        case ChipVariant.quickAction:
          h = 28; radius = BorderRadius.circular(999);
          bg = Theme.of(context).colorScheme.primary.withOpacity(0.05); fg = Theme.of(context).colorScheme.primary; border = Theme.of(context).colorScheme.primary.withOpacity(0.25);
          ts = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg);
          break;
      }
      return GestureDetector(
        onTap: ()=> onChanged(o),
        child: Container(
          height: h,
          padding: variant==ChipVariant.dateRange ? const EdgeInsets.symmetric(horizontal:8) : const EdgeInsets.symmetric(horizontal:12, vertical:6),
          decoration: BoxDecoration(color: bg, borderRadius: radius, border: Border.all(color: border)),
          child: Row(mainAxisSize: MainAxisSize.min, children:[
            if(variant==ChipVariant.selectable) Container(width:6,height:6, decoration: BoxDecoration(color: isActive? Colors.white.withOpacity(0.8) : Theme.of(context).colorScheme.primary, shape: BoxShape.circle)),
            if(variant==ChipVariant.selectable) const SizedBox(width:6),
            Text(o, style: ts),
            if(variant==ChipVariant.selectable && isActive && onRemove!=null) ...[
              const SizedBox(width:6),
              GestureDetector(onTap: ()=> onRemove!(o), child: Icon(Icons.close_rounded, size:12, color: fg.withOpacity(0.7))),
            ],
          ]),
        ),
      );
    }).toList());
  }
}
