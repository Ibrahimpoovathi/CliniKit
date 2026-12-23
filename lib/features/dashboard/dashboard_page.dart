import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/data/registry.dart';
import '../../core/data/drugs.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';
import '../../core/widgets/confirm_clear.dart';
import '../calculators/calculator_dialog.dart';
import '../tools/unit_converter.dart';

class DashboardPage extends StatelessWidget {
  final void Function(int) onNavigate;
  final VoidCallback? onEmergency;
  const DashboardPage({super.key, required this.onNavigate, this.onEmergency});
  @override
  Widget build(BuildContext context){
    final store=context.watch<AppStore>();
    final cals=calculators;
    final favs=cals.where((c)=>store.favorites.contains(c.id)).toList();
    final historyCounts = store.historyCountByCategory();
    final sparkData = _sparkFromHistory(store.history);
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.symmetric(horizontal:16, vertical:16), children: [
      // Emergency doses: one tap from launch
      SizedBox(width: double.infinity, child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
        onPressed: onEmergency ?? ()=> onNavigate(2), icon: const Icon(Icons.sos_rounded, size:20), label: const Text('Paediatric emergency doses'))),
      const SizedBox(height:16),
      // Favorites
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(8)), child: Icon(Icons.star_rounded, size:16, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E))), const SizedBox(width:8), Text('Favorites', style: Theme.of(context).textTheme.titleSmall), const Spacer(), Text('${favs.length} pinned', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))]),
        const SizedBox(height:10),
        favs.isEmpty ? Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03).withOpacity(0.6) : const Color(0xFFFEF3C7).withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? const Color(0xFF92400E) : const Color(0xFFFCD34D))), child: Row(children:[Icon(Icons.star_border_rounded, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFFCD34D)), const SizedBox(width:10), Expanded(child: Text('No favorites yet — star calculators to pin them here for one-tap access.', style: TextStyle(fontSize:12, color: Theme.of(context).colorScheme.onSurfaceVariant)))]))
        : Wrap(spacing:8, runSpacing:8, children: favs.map((c)=> ActionChip(
            avatar: Icon(_catIcon(c.category), size:14, color: cs.primary),
            label: Text(c.abbr??c.name, style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700)),
            onPressed:()=> openCalculator(context, c.id),
            backgroundColor: cs.primaryContainer.withOpacity(0.7),
            side: BorderSide(color: cs.primary.withOpacity(0.15)),
          )).toList()),
      ]))),
      const SizedBox(height:16),
      // Hero panel §5.3
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[cs.primary.withOpacity(0.10), cs.primary.withOpacity(isDark?0.04:0.06), cs.surface]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.primary.withOpacity(0.15)),
        ),
        child: Stack(children:[
          Positioned.fill(child: Opacity(opacity: 0.4, child: CustomPaint(painter: _DotGridPainter(isDark: isDark)))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Wrap(spacing:8, runSpacing:6, children:[
              Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:5), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.primary.withOpacity(0.2))), child: Row(mainAxisSize: MainAxisSize.min, children:[Container(width:6,height:6, decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle)), const SizedBox(width:6), Text('OFFLINE • 100% LOCAL', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, letterSpacing:0.8, color: cs.primary, fontFeatures: const [FontFeature.tabularFigures()]))])),
              Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.primary.withOpacity(0.2))), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(Icons.verified_rounded, size:12, color: cs.primary), const SizedBox(width:4), Text('${cals.length} calculators', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: cs.primary))]))]),
            const SizedBox(height:14),
            Text('CliniKit', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.8)),
            const SizedBox(height:6),
            Text('Fast, reliable answers at the point of care', style: TextStyle(fontSize:15, fontWeight: FontWeight.w600, height:1.3, color: cs.onSurface)),
            const SizedBox(height:6),
            Text('${cals.length} calculators across ${calculatorCategories.length} sections, plus ${drugs.length} paediatric drugs — 100% offline, no network required.', style: TextStyle(color: cs.onSurfaceVariant, fontSize:12, height:1.5)),
            const SizedBox(height:16),
            Wrap(spacing:10, runSpacing:10, children:[
              FilledButton.icon(onPressed:()=>onNavigate(1), icon: const Icon(Icons.calculate_rounded, size:18), label: const Text('Open calculators', style: TextStyle(fontWeight: FontWeight.w600))),
              OutlinedButton.icon(onPressed:()=>onNavigate(2), icon: const Icon(Icons.child_care_rounded, size:18), label: const Text('Paediatric dosing', style: TextStyle(fontWeight: FontWeight.w600))),
            ]),
          ]),
        ]),
      ),
      const SizedBox(height:16),
      // Stat row
      Row(children:[
        _StatCard(title:'Calculators', value:'${cals.length}', icon:Icons.calculate_rounded, color: cs.primary),
        const SizedBox(width:10),
        _StatCard(title:'Drugs', value:'${drugs.length}', icon:Icons.medication_rounded, color: const Color(0xFF7C3AED)),
        const SizedBox(width:10),
        _StatCard(title:'History', value:'${store.history.length}', icon:Icons.history_rounded, color: const Color(0xFFDB2777)),
      ]),
      const SizedBox(height:16),
      // Activity sparkline
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)), child: Icon(Icons.show_chart_rounded, size:16, color: cs.primary)),
          const SizedBox(width:8),
          Text('Activity', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:3), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)), child: Text('${store.history.length+store.doseLog.length} events', style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534)))),
        ]),
        const SizedBox(height:12),
        SizedBox(height: 64, child: sparkData.isEmpty? _EmptySpark(): LineChart(
          LineChartData(
            gridData: FlGridData(show:false),
            titlesData: FlTitlesData(show:false),
            borderData: FlBorderData(show:false),
            lineBarsData:[
              LineChartBarData(spots: sparkData, isCurved:true, color: cs.primary, barWidth:2.6, isStrokeCapRound:true, dotData: FlDotData(show:false), belowBarData: BarAreaData(show:true, color: cs.primary.withOpacity(0.12))),
            ],
          ),
        )),
        const SizedBox(height:8),
        Wrap(spacing:6, children: historyCounts.entries.take(4).map((e)=> Chip(label: Text('${e.key.replaceAll('CalculatorCategoryId.', '')}: ${e.value}', style: const TextStyle(fontSize:11)), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, backgroundColor: cs.surfaceContainerHighest)).toList()),
        if(historyCounts.isEmpty) Text('Run calculators to see your activity trend.', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]))),
      const SizedBox(height:16),
      // Recent calculations
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Text('Recent calculations', style: Theme.of(context).textTheme.titleSmall), const Spacer(), if(store.history.isNotEmpty) TextButton(onPressed:()=> onNavigate(3), child: const Text('View all'))]),
        const SizedBox(height:8),
        if(store.history.isEmpty) Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[Icon(Icons.history_toggle_off_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant), const SizedBox(width:10), Text('No calculations yet.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize:12))])),
        if(store.history.isNotEmpty) ...store.history.take(5).map((e)=> Padding(padding: const EdgeInsets.only(bottom:8), child: Material(color: cs.surfaceContainerHighest.withOpacity(0.55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)), clipBehavior: Clip.antiAlias, child: InkWell(onTap: ()=> openCalculator(context, '${e['calculatorId']}'), child: Padding(padding: const EdgeInsets.all(12), child: Row(children:[
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(9)), child: Icon(_catIcon(_parseCat(e['category'])), size:14, color: cs.primary)),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(e['calculatorName']??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700), maxLines:1, overflow: TextOverflow.ellipsis), Text('${e['primaryValue']??''} ${e['primaryUnit']??''}', style: TextStyle(fontSize:11, color: cs.primary, fontWeight: FontWeight.w700))])),
          Text(_time(e['createdAt']), style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
        ])))))),
        if(store.history.isNotEmpty) Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed:()=> confirmClear(context, title: 'Clear calculation history?', message: 'This removes all saved calculations. It cannot be undone.', onConfirm: store.clearHistory), icon: const Icon(Icons.clear_all_rounded, size:16), label: const Text('Clear history'))),
      ]))),
      const SizedBox(height:16),
      // Quick actions
      Row(children:[
        Expanded(child: _QuickAction(icon: Icons.calculate_rounded, label: 'Browse Calculators', desc: '${cals.length} tools', color: cs.primary, onTap: ()=> onNavigate(1))),
        const SizedBox(width:10),
        Expanded(child: _QuickAction(icon: Icons.child_care_rounded, label: 'Peds Dosing', desc: '${drugs.length} drugs', color: const Color(0xFF7C3AED), onTap: ()=> onNavigate(2))),
      ]),
      const SizedBox(height:16),
      const UnitConverterPage(),
      const SizedBox(height:16),
      Card(color: cs.surfaceContainerHighest.withOpacity(0.7), child: Padding(padding: const EdgeInsets.all(14), child: Row(children:[
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)), child: Icon(Icons.shield_rounded, size:16, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534))),
        const SizedBox(width:10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[const Text('Clinical decision support only', style: TextStyle(fontWeight: FontWeight.w700, fontSize:12)), const SizedBox(height:2), Text('Verify all results and doses against local protocols and formularies before acting. Never delay definitive care.', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, height:1.3))])),
      ]))),
    ]);
  }
  List<FlSpot> _sparkFromHistory(List<Map<String,dynamic>> h){
    if(h.isEmpty) return [];
    final now = DateTime.now();
    final buckets = List<int>.filled(7, 0);
    for(final e in h){
      try{ final d=DateTime.parse(e['createdAt'].toString()); final diff=now.difference(d).inDays; if(diff>=0 && diff<7) buckets[6-diff]++; }catch(_){}
    }
    return List.generate(7, (i)=> FlSpot(i.toDouble(), buckets[i].toDouble()));
  }
}

