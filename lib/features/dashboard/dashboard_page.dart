import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/registry.dart';
import '../../core/data/drugs.dart';
import '../../core/store/app_store.dart';

class DashboardPage extends StatelessWidget {
  final void Function(int) onNavigate;
  const DashboardPage({super.key, required this.onNavigate});
  @override
  Widget build(BuildContext context){
    final store=context.watch<AppStore>();
    final cals=calculators;
    final favs=cals.where((c)=>store.favorites.contains(c.id)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors:[Theme.of(context).colorScheme.primary.withOpacity(0.12), Theme.of(context).colorScheme.surface]), borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.15))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Icon(Icons.verified_user, color: Theme.of(context).colorScheme.primary), const SizedBox(width:8), Text('CliniKit', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))]),
        const SizedBox(height:8),
        Text('Fast, reliable answers at the point of care', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:8),
        Text('${cals.length} validated calculators across ${calculatorCategories.length} sections, plus ${drugs.length} paediatric drugs — 100% offline.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height:16),
        Wrap(spacing:12, children:[
          FilledButton.icon(onPressed:()=>onNavigate(1), icon: const Icon(Icons.calculate), label: const Text('Open calculators')),
          OutlinedButton.icon(onPressed:()=>onNavigate(2), icon: const Icon(Icons.child_care), label: const Text('Paediatric dosing')),
        ])
      ])),
      const SizedBox(height:16),
      Row(children:[
        _StatCard(title:'Calculators', value:'${cals.length}', icon:Icons.calculate),
        const SizedBox(width:12),
        _StatCard(title:'Drugs', value:'${drugs.length}', icon:Icons.medication),
        const SizedBox(width:12),
        _StatCard(title:'History', value:'${store.history.length}', icon:Icons.history),
      ]),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[const Icon(Icons.star, size:18, color: Colors.amber), const SizedBox(width:6), Text('Favorites', style: Theme.of(context).textTheme.titleSmall)]),
        const SizedBox(height:8),
        favs.isEmpty ? const Text('No favorites yet — star calculators to pin them here.') : Wrap(spacing:8, runSpacing:8, children: favs.map((c)=> ActionChip(label: Text(c.name), onPressed:()=>onNavigate(1))).toList()),
      ]))),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Recent calculations', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height:8),
        store.history.isEmpty ? const Text('No calculations yet.', style: TextStyle(color: Colors.grey)) : Column(children: store.history.take(5).map((e)=> ListTile(dense:true, title: Text(e['calculatorName']??''), subtitle: Text('${e['primaryValue']??''} ${e['primaryUnit']??''}'), trailing: Text(e['createdAt']?.toString().substring(11,16)??''))).toList()),
        if(store.history.isNotEmpty) TextButton(onPressed:(){ store.clearHistory(); }, child: const Text('Clear history')),
      ]))),
      const SizedBox(height:16),
      const Card(child: Padding(padding: EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Icon(Icons.shield, size:18, color: Colors.green), SizedBox(width:6), Text('Clinical decision support only', style: TextStyle(fontWeight: FontWeight.w600))]),
        SizedBox(height:6),
        Text('Verify all results and doses against local protocols and formularies before acting.', style: TextStyle(fontSize:12, color:Colors.grey)),
      ]))),
    ]);
  }
}
class _StatCard extends StatelessWidget {
  final String title, value; final IconData icon;
  const _StatCard({required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context)=> Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children:[Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(height:8), Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), Text(title, style: const TextStyle(fontSize:12, color: Colors.grey))]))));
}
