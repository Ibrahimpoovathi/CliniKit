import 'package:flutter/material.dart';
import '../../core/logic/dose_engine.dart';

class ResusTape extends StatelessWidget {
  final double weightKg;
  final Function(double) onSelectWeight;
  const ResusTape({super.key, required this.weightKg, required this.onSelectWeight});

  // Cuffed tube size is the tape's own printed value per colour, not an age formula.
  static const bands = [
    {'label': "Grey", 'lo': 3.0, 'ett': "3.0 mm", 'range': "3–5 kg", 'mid': 4.0, 'color': 0xFF9CA3AF},
    {'label': "Pink", 'lo': 6.0, 'ett': "3.0 mm", 'range': "6–7 kg", 'mid': 6.5, 'color': 0xFFF472B6},
    {'label': "Red", 'lo': 8.0, 'ett': "3.0 mm", 'range': "8–9 kg", 'mid': 8.5, 'color': 0xFFEF4444},
    {'label': "Purple", 'lo': 10.0, 'ett': "3.5 mm", 'range': "10–11 kg", 'mid': 10.5, 'color': 0xFF8B5CF6},
    {'label': "Yellow", 'lo': 12.0, 'ett': "4.0 mm", 'range': "12–14 kg", 'mid': 13.0, 'color': 0xFFEAB308},
    {'label': "White", 'lo': 15.0, 'ett': "4.5 mm", 'range': "15–18 kg", 'mid': 16.5, 'color': 0xFFFAFAF9},
    {'label': "Blue", 'lo': 19.0, 'ett': "5.0 mm", 'range': "19–23 kg", 'mid': 21.0, 'color': 0xFF3B82F6},
    {'label': "Orange", 'lo': 24.0, 'ett': "5.5 mm", 'range': "24–29 kg", 'mid': 26.5, 'color': 0xFFF97316},
    {'label': "Green", 'lo': 30.0, 'ett': "6.0 mm", 'range': "30–36 kg", 'mid': 33.0, 'color': 0xFF22C55E},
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
        const SizedBox(width:8),
        Expanded(child: Text("Tap a band to set weight", textAlign: TextAlign.right, style: Theme.of(context).textTheme.labelSmall)),
      ]),
      const SizedBox(height:8),
      SizedBox(height: 205 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0) + 15, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: bands.length,
        separatorBuilder: (_,__)=> const SizedBox(width:8),
        itemBuilder: (ctx, idx){
          final b = bands[idx];
          final mid = b['mid'] as double;
          final next = idx+1<bands.length ? bands[idx+1]['lo'] as double : 37.0;
          final isActive = weightKg >= (b['lo'] as double) && weightKg < next;
          final res = computeResus(weightKg: mid);
          final color = Color(b['color'] as int);
          return GestureDetector(
            onTap: ()=> onSelectWeight(mid),
            child: Container(
              width: 176,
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
                  if(isActive) Container(padding: const EdgeInsets.symmetric(horizontal:6,vertical:2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)), child: Text("▸ patient", style: TextStyle(color: Colors.white, fontSize:12, fontWeight: FontWeight.w700))),
                ]),
                Text(b['range'] as String, style: TextStyle(fontSize:12, color: cs.onSurfaceVariant)),
                const Divider(height:10),
                Text("ETT cuffed: ${b['ett']}", style: TextStyle(fontSize:12, fontWeight: FontWeight.w600, color: cs.onSurface)),
                Text("Adren IV: ${res.items.isNotEmpty ? res.items[0].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
                Text("Adren IM: ${res.items.length>1 ? res.items[1].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
                Text("Defib: ${res.items.length>2 ? res.items[2].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
                Text("Fluid: ${res.items.length>3 ? res.items[3].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
                Text("Amio: ${res.items.length>4 ? res.items[4].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
                Text("Atropine: ${res.items.length>6 ? res.items[6].value : '-'}", style: TextStyle(fontSize:12, color: cs.onSurface)),
              ]),
            ),
          );
        },
      )),
      if(weightKg>0 && weightKg<3) Padding(padding: const EdgeInsets.only(top:6), child: Text("Weight <3 kg: neonatal — use neonatal formulary", style: TextStyle(fontSize:12, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700))),
      if(weightKg>36) Padding(padding: const EdgeInsets.only(top:6), child: Text("Weight >36 kg: adult — use adult protocol", style: TextStyle(fontSize:12, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700))),
    ]);
  }
}
