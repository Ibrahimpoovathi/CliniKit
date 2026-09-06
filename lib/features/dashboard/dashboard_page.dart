import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/data/registry.dart';
import '../../core/data/drugs.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';

class DashboardPage extends StatelessWidget {
  final void Function(int) onNavigate;
  const DashboardPage({super.key, required this.onNavigate});
  @override
  Widget build(BuildContext context){
    final store=context.watch<AppStore>();
    final cals=calculators;
    final favs=cals.where((c)=>store.favorites.contains(c.id)).toList();
    final historyCounts = store.historyCountByCategory();
    final sparkData = _sparkFromHistory(store.history);
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Hero header
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withOpacity(0.82), const Color(0xFF0F766E)]),
        borderRadius: BorderRadius.circular(20),
        boxShadow:[BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.28), blurRadius: 22, offset: const Offset(0,10))],
      ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:5), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.25))), child: Row(children:[Container(width:8,height:8,decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow:[BoxShadow(color: Colors.white54, blurRadius: 6)])), const SizedBox(width:6), const Text('OFFLINE • 100% LOCAL', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, letterSpacing:1, color: Colors.white))])),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(Icons.verified_rounded, size:14, color: Theme.of(context).colorScheme.primary), const SizedBox(width:4), Text('${cals.length} calculators', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary))])),
        ]),
        const SizedBox(height:14),
        Row(children:[Icon(Icons.auto_awesome_rounded, color: Colors.white.withOpacity(0.95), size:22), const SizedBox(width:8), Text('CliniKit', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontSize:26))]),
        const SizedBox(height:6),
        const Text('Fast, reliable answers at the point of care', style: TextStyle(color: Colors.white, fontSize:15, fontWeight: FontWeight.w700, height:1.3)),
        const SizedBox(height:6),
        Text('${cals.length} validated calculators across ${calculatorCategories.length} sections, plus ${drugs.length} paediatric drugs — 100% offline, no network required.', style: TextStyle(color: Colors.white.withOpacity(0.88), fontSize:12, height:1.5)),
        const SizedBox(height:16),
        Wrap(spacing:10, runSpacing:10, children:[
          FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Theme.of(context).colorScheme.primary, padding: const EdgeInsets.symmetric(horizontal:18, vertical:13)), onPressed:()=>onNavigate(1), icon: const Icon(Icons.calculate_rounded, size:18), label: const Text('Open calculators')),
          OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white, width:1.2), padding: const EdgeInsets.symmetric(horizontal:18, vertical:13)), onPressed:()=>onNavigate(2), icon: const Icon(Icons.child_care_rounded, size:18), label: const Text('Paediatric dosing')),
        ])
      ])),
      const SizedBox(height:16),
      // Stat row
      Row(children:[
        _StatCard(title:'Calculators', value:'${cals.length}', icon:Icons.calculate_rounded, gradient: [const Color(0xFF059669), const Color(0xFF0D9488)]),
        const SizedBox(width:10),
        _StatCard(title:'Drugs', value:'${drugs.length}', icon:Icons.medication_rounded, gradient: [const Color(0xFF7C3AED), const Color(0xFF4F46E5)]),
        const SizedBox(width:10),
        _StatCard(title:'History', value:'${store.history.length}', icon:Icons.history_rounded, gradient: [const Color(0xFFDB2777), const Color(0xFFEA580C)]),
      ]),
      const SizedBox(height:16),
      // Activity sparkline
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)), child: Icon(Icons.show_chart_rounded, size:16, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(width:8),
          Text('Activity', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:3), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20)), child: Text('${store.history.length+store.doseLog.length} events', style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: Colors.green.shade700))),
        ]),
        const SizedBox(height:12),
        SizedBox(height: 64, child: sparkData.isEmpty? _EmptySpark(): LineChart(
          LineChartData(
            gridData: FlGridData(show:false),
            titlesData: FlTitlesData(show:false),
            borderData: FlBorderData(show:false),
            lineBarsData:[
              LineChartBarData(spots: sparkData, isCurved:true, color: Theme.of(context).colorScheme.primary, barWidth:2.6, isStrokeCapRound:true, dotData: FlDotData(show:false), belowBarData: BarAreaData(show:true, color: Theme.of(context).colorScheme.primary.withOpacity(0.12))),
            ],
          ),
        )),
        const SizedBox(height:8),
        Wrap(spacing:6, children: historyCounts.entries.take(4).map((e)=> Chip(label: Text('${e.key.replaceAll('CalculatorCategoryId.', '')}: ${e.value}', style: const TextStyle(fontSize:10)), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest)).toList()),
        if(historyCounts.isEmpty) const Text('Run calculators to see your activity trend.', style: TextStyle(fontSize:11, color: Colors.grey)),
      ]))),
      const SizedBox(height:16),
      // Favorites
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(8)), child: Icon(Icons.star_rounded, size:16, color: Colors.amber.shade700)), const SizedBox(width:8), Text('Favorites', style: Theme.of(context).textTheme.titleSmall), const Spacer(), Text('${favs.length} pinned', style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600))]),
        const SizedBox(height:10),
        favs.isEmpty ? Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.amber.shade50.withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade100)), child: Row(children:[Icon(Icons.star_border_rounded, color: Colors.amber.shade300), const SizedBox(width:10), const Expanded(child: Text('No favorites yet — star calculators to pin them here for one-tap access.', style: TextStyle(fontSize:12, color: Colors.grey)))]))
        : Wrap(spacing:8, runSpacing:8, children: favs.map((c)=> ActionChip(
            avatar: Icon(_catIcon(c.category), size:14, color: Theme.of(context).colorScheme.primary),
            label: Text(c.abbr??c.name, style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700)),
            onPressed:()=>onNavigate(1),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.7),
            side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.15)),
          )).toList()),
      ]))),
      const SizedBox(height:16),
      // Recent calculations
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Text('Recent calculations', style: Theme.of(context).textTheme.titleSmall), const Spacer(), if(store.history.isNotEmpty) TextButton(onPressed:()=> onNavigate(3), child: const Text('View all'))]),
        const SizedBox(height:8),
        if(store.history.isEmpty) Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[Icon(Icons.history_toggle_off_rounded, color: Colors.grey.shade400), const SizedBox(width:10), const Text('No calculations yet.', style: TextStyle(color: Colors.grey, fontSize:12))])),
        if(store.history.isNotEmpty) ...store.history.take(5).map((e)=> Container(margin: const EdgeInsets.only(bottom:8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.55), borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor)), child: Row(children:[
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(9)), child: Icon(_catIcon(_parseCat(e['category'])), size:14, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(e['calculatorName']??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700), maxLines:1, overflow: TextOverflow.ellipsis), Text('${e['primaryValue']??''} ${e['primaryUnit']??''}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700))])),
          Text(_time(e['createdAt']), style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
        ]))),
        if(store.history.isNotEmpty) Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed:(){ context.read<AppStore>().clearHistory(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('History cleared'))); }, icon: const Icon(Icons.clear_all_rounded, size:16), label: const Text('Clear history'))),
      ]))),
      const SizedBox(height:16),
      // Quick actions
      Row(children:[
        Expanded(child: _QuickAction(icon: Icons.calculate_rounded, label: 'Browse Calculators', desc: '${cals.length} tools', color: const Color(0xFF059669), onTap: ()=> onNavigate(1))),
        const SizedBox(width:10),
        Expanded(child: _QuickAction(icon: Icons.child_care_rounded, label: 'Peds Dosing', desc: '${drugs.length} drugs', color: const Color(0xFF7C3AED), onTap: ()=> onNavigate(2))),
      ]),
      const SizedBox(height:16),
      Card(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.7), child: Padding(padding: const EdgeInsets.all(14), child: Row(children:[
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(8)), child: Icon(Icons.shield_rounded, size:16, color: Colors.green.shade700)),
        const SizedBox(width:10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('Clinical decision support only', style: TextStyle(fontWeight: FontWeight.w700, fontSize:12)), SizedBox(height:2), Text('Verify all results and doses against local protocols and formularies before acting. Never delay definitive care.', style: TextStyle(fontSize:11, color:Colors.grey, height:1.3))])),
      ]))),
    ]);
  }
  List<FlSpot> _sparkFromHistory(List<Map<String,dynamic>> h){
    if(h.isEmpty) return [];
    // last 7 buckets
    final now = DateTime.now();
    final buckets = List<int>.filled(7, 0);
    for(final e in h){
      try{ final d=DateTime.parse(e['createdAt'].toString()); final diff=now.difference(d).inDays; if(diff>=0 && diff<7) buckets[6-diff]++; }catch(_){}
    }
    return List.generate(7, (i)=> FlSpot(i.toDouble(), buckets[i].toDouble()));
  }
}

