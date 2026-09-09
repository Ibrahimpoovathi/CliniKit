import 'package:flutter/material.dart';
import '../../core/logic/dose_engine.dart';

class ResusTape extends StatelessWidget {
  final double weightKg;
  final Function(double) onSelectWeight;
  const ResusTape({super.key, required this.weightKg, required this.onSelectWeight});

  static const bands = [
    {'label': "Grey", 'range': "3–5 kg", 'mid': 4.0, 'color': 0xFF9CA3AF},
    {'label': "Pink", 'range': "6–7 kg", 'mid': 6.5, 'color': 0xFFF472B6},
    {'label': "Red", 'range': "8–9 kg", 'mid': 8.5, 'color': 0xFFEF4444},
    {'label': "Purple", 'range': "10–11 kg", 'mid': 10.5, 'color': 0xFF8B5CF6},
    {'label': "Yellow", 'range': "12–14 kg", 'mid': 13.0, 'color': 0xFFEAB308},
    {'label': "White", 'range': "15–18 kg", 'mid': 16.5, 'color': 0xFFFAFAF9},
    {'label': "Blue", 'range': "19–23 kg", 'mid': 21.0, 'color': 0xFF3B82F6},
    {'label': "Orange", 'range': "24–29 kg", 'mid': 26.5, 'color': 0xFFF97316},
    {'label': "Green", 'range': "30–36 kg", 'mid': 33.0, 'color': 0xFF22C55E},
  ];

  @override
  Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Icon(Icons.straighten_rounded, size:16, color: cs.primary),
        const SizedBox(width:6),
        Text("Broselow Tape 3–36 kg", style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        const Spacer(),
        Text("Tap a band to set weight", style: Theme.of(context).textTheme.labelSmall),
      ]),
      const SizedBox(height:8),
      SizedBox(height: 220, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: bands.length,
        separatorBuilder: (_,__)=> const SizedBox(width:8),
        itemBuilder: (ctx, idx){
          final b = bands[idx];
          final mid = b['mid'] as double;
          final isActive = (weightKg >= (mid-2) && weightKg <= (mid+2)) || (idx==0 && weightKg<5) || (idx==bands.length-1 && weightKg>30);
          final res = computeResus(weightKg: mid, ageYears: mid/2);
          final color = Color(b['color'] as int);
          return GestureDetector(
            onTap: ()=> onSelectWeight(mid),
            child: Container(
              width: 160,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isActive ? color.withOpacity(isDark?0.2:0.15) : cs.surface,
                border: Border.all(color: isActive ? color : Theme.of(context).dividerColor, width: isActive?2:1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: isActive? [BoxShadow(color: color.withOpacity(0.15), blurRadius:8, offset: const Offset(0,2))] : [],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
                Row(children:[
                  Container(width:12,height:12,decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width:6),
                  Text(b['label'] as String, style: TextStyle(fontWeight: FontWeight.w800, fontSize:12, color: cs.onSurface)),
                  const Spacer(),
                  if(isActive) Container(padding: const EdgeInsets.symmetric(horizontal:6,vertical:2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)), child: Text("▸ patient", style: TextStyle(color: Colors.white, fontSize:9, fontWeight: FontWeight.w700))),
                ]),
                Text(b['range'] as String, style: TextStyle(fontSize:10, color: cs.onSurfaceVariant)),
                const Divider(height:10),
                Text("ETT cuffed: ${res.ett?['cuffed'] ?? '-'}", style: TextStyle(fontSize:10, fontWeight: FontWeight.w600, color: cs.onSurface)),
                Text("Adren IV: ${res.items.isNotEmpty ? res.items[0].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
                Text("Adren IM: ${res.items.length>1 ? res.items[1].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
                Text("Defib: ${res.items.length>2 ? res.items[2].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
                Text("Fluid: ${res.items.length>3 ? res.items[3].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
                Text("Amio: ${res.items.length>4 ? res.items[4].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
                Text("Atropine: ${res.items.length>6 ? res.items[6].value : '-'}", style: TextStyle(fontSize:10, color: cs.onSurface)),
              ]),
            ),
          );
        },
      )),
      if(weightKg<3) Padding(padding: const EdgeInsets.only(top:6), child: Text("Weight <3 kg: neonatal — use neonatal formulary", style: TextStyle(fontSize:10, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700))),
      if(weightKg>36) Padding(padding: const EdgeInsets.only(top:6), child: Text("Weight >36 kg: adult — use adult protocol", style: TextStyle(fontSize:10, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700))),
    ]);
  }
}
