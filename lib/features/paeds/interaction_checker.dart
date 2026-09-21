import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/drugs.dart';
import '../../core/logic/interactions.dart';
import '../../core/models/types.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';

class InteractionChecker extends StatefulWidget {
  const InteractionChecker({super.key});
  @override
  State<InteractionChecker> createState()=> _S();
}
class _S extends State<InteractionChecker> {
  final Set<String> selected = {};
  @override
  Widget build(BuildContext context){
    final report = selected.length>=2 ? checkInteractions(selected.toList()) : null;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(top:12),
      child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Icon(Icons.medication_rounded, color: cs.primary),
          const SizedBox(width:8),
          Text("Interaction Checker", style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          if(report!=null) Container(padding: const EdgeInsets.symmetric(horizontal:8,vertical:4), decoration: BoxDecoration(color: report.findings.isEmpty? (isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7)) : (isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2)), borderRadius: BorderRadius.circular(20)), child: Text("${report.findings.length} findings", style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: report.findings.isEmpty? (isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534)) : cs.error))),
        ]),
        const SizedBox(height:8),
        Wrap(spacing:6, runSpacing:6, children: drugs.map((d){
          final sel = selected.contains(d.id);
          return FilterChip(
            label: Text(d.genericName, style: const TextStyle(fontSize:11)),
            selected: sel,
            onSelected: (v){ setState(()=> v? selected.add(d.id): selected.remove(d.id)); },
            avatar: CircleAvatar(radius:6, backgroundColor: drugTintColor(context, d.category.name)),
          );
        }).toList()),
        const SizedBox(height:8),
        Row(children:[
          TextButton(onPressed: (){
            final store = context.read<AppStore>();
            final recentIds = store.doseLog.take(12).map((e)=> e['drugId']?.toString() ?? '').where((id)=> id.isNotEmpty).toSet().toList();
            setState(()=> selected.addAll(recentIds));
          }, child: const Text("Load from dose log", style: TextStyle(fontSize:11))),
          const Spacer(),
          TextButton(onPressed: ()=> setState(()=> selected.clear()), child: const Text("Clear")),
        ]),
        if(report!=null) ...[
          const Divider(),
          if(report.findings.isEmpty) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(12)), child: Row(children:[Icon(Icons.check_circle, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534), size:16), const SizedBox(width:6), Text("No interactions found for ${report.summary['drugsChecked']} drugs", style: TextStyle(color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534), fontWeight: FontWeight.w700, fontSize:12))])),
          for(var f in report.findings) ...[
            Builder(builder: (ctx){
              final fStyle = severityFor(ctx, f.severity.name);
              return Container(
                margin: const EdgeInsets.only(bottom:8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: fStyle.chipBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: fStyle.chipBorder),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
                  Row(children:[
                    Icon(f.severity==InteractionSeverity.severe? Icons.warning_rounded : f.severity==InteractionSeverity.moderate? Icons.error_outline_rounded : Icons.info_outline_rounded, size:14, color: fStyle.chipText),
                    const SizedBox(width:6),
                    Expanded(child: Text(f.title, style: TextStyle(fontWeight: FontWeight.w800, fontSize:11, color: fStyle.chipText))),
                    Container(padding: const EdgeInsets.symmetric(horizontal:6,vertical:2), decoration: BoxDecoration(color: fStyle.text, borderRadius: BorderRadius.circular(6)), child: Text(f.severity.name.toUpperCase(), style: TextStyle(color: fStyle.chipBg, fontSize:9, fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height:4),
                  Text(f.drugsDisplay, style: TextStyle(fontSize:11, fontWeight: FontWeight.w600, color: fStyle.text)),
                  Text(f.detail, style: TextStyle(fontSize:11, height:1.3, color: Theme.of(ctx).colorScheme.onSurface)),
                  const SizedBox(height:4),
                  Text("Recommendation: ${f.recommendation}", style: TextStyle(fontSize:11, fontWeight: FontWeight.w600, color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
                  if(f.monitoring.isNotEmpty) Text("Monitoring: ${f.monitoring}", style: TextStyle(fontSize:10, color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
                ]),
              );
            }),
          ],
        ],
      ])),
    );
  }
}
