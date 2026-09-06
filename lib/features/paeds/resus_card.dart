import 'package:flutter/material.dart';
import '../../core/logic/dose_engine.dart';

class ResusCard extends StatelessWidget {
  final double weightKg; final double? ageYears;
  const ResusCard({super.key, required this.weightKg, this.ageYears});
  @override Widget build(BuildContext context){
    if(weightKg<=0) return Card(color: Colors.red.shade50, child: const Padding(padding: EdgeInsets.all(16), child: Text('Enter weight to see resuscitation doses', style: TextStyle(color: Colors.grey))));
    final r=computeResus(weightKg: weightKg, ageYears: ageYears);
    if(!r.ok) return Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(r.error??'')));
    return Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[const Icon(Icons.sos, color: Colors.red), const SizedBox(width:8), Text('Resuscitation — ${weightKg.toStringAsFixed(1)} kg', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.red.shade800, fontWeight: FontWeight.bold))]),
      const SizedBox(height:12),
      ...r.items.map((it)=> Padding(padding: const EdgeInsets.only(bottom:10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(it.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize:12)), Text(it.detail, style: const TextStyle(fontSize:11, color: Colors.grey))])),
        const SizedBox(width:12),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children:[Text(it.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize:12)), Text(it.unit, style: const TextStyle(fontSize:11, color: Colors.grey))]),
      ]))),
      if(r.ett!=null) ...[
        const Divider(),
        Text('ETT', style: Theme.of(context).textTheme.titleSmall),
        Text('Cuffed: ${r.ett!['cuffed']} • Uncuffed: ${r.ett!['uncuffed']} • Depth: ${r.ett!['oralDepthCm']}', style: const TextStyle(fontSize:11)),
      ],
      const SizedBox(height:8),
      OutlinedButton.icon(onPressed:(){}, icon: const Icon(Icons.print), label: const Text('Print card')),
    ])));
  }
}