class _StatCard extends StatelessWidget {
  final String title, value; final IconData icon; final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  @override Widget build(BuildContext context){
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return Expanded(child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.7)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark?0.15:0.04), blurRadius: 8, offset: const Offset(0,2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size:16)),
            const Spacer(),
            Container(width:6,height:6,decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          ]),
          const SizedBox(height:10),
          CountUp(value: int.tryParse(value) ?? 0, duration: const Duration(milliseconds: 600)),
          Text(title, style: TextStyle(color: cs.onSurfaceVariant, fontSize:11, fontWeight: FontWeight.w600, letterSpacing:0.4)),
        ]),
      ),
    ));
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon; final String label, desc; final Color color; final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.desc, required this.color, required this.onTap});
  @override Widget build(BuildContext context)=> Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.all(14), child: Row(children:[
    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size:18)),
    const SizedBox(width:10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(label, style: const TextStyle(fontSize:12, fontWeight: FontWeight.w800)), Text(desc, style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant))])),
    Icon(Icons.arrow_forward_rounded, size:16, color: Theme.of(context).colorScheme.onSurfaceVariant),
  ]))));
}

class _EmptySpark extends StatelessWidget {
  @override Widget build(BuildContext context)=> Container(decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor)), child: Center(child: Text('No activity yet', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))));
}

