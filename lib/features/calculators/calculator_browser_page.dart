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
  final _searchCtrl = TextEditingController();
  @override void dispose(){ _searchCtrl.dispose(); super.dispose(); }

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
      if(store.searchSort=='name') return a.name.compareTo(b.name);
      if(store.searchSort=='category') return a.category.index.compareTo(b.category.index);
      final fa=store.favorites.contains(a.id)?1:0, fb=store.favorites.contains(b.id)?1:0;
      if(fa!=fb) return fb-fa;
      return (b.popular?1:0)-(a.popular?1:0);
    });

    return Column(children:[
      // Header
      Container(padding: const EdgeInsets.fromLTRB(16,14,16,12), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(gradient: LinearGradient(colors:[Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withOpacity(0.75)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.calculate_rounded, color: Colors.white, size:20)),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Text('Clinical calculators', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize:16)),
            Text('${cals.length} validated tools • ${filtered.length} shown', style: TextStyle(color: Colors.grey.shade600, fontSize:11, fontWeight: FontWeight.w600)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:5), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(Icons.verified_rounded, size:12, color: Colors.green.shade600), const SizedBox(width:4), Text('${cals.where((c)=>c.popular).length} popular', style: TextStyle(fontSize:10, fontWeight: FontWeight.w700, color: Colors.green.shade700))])),
        ]),
        const SizedBox(height:12),
        // Search
        TextField(controller: _searchCtrl, decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded, size:20), hintText:'Search calculators, tags, indications…', suffixIcon: query.isNotEmpty? IconButton(icon: const Icon(Icons.clear_rounded, size:18), onPressed:(){ _searchCtrl.clear(); setState(()=>query='');}): PopupMenuButton<String>(icon: Icon(Icons.sort_rounded, size:18, color: Colors.grey.shade600), onSelected:(v)=> context.read<AppStore>().setSearchSort(v), itemBuilder:(c)=> const [PopupMenuItem(value:'popular', child: Text('Sort: Popular first')), PopupMenuItem(value:'name', child: Text('Sort: A → Z')), PopupMenuItem(value:'category', child: Text('Sort: Category'))])), onChanged:(v)=>setState(()=>query=v)),
        const SizedBox(height:12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
          ChoiceChip(label: Text('All · ${cals.length}'), selected: selectedCat==null, onSelected:(_)=>setState(()=>selectedCat=null), avatar: Icon(Icons.apps_rounded, size:14, color: selectedCat==null? Theme.of(context).colorScheme.primary: Colors.grey.shade600)),
          const SizedBox(width:8),
          ...calculatorCategories.map((cat)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(
            avatar: Icon(_iconFor(cat.id), size:14, color: selectedCat==cat.id? Theme.of(context).colorScheme.primary: Colors.grey.shade600),
            label: Text('${cat.label} (${cals.where((c)=>c.category==cat.id).length})', style: const TextStyle(fontSize:11, fontWeight: FontWeight.w700)),
            selected: selectedCat==cat.id,
            onSelected:(_)=>setState(()=>selectedCat= selectedCat==cat.id? null: cat.id)
          ))),
        ])),
        if(query.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Row(children:[
          Text('${filtered.length} results for "$query"', style: TextStyle(fontSize:11, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(onPressed:(){ _searchCtrl.clear(); setState(()=>query='');}, child: const Text('Clear', style: TextStyle(fontSize:11))),
        ])),
      ])),
      Expanded(child: filtered.isEmpty? _EmptyState(query: query, onClear: (){ _searchCtrl.clear(); setState((){ query=''; selectedCat=null;});}) : GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.32, crossAxisSpacing:12, mainAxisSpacing:12), itemCount: filtered.length, itemBuilder: (ctx,i){
        final c=filtered[i]; final isFav=store.favorites.contains(c.id);
        return _CalcCard(c: c, isFav: isFav, onFav: ()=> store.toggleFavorite(c.id), onTap: ()=> _open(c));
      })),
    ]);
  }
  IconData _iconFor(CalculatorCategoryId id){
    switch(id){
      case CalculatorCategoryId.general: return Icons.medical_services_rounded;
      case CalculatorCategoryId.renal: return Icons.water_drop_rounded;
      case CalculatorCategoryId.emergency: return Icons.bolt_rounded;
      case CalculatorCategoryId.cardiology: return Icons.favorite_rounded;
      case CalculatorCategoryId.pulmonary: return Icons.air_rounded;
      case CalculatorCategoryId.gastro: return Icons.monitor_heart_rounded;
      case CalculatorCategoryId.paediatrics: return Icons.child_care_rounded;
      default: return Icons.calculate_rounded;
    }
  }
  void _open(CalculatorMeta c){ showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_)=> CalculatorDialog(calc: c)); }
}

