import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/store/app_store.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override Widget build(BuildContext context){
    final store = context.watch<AppStore>();
    return ListView(padding: const EdgeInsets.all(16), children:[
      Row(children:[
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.history_rounded, color: Theme.of(context).colorScheme.primary)),
        const SizedBox(width:12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text('History & Logs', style: Theme.of(context).textTheme.titleLarge),
          Text('${store.history.length} calculations • ${store.doseLog.length} doses • 100% offline', style: Theme.of(context).textTheme.bodyMedium),
        ])),
        Row(children:[
          OutlinedButton.icon(onPressed: (){
            final txt = context.read<AppStore>().exportHistoryJson();
            Clipboard.setData(ClipboardData(text: txt.isEmpty?'[]':txt));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('History JSON copied to clipboard')));
          }, icon: const Icon(Icons.copy_rounded, size:14), label: const Text('Copy JSON', style: TextStyle(fontSize:11))),
          const SizedBox(width:8),
          IconButton(onPressed: (){
            showDialog(context: context, builder: (c)=> AlertDialog(title: const Text('Clear all history?'), content: const Text('This will remove all calculation and dose logs.'), actions:[TextButton(onPressed: ()=> Navigator.pop(c), child: const Text('Cancel')), FilledButton(onPressed: (){ context.read<AppStore>().clearHistory(); context.read<AppStore>().clearDoseLog(); Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('History cleared'))); }, child: const Text('Clear'))]));
          }, icon: const Icon(Icons.delete_sweep_rounded)),
        ]),
      ]),
      const SizedBox(height:16),
      _Section(title: 'Calculations', count: store.history.length, emptyText: 'No calculations yet — run a calculator to see history here.', children: store.history.map((e)=> _HistoryTile(icon: Icons.calculate_rounded, title: e['calculatorName']??'', subtitle: '${e['primaryValue']??''} ${e['primaryUnit']??''} • ${e['category']??''}'.replaceAll('CalculatorCategoryId.', ''), time: _fmt(e['createdAt']))).toList()),
      const SizedBox(height:16),
      _Section(title: 'Paediatric Doses', count: store.doseLog.length, emptyText: 'No doses logged yet.', children: store.doseLog.map((e)=> _HistoryTile(icon: Icons.medication_rounded, title: e['drugName']??'', subtitle: '${e['doseMg']??''} mg • ${e['volumeMl']!=null?'${e['volumeMl']} mL • ':''}${e['formulation']??''}', time: _fmt(e['createdAt']))).toList()),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Icon(Icons.cloud_off_rounded, size:18, color: Theme.of(context).colorScheme.primary), const SizedBox(width:8), Text('Offline & Private', style: Theme.of(context).textTheme.titleSmall)]),
        const SizedBox(height:6),
        const Text('All history is stored locally on device via SharedPreferences. No sync, no cloud. Clearing data is irreversible.', style: TextStyle(fontSize:12, color: Colors.grey)),
      ]))),
    ]);
  }
  String _fmt(dynamic iso){
    try{ final d=DateTime.parse(iso.toString()); return "${d.day}/${d.month} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}"; }catch(_){ return iso?.toString().substring(0,16)??''; }
  }
}

class _Section extends StatelessWidget {
  final String title; final int count; final String emptyText; final List<Widget> children;
  const _Section({required this.title, required this.count, required this.emptyText, required this.children});
  @override Widget build(BuildContext context)=> Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text(title, style: Theme.of(context).textTheme.titleSmall), Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:3), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Text('$count', style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)))]),
    const SizedBox(height:12),
    if(children.isEmpty) Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor)), child: Row(children:[Icon(Icons.inbox_rounded, color: Colors.grey.shade400), const SizedBox(width:10), Expanded(child: Text(emptyText, style: const TextStyle(fontSize:12, color: Colors.grey)))]))
    else ...children,
  ])));
}

class _HistoryTile extends StatelessWidget {
  final IconData icon; final String title, subtitle, time;
  const _HistoryTile({required this.icon, required this.title, required this.subtitle, required this.time});
  @override Widget build(BuildContext context)=> Padding(padding: const EdgeInsets.only(bottom:10), child: Row(children:[
    Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.6), borderRadius: BorderRadius.circular(10)), child: Icon(icon, size:16, color: Theme.of(context).colorScheme.primary)),
    const SizedBox(width:10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(title, style: const TextStyle(fontSize:13, fontWeight: FontWeight.w700), maxLines:1, overflow: TextOverflow.ellipsis), Text(subtitle, style: const TextStyle(fontSize:11, color: Colors.grey), maxLines:1, overflow: TextOverflow.ellipsis)])),
    Text(time, style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
  ]));
}