IconData _catIcon(dynamic cat){
  final s=cat.toString();
  if(s.contains('renal')) return Icons.water_drop_rounded;
  if(s.contains('emergency')) return Icons.bolt_rounded;
  if(s.contains('cardiology')) return Icons.favorite_rounded;
  if(s.contains('pulmonary')) return Icons.air_rounded;
  if(s.contains('respiratory')) return Icons.air_rounded;
  if(s.contains('gastro')) return Icons.monitor_heart_rounded;
  if(s.contains('paediatrics')) return Icons.child_care_rounded;
  if(s.contains('neuro')) return Icons.psychology_rounded;
  if(s.contains('obg')) return Icons.pregnant_woman_rounded;
  if(s.contains('surgery')) return Icons.content_cut_rounded;
  return Icons.medical_services_rounded;
}

class _DotGridPainter extends CustomPainter {
  final bool isDark;
  const _DotGridPainter({required this.isDark});
  @override void paint(Canvas canvas, Size size){
    final paint = Paint()..color = (isDark ? const Color(0xFF00BC7C) : const Color(0xFF007A54)).withOpacity(isDark?0.12:0.08)..style=PaintingStyle.fill;
    const gap = 22.0;
    for(double x=0; x<size.width; x+=gap){
      for(double y=0; y<size.height; y+=gap){
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=> false;
}
dynamic _parseCat(dynamic c){
  try{ return c; }catch(_){ return null; }
}
String _time(dynamic iso){
  try{ final d=DateTime.parse(iso.toString()); return "${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}"; }catch(_){ return iso?.toString().substring(11,16)??''; }
}