class _StatCard extends StatelessWidget {
  final String title, value; final IconData icon; final List<Color> gradient;
  const _StatCard({required this.title, required this.value, required this.icon, required this.gradient});
  @override Widget build(BuildContext context)=> Expanded(child: Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
      borderRadius: BorderRadius.circular(16),
      boxShadow:[BoxShadow(color: gradient.first.withOpacity(0.28), blurRadius: 14, offset: const Offset(0,6))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.white, size:16)),
      const SizedBox(height:12),
      Text(value, style: const TextStyle(color: Colors.white, fontSize:22, fontWeight: FontWeight.w800, letterSpacing:-0.8, height:1)),
      Text(title, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize:11, fontWeight: FontWeight.w600, letterSpacing:0.4)),
    ]),
  ));
}

class _QuickAction extends StatelessWidget {
  final IconData icon; final String label, desc; final Color color; final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.desc, required this.color, required this.onTap});
  @override Widget build(BuildContext context)=> Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.all(14), child: Row(children:[
    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size:18)),
    const SizedBox(width:10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(label, style: const TextStyle(fontSize:12, fontWeight: FontWeight.w800)), Text(desc, style: const TextStyle(fontSize:11, color: Colors.grey))])),
    Icon(Icons.arrow_forward_rounded, size:16, color: Colors.grey.shade400),
  ]))));
}

class _EmptySpark extends StatelessWidget {
  @override Widget build(BuildContext context)=> Container(decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor)), child: Center(child: Text('No activity yet', style: TextStyle(fontSize:11, color: Colors.grey.shade500, fontWeight: FontWeight.w600))));
}

IconData _catIcon(dynamic cat){
  final s=cat.toString();
  if(s.contains('renal')) return Icons.water_drop_rounded;
  if(s.contains('emergency')) return Icons.bolt_rounded;
  if(s.contains('cardiology')) return Icons.favorite_rounded;
  if(s.contains('pulmonary')) return Icons.air_rounded;
  if(s.contains('gastro')) return Icons.monitor_heart_rounded;
  if(s.contains('paediatrics')) return Icons.child_care_rounded;
  return Icons.medical_services_rounded;
}
dynamic _parseCat(dynamic c){
  try{ return c; }catch(_){ return null; }
}
String _time(dynamic iso){
  try{ final d=DateTime.parse(iso.toString()); return "${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}"; }catch(_){ return iso?.toString().substring(11,16)??''; }
}
