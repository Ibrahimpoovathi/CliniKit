import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/registry.dart';
import '../../core/models/types.dart';
import '../../core/utils/calc_helpers.dart';
import '../../core/store/app_store.dart';
import 'calculator_dialog.dart';

class CalculatorBrowserPage extends StatefulWidget { const CalculatorBrowserPage({super.key}); @override State<CalculatorBrowserPage> createState()=> _State(); }
class _State extends State<CalculatorBrowserPage> {
  String query=''; CalculatorCategoryId? selectedCat;
  @override
  Widget build(BuildContext context){
    final store=context.watch<AppStore>();
    final cals=calculators;
    final filtered=cals.where((c){
      if(selectedCat!=null && c.category!=selectedCat) return false;
      if(query.isEmpty) return true;
      final q=normalizeSearchTerm(query);
      final hay=[c.name,c.description,c.useCase,c.abbr??'',...c.tags,...(c.searchAliases??[])].map((e)=> normalizeSearchTerm(e.toString())).join(' ');
      return hay.contains(q);
    }).toList()..sort((a,b){
      final fa=store.favorites.contains(a.id)?1:0, fb=store.favorites.contains(b.id)?1:0;
      if(fa!=fb) return fb-fa;
      return (b.popular?1:0)-(a.popular?1:0);
    });
    return Column(children:[
      Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.calculate, color: Colors.white, size:20)), const SizedBox(width:10), Text('Clinical calculators', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))]),
        const SizedBox(height:4), Text('${cals.length} validated tools across ${calculatorCategories.length} specialties', style: const TextStyle(color: Colors.grey, fontSize:12)),
        const SizedBox(height:10),
        TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText:'Search calculators, tags, indications…', suffixIcon: query.isNotEmpty? IconButton(icon: const Icon(Icons.clear), onPressed:()=>setState(()=>query='')):null, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged:(v)=>setState(()=>query=v)),
        const SizedBox(height:10),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
          ChoiceChip(label: Text('All · ${cals.length}'), selected: selectedCat==null, onSelected:(_)=>setState(()=>selectedCat=null)),
          const SizedBox(width:8),
          ...calculatorCategories.map((cat)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(label: Text('${cat.label} (${cals.where((c)=>c.category==cat.id).length})'), selected: selectedCat==cat.id, onSelected:(_)=>setState(()=>selectedCat= selectedCat==cat.id? null: cat.id)))),
        ])),
      ])),
      Expanded(child: filtered.isEmpty? const Center(child: Text('No calculators match.')) : GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.35, crossAxisSpacing:12, mainAxisSpacing:12), itemCount: filtered.length, itemBuilder: (ctx,i){
        final c=filtered[i]; final isFav=store.favorites.contains(c.id);
        return Card(child: InkWell(onTap: ()=> _open(c), borderRadius: BorderRadius.circular(12), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(8)), child: Icon(_iconFor(c.category), size:18)), InkWell(onTap:(){ store.toggleFavorite(c.id); }, child: Icon(isFav? Icons.star: Icons.star_border, size:18, color: isFav? Colors.amber: Colors.grey))]),
          const SizedBox(height:8),
          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize:13), maxLines:2, overflow: TextOverflow.ellipsis),
          const SizedBox(height:4),
          Text(c.description, style: const TextStyle(fontSize:11, color: Colors.grey), maxLines:2, overflow: TextOverflow.ellipsis),
          const Spacer(),
          Wrap(spacing:4, children: c.tags.take(2).map((t)=> Chip(label: Text(t, style: const TextStyle(fontSize:10)), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)).toList()),
        ]))));
      })),
    ]);
  }
  IconData _iconFor(CalculatorCategoryId id){
    switch(id){
      case CalculatorCategoryId.general: return Icons.medical_services;
      case CalculatorCategoryId.renal: return Icons.water_drop;
      case CalculatorCategoryId.emergency: return Icons.bolt;
      case CalculatorCategoryId.cardiology: return Icons.favorite;
      case CalculatorCategoryId.pulmonary: return Icons.air;
      case CalculatorCategoryId.gastro: return Icons.monitor_heart;
      case CalculatorCategoryId.paediatrics: return Icons.child_care;
      default: return Icons.calculate;
    }
  }
  void _open(CalculatorMeta c){ showModalBottomSheet(context: context, isScrollControlled: true, builder: (_)=> CalculatorDialog(calc: c)); }
}