class _CalcCard extends StatelessWidget {
  final CalculatorMeta c; final bool isFav; final VoidCallback onFav, onTap;
  const _CalcCard({required this.c, required this.isFav, required this.onFav, required this.onTap});
  @override Widget build(BuildContext context){
    final catColor = _catColor(c.category);
    return Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: catColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: catColor.withOpacity(0.18))), child: Icon(_icon(c.category), size:16, color: catColor)),
        InkWell(onTap: onFav, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: isFav? Colors.amber.shade50: Colors.transparent, shape: BoxShape.circle, border: Border.all(color: isFav? Colors.amber.shade200: Colors.grey.shade200)), child: Icon(isFav? Icons.star_rounded: Icons.star_border_rounded, size:16, color: isFav? Colors.amber.shade600: Colors.grey.shade400))),
      ]),
      const SizedBox(height:8),
      Row(children:[
        if(c.popular) Container(margin: const EdgeInsets.only(right:6), padding: const EdgeInsets.symmetric(horizontal:6, vertical:2), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green.shade200)), child: Text('POPULAR', style: TextStyle(fontSize:8, fontWeight: FontWeight.w800, letterSpacing:0.6, color: Colors.green.shade700))),
        if(c.abbr!=null) Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:2), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Text(c.abbr!, style: TextStyle(fontSize:8, fontWeight: FontWeight.w800, color: Colors.grey.shade700, letterSpacing:0.5))),
      ]),
      const SizedBox(height:4),
      Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize:12, height:1.25, letterSpacing:-0.2), maxLines:2, overflow: TextOverflow.ellipsis),
      const SizedBox(height:3),
      Text(c.description, style: TextStyle(fontSize:10.5, color: Colors.grey.shade600, height:1.35), maxLines:2, overflow: TextOverflow.ellipsis),
      const Spacer(),
      Wrap(spacing:4, children: c.tags.take(2).map((t)=> Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:2.5), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.9), borderRadius: BorderRadius.circular(20)), child: Text(t, style: TextStyle(fontSize:9, fontWeight: FontWeight.w700, color: Colors.grey.shade700)))) .toList()),
    ]))));
  }
  IconData _icon(CalculatorCategoryId id){
    switch(id){
      case CalculatorCategoryId.general: return Icons.medical_services_rounded;
      case CalculatorCategoryId.renal: return Icons.water_drop_rounded;
      case CalculatorCategoryId.emergency: return Icons.bolt_rounded;
      case CalculatorCategoryId.cardiology: return Icons.favorite_rounded;
      case CalculatorCategoryId.pulmonary: return Icons.air_rounded;
      case CalculatorCategoryId.gastro: return Icons.monitor_heart_rounded;
      case CalculatorCategoryId.paediatrics: return Icons.child_care_rounded;
      default: return Icons.calculate_rounded;
    }
  }
  Color _catColor(CalculatorCategoryId id){
    switch(id){
      case CalculatorCategoryId.general: return const Color(0xFF059669);
      case CalculatorCategoryId.renal: return const Color(0xFF0EA5E9);
      case CalculatorCategoryId.emergency: return const Color(0xFFEF4444);
      case CalculatorCategoryId.cardiology: return const Color(0xFFDB2777);
      case CalculatorCategoryId.pulmonary: return const Color(0xFF7C3AED);
      case CalculatorCategoryId.gastro: return const Color(0xFFEA580C);
      case CalculatorCategoryId.paediatrics: return const Color(0xFF0891B2);
      default: return const Color(0xFF64748B);
    }
  }
}

class _EmptyState extends StatelessWidget {
  final String query; final VoidCallback onClear;
  const _EmptyState({required this.query, required this.onClear});
  @override Widget build(BuildContext context)=> Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children:[
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, shape: BoxShape.circle), child: Icon(Icons.search_off_rounded, size:32, color: Colors.grey.shade400)),
    const SizedBox(height:14),
    Text(query.isEmpty? 'No calculators' : 'No results for "$query"', style: const TextStyle(fontWeight: FontWeight.w800, fontSize:14)),
    const SizedBox(height:6),
    Text('Try a different term, or clear filters to see all tools.', style: TextStyle(fontSize:12, color: Colors.grey.shade600), textAlign: TextAlign.center),
    const SizedBox(height:14),
    OutlinedButton(onPressed: onClear, child: const Text('Clear search & filters')),
  ])));
}
