import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/drugs.dart';
import '../../core/logic/dose_engine.dart';
import '../../core/models/types.dart';
import '../../core/store/app_store.dart';
import 'resus_card.dart';

class PaedsPage extends StatefulWidget { const PaedsPage({super.key}); @override State<PaedsPage> createState()=> _S(); }
class _S extends State<PaedsPage>{
  final weightCtrl=TextEditingController(text:'16');
  final ageCtrl=TextEditingController(text:'48');
  Drug? selectedDrug;
  String? selectedRegimen, selectedForm;
  double? customMgPerKg;
  DoseResult? result;
  String? error;
  @override void initState(){ super.initState(); selectedDrug=drugs.first; selectedRegimen=selectedDrug!.dosing.regimens.first.id; selectedForm=selectedDrug!.formulations.first.id; }
  void _compute(){
    try{
      final w=double.tryParse(weightCtrl.text); if(w==null) throw Exception('Enter weight');
      final age=int.tryParse(ageCtrl.text);
      final r=computeDose(drugId:selectedDrug!.id, formulationId:selectedForm!, regimenId:selectedRegimen!, weightKg:w, ageMonths:age, mgPerKg:customMgPerKg);
      if(!r.ok) { setState(()=> error=r.error); return; }
      setState(()=> result=r);
      context.read<AppStore>().addDoseLog({'drugId':r.drug['id'],'drugName':r.drug['genericName'],'formulation':r.formulation['label'],'weightKg':w,'doseMg':r.computed['doseMg'],'volumeMl':r.computed['volumeMl'],'createdAt':DateTime.now().toIso8601String()});
    } catch(e){ setState(()=> error=e.toString()); }
  }
  @override Widget build(BuildContext context){
    final cats=drugCategories;
    return ListView(padding: const EdgeInsets.all(16), children:[
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Patient', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height:12),
        Row(children:[
          Expanded(child: TextField(controller: weightCtrl, decoration: const InputDecoration(labelText:'Weight (kg)', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
          const SizedBox(width:12),
          Expanded(child: TextField(controller: ageCtrl, decoration: const InputDecoration(labelText:'Age (months)', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
        ]),
        const SizedBox(height:12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: cats.map((c)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(label: Text(c.label), selected:false, onSelected:(_){}))).toList())),
      ]))),
      const SizedBox(height:12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Drug', style: Theme.of(context).textTheme.titleSmall),
        DropdownButton<Drug>(value:selectedDrug, isExpanded:true, items: drugs.map((d)=> DropdownMenuItem(value:d, child: Text(d.genericName, overflow: TextOverflow.ellipsis))).toList(), onChanged:(v)=> setState(()=> selectedDrug=v)),
        if(selectedDrug!=null) ...[
          const SizedBox(height:8),
          Text('Regimen', style: Theme.of(context).textTheme.labelLarge),
          ...selectedDrug!.dosing.regimens.map((r)=> RadioListTile<String>(title: Text(r.label, style: const TextStyle(fontSize:12)), subtitle: Text('${r.mgPerKg} mg/kg • ${r.perDay}×/day', style: const TextStyle(fontSize:11)), value:r.id, groupValue:selectedRegimen, onChanged:(v)=> setState(()=> selectedRegimen=v))),
          const SizedBox(height:8),
          Text('Formulation', style: Theme.of(context).textTheme.labelLarge),
          ...selectedDrug!.formulations.map((f)=> RadioListTile<String>(title: Text(f.label, style: const TextStyle(fontSize:12)), subtitle: Text('${f.route} • ${f.strengthMg} mg / ${f.perUnit} • ${f.device}', style: const TextStyle(fontSize:11)), value:f.id, groupValue:selectedForm, onChanged:(v)=> setState(()=> selectedForm=v))),
        ],
        const SizedBox(height:12),
        FilledButton.icon(onPressed: _compute, icon: const Icon(Icons.calculate), label: const Text('Calculate dose')),
        if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Text(error!, style: const TextStyle(color: Colors.red))),
      ]))),
      if(result!=null) ...[
        const SizedBox(height:12),
        Card(color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text('${result!.drug['genericName']}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height:8),
          Row(children:[
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(12)), child: Column(children:[Text('${result!.computed['doseMg']}', style: const TextStyle(color: Colors.white, fontSize:22, fontWeight: FontWeight.bold)), const Text('mg', style: TextStyle(color: Colors.white70))])),
            const SizedBox(width:12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Text(result!.computed['displayAmount'], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              Text(result!.formulation['label'], style: const TextStyle(fontSize:12, color: Colors.grey)),
              Text(result!.measuringAdvice, style: const TextStyle(fontSize:11)),
            ])),
          ]),
          const SizedBox(height:12),
          Wrap(spacing:6, runSpacing:6, children: result!.safeguards.map((s)=> Chip(label: Text(s.label, style: const TextStyle(fontSize:10)), backgroundColor: s.level=='ok'? Colors.green.shade100 : s.level=='warn'? Colors.amber.shade100 : Colors.red.shade100)).toList()),
          if(result!.warnings.isNotEmpty) ...[
            const SizedBox(height:8),
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: result!.warnings.map((w)=> Text('⚠️ $w', style: const TextStyle(fontSize:11))).toList())),
          ],
          const SizedBox(height:8),
          Text('Daily: ${result!.computed['dailyMg']} mg (${result!.computed['dailyMgPerKg']} mg/kg/day) • Frequency: ${result!.computed['frequencyDisplay']}', style: const TextStyle(fontSize:11)),
        ]))),
        const SizedBox(height:12),
        // compare button
        OutlinedButton.icon(onPressed: ()=> _showCompare(), icon: const Icon(Icons.compare), label: const Text('Compare all formulations')),
      ],
      const SizedBox(height:16),
      ResusCard(weightKg: double.tryParse(weightCtrl.text) ?? 0, ageYears: (int.tryParse(ageCtrl.text)??0)/12),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Recent doses', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height:8),
        Consumer<AppStore>(builder: (ctx, store, _)=> store.doseLog.isEmpty? const Text('No doses logged', style: TextStyle(color: Colors.grey)): Column(children: store.doseLog.take(5).map((e)=> ListTile(dense:true, title: Text(e['drugName']??''), subtitle: Text('${e['doseMg']} mg • ${e['volumeMl']??''} mL'))).toList())),
      ]))),
    ]);
  }
  void _showCompare(){
    final w=double.tryParse(weightCtrl.text)??16; final age=int.tryParse(ageCtrl.text);
    showModalBottomSheet(context: context, isScrollControlled:true, builder: (_)=> DraggableScrollableSheet(expand:false, initialChildSize:0.7, builder: (ctx, sc)=> Container(decoration: BoxDecoration(color: Theme.of(context).canvasColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))), child: ListView(controller: sc, padding: const EdgeInsets.all(16), children:[
      Text('Compare formulations — ${selectedDrug!.genericName}', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height:12),
      ...selectedDrug!.formulations.map((f){
        final r=computeDose(drugId:selectedDrug!.id, formulationId:f.id, regimenId:selectedRegimen!, weightKg:w, ageMonths:age);
        return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(f.label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Route: ${f.route} • ${f.device}', style: const TextStyle(fontSize:11, color: Colors.grey)),
          const SizedBox(height:6),
          Text(r.ok? '${r.computed['doseMg']} mg = ${r.computed['displayAmount']}' : r.error??'', style: const TextStyle(fontSize:12)),
          if(r.warnings.isNotEmpty) Text(r.warnings.first, style: const TextStyle(fontSize:10, color: Colors.orange)),
          const SizedBox(height:6),
          TextButton(onPressed:(){ setState(()=> selectedForm=f.id); Navigator.pop(context); _compute(); }, child: const Text('Use this')),
        ])));
      }),
    ]))));
  }
}
