import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/registry.dart';
import '../../core/models/types.dart';
import '../../core/utils/calc_helpers.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';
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
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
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
      Container(padding: const EdgeInsets.fromLTRB(16,14,16,12), decoration: BoxDecoration(color: cs.surface, border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(gradient: LinearGradient(colors:[cs.primary, cs.primary.withOpacity(0.75)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.calculate_rounded, color: Colors.white, size:20)),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Text('Clinical calculators', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize:16)),
            Text('${cals.length} tools • ${filtered.length} shown', style: TextStyle(color: cs.onSurfaceVariant, fontSize:11, fontWeight: FontWeight.w600)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:5), decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(Icons.verified_rounded, size:12, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF16A34A)), const SizedBox(width:4), Text('${cals.where((c)=>c.popular).length} popular', style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D)))])),
        ]),
        const SizedBox(height:12),
        // Search
        TextField(controller: _searchCtrl, decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded, size:20), hintText:'Search calculators, tags, indications…', suffixIcon: query.isNotEmpty? IconButton(icon: const Icon(Icons.clear_rounded, size:18), onPressed:(){ _searchCtrl.clear(); setState(()=>query='');}): PopupMenuButton<String>(icon: Icon(Icons.sort_rounded, size:18, color: cs.onSurfaceVariant), onSelected:(v)=> context.read<AppStore>().setSearchSort(v), itemBuilder:(c)=> const [PopupMenuItem(value:'popular', child: Text('Sort: Popular first')), PopupMenuItem(value:'name', child: Text('Sort: A → Z')), PopupMenuItem(value:'category', child: Text('Sort: Category'))])), onChanged:(v)=>setState(()=>query=v)),
        const SizedBox(height:12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
          ChoiceChip(label: Text('All · ${cals.length}'), selected: selectedCat==null, onSelected:(_)=>setState(()=>selectedCat=null), avatar: Icon(Icons.apps_rounded, size:14, color: selectedCat==null? cs.primary: cs.onSurfaceVariant)),
          const SizedBox(width:8),
          ...calculatorCategories.map((cat)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(
            avatar: Icon(_iconFor(cat.id), size:14, color: selectedCat==cat.id? cs.primary: cs.onSurfaceVariant),
            label: Text('${cat.label} (${cals.where((c)=>c.category==cat.id).length})', style: const TextStyle(fontSize:11, fontWeight: FontWeight.w700)),
            selected: selectedCat==cat.id,
            onSelected:(_)=>setState(()=>selectedCat= selectedCat==cat.id? null: cat.id)
          ))),
        ])),
        if(query.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Row(children:[
          Text('${filtered.length} results for "$query"', style: TextStyle(fontSize:11, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(onPressed:(){ _searchCtrl.clear(); setState(()=>query='');}, child: const Text('Clear', style: TextStyle(fontSize:11))),
        ])),
      ])),
      Expanded(child: filtered.isEmpty? _EmptyState(query: query, onClear: (){ _searchCtrl.clear(); setState((){ query=''; selectedCat=null;});}) : ListView.builder(padding: const EdgeInsets.all(12), itemCount: (filtered.length+1)~/2, itemBuilder: (ctx,row){
        // Rows size to their content, so cards never clip whatever the screen width or font size.
        Widget card(int i){
          if(i>=filtered.length) return const SizedBox();
          final c=filtered[i];
          return _CalcCard(c: c, isFav: store.favorites.contains(c.id), onFav: ()=> store.toggleFavorite(c.id), onTap: ()=> openCalculator(context, c.id));
        }
        return Padding(padding: const EdgeInsets.only(bottom:12), child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
          Expanded(child: card(row*2)), const SizedBox(width:12), Expanded(child: card(row*2+1)),
        ])));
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
}

class _CalcCard extends StatelessWidget {
  final CalculatorMeta c; final bool isFav; final VoidCallback onFav, onTap;
  const _CalcCard({required this.c, required this.isFav, required this.onFav, required this.onTap});
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final tintBg = catTintBg(context, c.category.name);
    final tintFg = catTintColor(context, c.category.name);
    return Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: tintBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: tintFg.withOpacity(0.18))), child: Icon(_icon(c.category), size:16, color: tintFg)),
        InkWell(onTap: onFav, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: isFav? (isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7)): Colors.transparent, shape: BoxShape.circle, border: Border.all(color: isFav? (isDark ? const Color(0xFF92400E) : const Color(0xFFFCD34D)): Theme.of(context).dividerColor)), child: Icon(isFav? Icons.star_rounded: Icons.star_border_rounded, size:16, color: isFav? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706)): cs.onSurfaceVariant))),
      ]),
      const SizedBox(height:8),
      Wrap(spacing:6, runSpacing:4, children:[
        if(c.popular) Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:2), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20), border: Border.all(color: isDark ? const Color(0xFF166534) : const Color(0xFF86EFAC))), child: Text('POPULAR', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, letterSpacing:0.6, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D)))),
        if(c.abbr!=null) Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:2), decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Text(c.abbr!, style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant, letterSpacing:0.5))),
      ]),
      const SizedBox(height:4),
      Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize:12, height:1.25, letterSpacing:-0.2), maxLines:2, overflow: TextOverflow.ellipsis),
      const SizedBox(height:3),
      Text(c.description, style: TextStyle(fontSize:11, color: cs.onSurfaceVariant, height:1.35), maxLines:2, overflow: TextOverflow.ellipsis),
      const SizedBox(height:6),
      Wrap(spacing:4, runSpacing:4, children: c.tags.take(2).map((t)=> Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:2.5), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.9), borderRadius: BorderRadius.circular(20)), child: Text(t, style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)))).toList()),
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
}

class _EmptyState extends StatelessWidget {
  final String query; final VoidCallback onClear;
  const _EmptyState({required this.query, required this.onClear});
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children:[
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: cs.surfaceContainerHighest, shape: BoxShape.circle), child: Icon(Icons.search_off_rounded, size:32, color: cs.onSurfaceVariant)),
      const SizedBox(height:14),
      Text(query.isEmpty? 'No calculators' : 'No results for "$query"', style: const TextStyle(fontWeight: FontWeight.w800, fontSize:14)),
      const SizedBox(height:6),
      Text('Try a different term, or clear filters to see all tools.', style: TextStyle(fontSize:12, color: cs.onSurfaceVariant), textAlign: TextAlign.center),
      const SizedBox(height:14),
      OutlinedButton(onPressed: onClear, child: const Text('Clear search & filters')),
    ])));
  }
}
