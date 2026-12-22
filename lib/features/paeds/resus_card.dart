import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/logic/dose_engine.dart';

class ResusCard extends StatelessWidget {
  final double weightKg; final double? ageYears;
  const ResusCard({super.key, required this.weightKg, this.ageYears});
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    if(weightKg<=0) return Card(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)), child: Row(children:[Icon(Icons.sos_rounded, color: cs.onSurfaceVariant), const SizedBox(width:10), Expanded(child: Text('Enter weight to see resuscitation doses — prepares arrest, anaphylaxis & airway.', style: TextStyle(color: cs.onSurfaceVariant, fontSize:12)))])));
    final r=computeResus(weightKg: weightKg, ageYears: ageYears);
    if(!r.ok) return Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(r.error??'', style: TextStyle(color: cs.error))));
    return Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: isDark? [const Color(0xFF7F1D1D), const Color(0xFF991B1B)]: [const Color(0xFFFEF2F2), const Color(0xFFFEE2E2)]), border: Border.all(color: isDark? Colors.red.shade800: Colors.red.shade200), boxShadow:[BoxShadow(color: Colors.red.withOpacity(0.08), blurRadius: 16, offset: const Offset(0,6))]), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.red.shade600, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.sos_rounded, color: Colors.white, size:16)),
        const SizedBox(width:10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text('Resuscitation — ${weightKg.toStringAsFixed(weightKg%1==0?0:1)} kg', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: isDark? Colors.white: Colors.red.shade800, fontWeight: FontWeight.w800, fontSize:14)),
          Text('Doses capped at adult maxima • Verify before administration', style: TextStyle(fontSize:10, color: isDark? Colors.white70: Colors.red.shade700, fontWeight: FontWeight.w600)),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: isDark? Colors.white.withOpacity(0.15): Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isDark? Colors.white24: Colors.red.shade200)), child: Row(children:[Icon(Icons.print_rounded, size:12, color: isDark? Colors.white: Colors.red.shade700), const SizedBox(width:4), Text('CODE CARD', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.6, color: isDark? Colors.white: Colors.red.shade700))])),
      ]),
      if(r.weightWarnings.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Wrap(spacing:6, children: r.weightWarnings.map((w)=> Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : Colors.amber.shade100, borderRadius: BorderRadius.circular(20)), child: Text(w, style: TextStyle(fontSize:10, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFFBBF24) : Colors.amber.shade800)))).toList())),
      const SizedBox(height:14),
      ...r.items.map((it)=> Container(margin: const EdgeInsets.only(bottom:8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark? Colors.white.withOpacity(0.06): Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark? Colors.white12: Colors.red.shade100)), child: Row(crossAxisAlignment: CrossAxisAlignment.center, children:[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[
            Flexible(child: Text(it.label, style: TextStyle(fontWeight: FontWeight.w800, fontSize:11.5, color: isDark? Colors.white: Colors.grey.shade900))),
            if(it.capped==true) Container(margin: const EdgeInsets.only(left:6), padding: const EdgeInsets.symmetric(horizontal:6, vertical:2), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : Colors.amber.shade100, borderRadius: BorderRadius.circular(20)), child: Text('MAX', style: TextStyle(fontSize:8, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFBBF24) : Colors.amber.shade800))),
          ]),
          Text(it.detail, style: TextStyle(fontSize:10.5, color: isDark? Colors.white70: Colors.grey.shade600)),
        ])),
        const SizedBox(width:12),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children:[
          Text(it.value, style: TextStyle(fontWeight: FontWeight.w800, fontSize:12.5, color: isDark? Colors.white: Colors.red.shade800)),
          Text(it.unit, style: TextStyle(fontSize:10.5, color: isDark? Colors.white70: Colors.grey.shade600, fontWeight: FontWeight.w600)),
        ]),
      ]))),
      if(r.ett!=null) ...[
        Container(margin: const EdgeInsets.only(top:4), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark? const Color(0xFF1F2937): const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark? Colors.white12: Colors.blue.shade100)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.air_rounded, size:14, color: isDark? Colors.white70: Colors.blue.shade700), const SizedBox(width:6), Text('Airway — ETT', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, letterSpacing:0.5, color: isDark? Colors.white: Colors.blue.shade800))]),
          const SizedBox(height:8),
          Row(children:[
            _EttChip(label:'Cuffed', value: r.ett!['cuffed']!, isDark:isDark),
            const SizedBox(width:6),
            _EttChip(label:'Uncuffed', value: r.ett!['uncuffed']!, isDark:isDark),
            const SizedBox(width:6),
            _EttChip(label:'Depth', value: r.ett!['oralDepthCm']!, isDark:isDark),
          ]),
          if(r.ett!['suctionFr']!=null) Padding(padding: const EdgeInsets.only(top:6), child: Text('Suction: ${r.ett!['suctionFr']}', style: TextStyle(fontSize:10, color: isDark? Colors.white70: Colors.blue.shade700, fontWeight: FontWeight.w600))),
        ])),
      ],
      if(r.ett==null) Text('Enter age to see the tube size.', style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: isDark? Colors.white: Colors.red.shade800)),
      const SizedBox(height:12),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(backgroundColor: isDark? Colors.white.withOpacity(0.1): Colors.white, foregroundColor: isDark? Colors.white : Colors.red.shade700, side: BorderSide(color: isDark? Colors.white24 : Colors.red.shade200)),
        onPressed:() async {
          final text = [
            'CliniKit resuscitation card — ${weightKg.toStringAsFixed(1)} kg',
            ...r.weightWarnings,
            for(final it in r.items) '${it.label}: ${it.value} ${it.unit} [${it.detail}]',
            if(r.ett!=null) 'ETT: cuffed ${r.ett!['cuffed']}, uncuffed ${r.ett!['uncuffed']}, oral depth ${r.ett!['oralDepthCm']}, suction ${r.ett!['suctionFr']}',
            'Requires independent double-check. Follow PALS/APLS guidelines.',
          ].join('\n');
          await Clipboard.setData(ClipboardData(text: text));
          if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Resus card for ${weightKg.toStringAsFixed(1)} kg copied — paste it into a message or document.'), behavior: SnackBarBehavior.floating));
        }, icon: const Icon(Icons.copy_rounded, size:16), label: const Text('Copy card'))),
      const SizedBox(height:4),
      Text('All resuscitation doses require independent double-check. Follow PALS/APLS guidelines.', style: TextStyle(fontSize:10, color: isDark? Colors.white60: Colors.red.shade700.withOpacity(0.8), fontStyle: FontStyle.italic)),
    ])));
  }
}

class _EttChip extends StatelessWidget {
  final String label, value; final bool isDark;
  const _EttChip({required this.label, required this.value, required this.isDark});
  @override Widget build(BuildContext context)=> Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:7), decoration: BoxDecoration(color: isDark? Colors.white.withOpacity(0.08): Colors.white, borderRadius: BorderRadius.circular(10)), child: Column(children:[Text(label, style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.5, color: isDark? Colors.white70: Colors.blue.shade700)), const SizedBox(height:2), Text(value, style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: isDark? Colors.white: Colors.blue.shade900), textAlign: TextAlign.center)])));
}
