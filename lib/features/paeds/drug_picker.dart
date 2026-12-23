import 'package:flutter/material.dart';
import '../../core/data/drugs.dart';
import '../../core/models/types.dart';
import '../../core/theme.dart';
import '../../core/utils/calc_helpers.dart';

/// Searchable list of drugs. Returns the chosen drug, or null if closed.
Future<Drug?> showDrugPicker(BuildContext context, {Drug? selected})=> showModalBottomSheet<Drug>(
  context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
  builder: (_)=> _DrugPicker(selected: selected));

class _DrugPicker extends StatefulWidget {
  final Drug? selected;
  const _DrugPicker({this.selected});
  @override State<_DrugPicker> createState()=> _S();
}
class _S extends State<_DrugPicker> {
  String query=''; DrugCategoryId? cat;
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final q = normalizeSearchTerm(query);
    final list = drugs.where((d)=> (cat==null || d.category==cat) && (q.isEmpty || normalizeSearchTerm('${d.genericName} ${d.drugClass} ${d.indications.join(' ')}').contains(q))).toList();
    // Matches on the name come before matches on class or indication.
    int rank(Drug d)=> q.isEmpty || normalizeSearchTerm(d.genericName).contains(q) ? 0 : 1;
    list.sort((a,b){ final r=rank(a)-rank(b); return r!=0? r : a.genericName.compareTo(b.genericName); });
    return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), child: SizedBox(height: MediaQuery.of(context).size.height*0.8, child: Column(children:[
      Padding(padding: const EdgeInsets.symmetric(horizontal:16), child: TextField(autofocus: true, onChanged: (v)=> setState(()=> query=v), decoration: const InputDecoration(hintText: 'Drug name, class or indication', prefixIcon: Icon(Icons.search_rounded, size:20)))),
      const SizedBox(height:8),
      SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal:16), child: Row(children:[
        ChoiceChip(label: const Text('All'), selected: cat==null, onSelected: (_)=> setState(()=> cat=null)),
        for(final c in drugCategories) Padding(padding: const EdgeInsets.only(left:8), child: ChoiceChip(label: Text(c.label), selected: cat==c.id, onSelected: (_)=> setState(()=> cat = cat==c.id? null : c.id))),
      ])),
      const SizedBox(height:4),
      Expanded(child: list.isEmpty
        ? Center(child: Text('No drug matches. Try another name or category.', style: TextStyle(fontSize:13, color: cs.onSurfaceVariant)))
        : ListView.builder(itemCount: list.length, itemBuilder: (_, i){
            final d=list[i]; final sel=d.id==widget.selected?.id;
            return ListTile(
              selected: sel,
              leading: Icon(Icons.medication_rounded, size:20, color: drugTintColor(context, d.category.name)),
              title: Text(d.genericName, style: const TextStyle(fontSize:14, fontWeight: FontWeight.w700)),
              subtitle: Text(d.drugClass, style: TextStyle(fontSize:12, color: cs.onSurfaceVariant)),
              trailing: sel? Icon(Icons.check_rounded, color: cs.primary) : null,
              onTap: ()=> Navigator.pop(context, d));
          })),
    ])));
  }
}
