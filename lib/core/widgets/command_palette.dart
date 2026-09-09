import 'package:flutter/material.dart';
import '../../core/data/registry.dart';
import '../../core/data/drugs.dart';
import '../../core/utils/calc_helpers.dart';

class CommandPalette extends StatelessWidget {
  final Function(int) onNavigate;
  final Function(String) onOpenCalculator;
  final Function(String) onOpenDrug;
  const CommandPalette({super.key, required this.onNavigate, required this.onOpenCalculator, required this.onOpenDrug});

  @override
  Widget build(BuildContext context){
    return IconButton(
      icon: const Icon(Icons.search_rounded),
      onPressed: ()=> showDialog(context: context, builder: (ctx)=> _Dialog(onNavigate: onNavigate, onOpenCalculator: onOpenCalculator, onOpenDrug: onOpenDrug)),
    );
  }
}

class _Dialog extends StatefulWidget {
  final Function(int) onNavigate;
  final Function(String) onOpenCalculator;
  final Function(String) onOpenDrug;
  const _Dialog({required this.onNavigate, required this.onOpenCalculator, required this.onOpenDrug});
  @override
  State<_Dialog> createState()=> _S();
}
class _S extends State<_Dialog> {
  final ctrl = TextEditingController();
  String query = "";
  @override
  Widget build(BuildContext context){
    final q = normalizeSearchTerm(query);
    final cs = Theme.of(context).colorScheme;
    final calcs = calculators.where((c){
      final hay = normalizeSearchTerm("${c.name} ${c.abbr??''} ${c.description} ${c.useCase} ${c.tags.join(' ')} ${(c.searchAliases??[]).join(' ')}");
      return q.isEmpty || hay.contains(q);
    }).toList();
    final drugsFiltered = drugs.where((d){
      final hay = normalizeSearchTerm("${d.genericName} ${d.drugClass} ${d.indications.join(' ')}");
      return q.isEmpty || hay.contains(q);
    }).toList();
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(height: MediaQuery.of(context).size.height*0.7, width: 600, child: Column(children:[
        Padding(padding: const EdgeInsets.all(12), child: TextField(controller: ctrl, autofocus: true, decoration: InputDecoration(hintText: "Search calculators, drugs, or jump to tab…", prefixIcon: const Icon(Icons.search_rounded), suffixIcon: IconButton(icon: const Icon(Icons.close_rounded), onPressed: ()=> Navigator.pop(context)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (v)=> setState(()=> query=v))),
        const Divider(height:1),
        Expanded(child: ListView(children:[
          if(q.isEmpty) ...[
            ListTile(title: const Text("Quick actions", style: TextStyle(fontWeight: FontWeight.w800, fontSize:12)), subtitle: const Text("Jump to a tab")),
            ListTile(leading: const Icon(Icons.dashboard_rounded), title: const Text("Dashboard"), onTap: (){ Navigator.pop(context); widget.onNavigate(0); }),
            ListTile(leading: const Icon(Icons.calculate_rounded), title: const Text("Calculators"), onTap: (){ Navigator.pop(context); widget.onNavigate(1); }),
            ListTile(leading: const Icon(Icons.child_care_rounded), title: const Text("Paeds Dose"), onTap: (){ Navigator.pop(context); widget.onNavigate(2); }),
          ],
          if(calcs.isNotEmpty) ...[
            Padding(padding: const EdgeInsets.all(12), child: Text("Calculators • ${calcs.length}", style: TextStyle(fontWeight: FontWeight.w800, fontSize:11, letterSpacing:0.6, color: cs.onSurfaceVariant))),
            ...calcs.take(10).map((c)=> ListTile(leading: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)), child: Icon(Icons.calculate_rounded, size:14, color: cs.primary)), title: Text(c.name, style: const TextStyle(fontSize:13, fontWeight: FontWeight.w700)), subtitle: Text(c.description, style: TextStyle(fontSize:11, color: cs.onSurfaceVariant), maxLines:1, overflow: TextOverflow.ellipsis), onTap: (){ Navigator.pop(context); widget.onOpenCalculator(c.id); })),
          ],
          if(drugsFiltered.isNotEmpty) ...[
            Padding(padding: const EdgeInsets.all(12), child: Text("Paediatric drugs • ${drugsFiltered.length}", style: TextStyle(fontWeight: FontWeight.w800, fontSize:11, letterSpacing:0.6, color: cs.onSurfaceVariant))),
            ...drugsFiltered.take(8).map((d)=> ListTile(leading: Icon(Icons.medication_rounded, size:16, color: cs.primary), title: Text(d.genericName, style: const TextStyle(fontSize:13, fontWeight: FontWeight.w700)), subtitle: Text("${d.drugClass} • ${d.dosing.minMgPerKgDose}-${d.dosing.maxMgPerKgDose} mg/kg", style: TextStyle(fontSize:11, color: cs.onSurfaceVariant)), onTap: (){ Navigator.pop(context); widget.onOpenDrug(d.id); })),
          ],
          if(q.isNotEmpty && calcs.isEmpty && drugsFiltered.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text("No results — try a different term (e.g. 'vasc', 'bili', 'asthma')", style: TextStyle(color: cs.onSurfaceVariant))),
        ])),
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16))), child: Row(children:[
          Container(padding: const EdgeInsets.symmetric(horizontal:6,vertical:2), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: Theme.of(context).dividerColor)), child: const Text("↑↓", style: TextStyle(fontSize:10, fontWeight: FontWeight.w700))),
          const SizedBox(width:4),
          Text("navigate", style: TextStyle(fontSize:10, color: cs.onSurfaceVariant)),
          const SizedBox(width:8),
          Container(padding: const EdgeInsets.symmetric(horizontal:6,vertical:2), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: Theme.of(context).dividerColor)), child: const Text("↵", style: TextStyle(fontSize:10, fontWeight: FontWeight.w700))),
          const SizedBox(width:4),
          Text("select", style: TextStyle(fontSize:10, color: cs.onSurfaceVariant)),
          const Spacer(),
          Text("⌘K", style: TextStyle(fontSize:10, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
        ]))
      ])),
    );
  }
}
