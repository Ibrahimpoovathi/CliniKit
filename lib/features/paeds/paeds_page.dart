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
  DrugCategoryId? filterCat;
  final _formKey = GlobalKey<FormState>();
  @override void initState(){ super.initState(); selectedDrug=drugs.first; selectedRegimen=selectedDrug!.dosing.regimens.first.id; selectedForm=selectedDrug!.formulations.first.id; }
  void _compute(){
    if(!_formKey.currentState!.validate()) return;
    try{
      final w=double.tryParse(weightCtrl.text); if(w==null) throw Exception('Enter valid weight');
      final age=int.tryParse(ageCtrl.text);
      final r=computeDose(drugId:selectedDrug!.id, formulationId:selectedForm!, regimenId:selectedRegimen!, weightKg:w, ageMonths:age, mgPerKg:customMgPerKg);
      if(!r.ok) { setState(()=> error=r.error); return; }
      setState(()=> result=r);
      context.read<AppStore>().addDoseLog({'drugId':r.drug['id'],'drugName':r.drug['genericName'],'formulation':r.formulation['label'],'weightKg':w,'doseMg':r.computed['doseMg'],'volumeMl':r.computed['volumeMl'],'createdAt':DateTime.now().toIso8601String()});
      setState(()=> error=null);
    } catch(e){ setState(()=> error=e.toString()); }
  }
  @override Widget build(BuildContext context){
    final cats=drugCategories;
    final filteredDrugs = filterCat==null? drugs: drugs.where((d)=> d.category==filterCat).toList();
    if(selectedDrug!=null && filterCat!=null && selectedDrug!.category!=filterCat){
      // keep selection but show hint
    }
    return ListView(padding: const EdgeInsets.all(16), children:[
      // Patient card
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF7C3AED).withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.child_care_rounded, color: Color(0xFF7C3AED), size:18)),
          const SizedBox(width:10),
          Text('Patient', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green.shade100)), child: Row(children:[Icon(Icons.verified_user_rounded, size:12, color: Colors.green.shade700), const SizedBox(width:4), Text('OFFLINE dosing', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, color: Colors.green.shade700, letterSpacing:0.5))])),
        ]),
        const SizedBox(height:14),
        Form(key: _formKey, child: Row(children:[
          Expanded(child: TextFormField(controller: weightCtrl, decoration: const InputDecoration(labelText:'Weight (kg)', hintText:'16', prefixIcon: Icon(Icons.monitor_weight_rounded, size:18)), keyboardType: const TextInputType.numberWithOptions(decimal:true), validator:(v){ final n=double.tryParse(v??''); if(n==null) return 'Required'; if(n<0.5||n>120) return '0.5–120 kg'; return null; }, onChanged:(_)=> setState(()=> result=null))),
          const SizedBox(width:12),
          Expanded(child: TextFormField(controller: ageCtrl, decoration: const InputDecoration(labelText:'Age (months)', hintText:'48', prefixIcon: Icon(Icons.cake_rounded, size:18)), keyboardType: TextInputType.number, validator:(v){ if(v==null||v.isEmpty) return null; final n=int.tryParse(v); if(n==null) return 'Number'; if(n<0||n>216) return '0–216'; return null; }, onChanged:(_)=> setState(()=> result=null))),
        ])),
        const SizedBox(height:8),
        Wrap(spacing:6, runSpacing:6, children:[3,5,10,15,20,25].map((w)=> ActionChip(
          label: Text('${w}kg', style: const TextStyle(fontSize:11, fontWeight: FontWeight.w700)),
          avatar: Icon(Icons.monitor_weight_outlined, size:12, color: Colors.grey.shade700),
          onPressed: (){ weightCtrl.text=w.toString(); final age = w<1? 0: w<10? (w*6).round(): w<20? ( (w-8)/2*12).round(): 96; ageCtrl.text=age.toString(); setState(()=> result=null); },
        )).toList()),
        const SizedBox(height:4),
        Text('Tap a preset to fill weight + estimated age (editable)', style: TextStyle(fontSize:10, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
        const SizedBox(height:12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
          ChoiceChip(label: const Text('All'), selected: filterCat==null, onSelected:(_)=>setState(()=> filterCat=null)),
          const SizedBox(width:8),
          ...cats.map((c)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(
            label: Text(c.label, style: const TextStyle(fontSize:11, fontWeight: FontWeight.w700)),
            selected: filterCat==c.id,
            avatar: Icon(_catIcon(c.id), size:14, color: filterCat==c.id? Theme.of(context).colorScheme.primary: Colors.grey.shade600),
            onSelected:(_)=>setState(()=> filterCat= filterCat==c.id? null: c.id)
          ))),
        ])),
        if(filterCat!=null) Padding(padding: const EdgeInsets.only(top:8), child: Text('${filteredDrugs.length} drugs in ${cats.firstWhere((c)=>c.id==filterCat).label}', style: TextStyle(fontSize:11, color: Colors.grey.shade600, fontWeight: FontWeight.w600))),
      ]))),
      const SizedBox(height:12),
      // Drug card
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF059669).withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.medication_rounded, color: Color(0xFF059669), size:18)),
          const SizedBox(width:10),
          Text('Drug & Regimen', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Text('${filteredDrugs.length} available', style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height:12),
        // searchable dropdown mimic
        DropdownButtonFormField<Drug>(
          value: filteredDrugs.contains(selectedDrug)? selectedDrug: filteredDrugs.isNotEmpty? filteredDrugs.first: selectedDrug,
          isExpanded:true,
          decoration: const InputDecoration(labelText:'Select drug', prefixIcon: Icon(Icons.search_rounded, size:18)),
          items: filteredDrugs.map((d)=> DropdownMenuItem(value:d, child: Row(children:[
            Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:3), decoration: BoxDecoration(color: _drugCatColor(d.category).withOpacity(0.12), borderRadius: BorderRadius.circular(6)), child: Text(d.category.toString().split('.').last.toUpperCase(), style: TextStyle(fontSize:8, fontWeight: FontWeight.w800, color: _drugCatColor(d.category)))) ,
            const SizedBox(width:8),
            Expanded(child: Text(d.genericName, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700))),
          ]))).toList(),
          onChanged:(v)=> setState((){
            selectedDrug=v;
            selectedRegimen=v!.dosing.regimens.first.id;
            selectedForm=v.formulations.first.id;
            result=null;
            error=null;
          })
        ),
        if(selectedDrug!=null) ...[
          const SizedBox(height:14),
          Text('Regimen', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize:11, letterSpacing:0.8)),
          const SizedBox(height:6),
          ...selectedDrug!.dosing.regimens.map((r)=> Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(
            color: selectedRegimen==r.id? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45): Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selectedRegimen==r.id? Theme.of(context).colorScheme.primary.withOpacity(0.3): Theme.of(context).dividerColor),
          ), child: RadioListTile<String>(
            title: Text(r.label, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700)),
            subtitle: Text('${r.mgPerKg} mg/kg • ${r.perDay}×/day${r.note!=null?' • ${r.note}':''}', style: const TextStyle(fontSize:11, color: Colors.grey)),
            value:r.id, groupValue:selectedRegimen, onChanged:(v)=> setState(()=> selectedRegimen=v), activeColor: Theme.of(context).colorScheme.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), dense:true,
          ))),
          const SizedBox(height:6),
          Text('Formulation', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize:11, letterSpacing:0.8)),
          const SizedBox(height:6),
          ...selectedDrug!.formulations.map((f)=> Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(
            color: selectedForm==f.id? const Color(0xFF059669).withOpacity(0.08): Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selectedForm==f.id? const Color(0xFF059669).withOpacity(0.25): Theme.of(context).dividerColor),
          ), child: RadioListTile<String>(
            title: Text(f.label, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Text('${f.route} • ${f.strengthMg} mg / ${f.perUnit} • ${f.device}', style: const TextStyle(fontSize:11, color: Colors.grey)),
              if(f.note!=null) Padding(padding: const EdgeInsets.only(top:2), child: Text(f.note!, style: TextStyle(fontSize:10, color: Colors.orange.shade700, fontWeight: FontWeight.w600))),
            ]),
            value:f.id, groupValue:selectedForm, onChanged:(v)=> setState(()=> selectedForm=v), activeColor: const Color(0xFF059669), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), dense:true,
          ))),
          // Indications + cautions
          const SizedBox(height:8),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50.withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade100)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Row(children:[Icon(Icons.info_rounded, size:14, color: Colors.blue.shade700), const SizedBox(width:6), Text('Indications', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.blue.shade800))]),
            const SizedBox(height:6),
            Wrap(spacing:6, runSpacing:6, children: selectedDrug!.indications.map((e)=> Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(e, style: TextStyle(fontSize:11, color: Colors.blue.shade800, fontWeight: FontWeight.w600)))).toList()),
            if(selectedDrug!.cautions.isNotEmpty) ...[
              const SizedBox(height:10),
              Row(children:[Icon(Icons.warning_amber_rounded, size:14, color: Colors.orange.shade700), const SizedBox(width:6), Text('Cautions', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.orange.shade800))]),
              const SizedBox(height:4),
              ...selectedDrug!.cautions.take(2).map((c)=> Padding(padding: const EdgeInsets.only(bottom:3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('• ', style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.w800)), Expanded(child: Text(c, style: TextStyle(fontSize:11, color: Colors.orange.shade900, height:1.35)))]))),
            ],
          ])),
        ],
        const SizedBox(height:14),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _compute, icon: const Icon(Icons.calculate_rounded), label: const Text('Calculate dose'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)))),
        if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)), child: Row(children:[Icon(Icons.error_rounded, color: Colors.red.shade700, size:18), const SizedBox(width:8), Expanded(child: Text(error!, style: TextStyle(color: Colors.red.shade800, fontSize:12, fontWeight: FontWeight.w600)))]))),
      ]))),
      if(result!=null) ...[
        const SizedBox(height:12),
        _DoseResultCard(result: result!),
        const SizedBox(height:12),
        Row(children:[
          Expanded(child: OutlinedButton.icon(onPressed: ()=> _showCompare(), icon: const Icon(Icons.compare_rounded, size:18), label: const Text('Compare formulations'))),
          const SizedBox(width:10),
          Expanded(child: OutlinedButton.icon(onPressed: (){
            final w=double.tryParse(weightCtrl.text)??0;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Dose copied: ${result!.computed['doseMg']} mg = ${result!.computed['displayAmount']} • ${w}kg'))); 
          }, icon: const Icon(Icons.copy_rounded, size:18), label: const Text('Copy'))),
        ]),
      ],
      const SizedBox(height:16),
      ResusCard(weightKg: double.tryParse(weightCtrl.text) ?? 0, ageYears: (int.tryParse(ageCtrl.text)??0)/12),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Text('Recent doses', style: Theme.of(context).textTheme.titleSmall), const Spacer(), TextButton(onPressed:()=> DefaultTabController.of(context), child: const Text(''))]),
        const SizedBox(height:8),
        Consumer<AppStore>(builder: (ctx, store, _)=> store.doseLog.isEmpty? Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[Icon(Icons.medication_outlined, color: Colors.grey.shade400), const SizedBox(width:10), const Text('No doses logged yet', style: TextStyle(color: Colors.grey, fontSize:12))])): Column(children: store.doseLog.take(5).map((e)=> Container(margin: const EdgeInsets.only(bottom:8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF7C3AED).withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.medication_rounded, size:16, color: Color(0xFF7C3AED))),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(e['drugName']??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700)), Text('${e['doseMg']} mg • ${e['volumeMl']!=null?'${e['volumeMl']} mL • ':''}${e['formulation']??''}', style: const TextStyle(fontSize:11, color: Colors.grey))])),
          Text(_fmtTime(e['createdAt']), style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
        ]))).toList())),
        if(context.watch<AppStore>().doseLog.isNotEmpty) Align(alignment: Alignment.centerRight, child: TextButton(onPressed:(){ context.read<AppStore>().clearDoseLog(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dose log cleared'))); }, child: const Text('Clear'))),
      ]))),
    ]);
  }
  void _showCompare(){
    final w=double.tryParse(weightCtrl.text)??16; final age=int.tryParse(ageCtrl.text);
    showModalBottomSheet(context: context, isScrollControlled:true, backgroundColor: Colors.transparent, builder: (_)=> DraggableScrollableSheet(expand:false, initialChildSize:0.7, maxChildSize:0.92, builder: (ctx, sc)=> Container(decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))), child: ListView(controller: sc, padding: const EdgeInsets.all(16), children:[
      Center(child: Container(width:40,height:4,decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(20)))),
      const SizedBox(height:12),
      Text('Compare formulations — ${selectedDrug!.genericName}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text('Weight ${w}kg • All doses recalculated per formulation', style: TextStyle(fontSize:11, color: Colors.grey.shade600)),
      const SizedBox(height:12),
      ...selectedDrug!.formulations.map((f){
        final r=computeDose(drugId:selectedDrug!.id, formulationId:f.id, regimenId:selectedRegimen!, weightKg:w, ageMonths:age);
        final isSel = f.id==selectedForm;
        return Container(margin: const EdgeInsets.only(bottom:10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: isSel? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5): Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isSel? Theme.of(context).colorScheme.primary.withOpacity(0.3): Theme.of(context).dividerColor)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[
            Expanded(child: Text(f.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize:13))),
            if(isSel) Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(20)), child: const Text('SELECTED', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing:0.6))),
          ]),
          Text('Route: ${f.route} • ${f.device}', style: const TextStyle(fontSize:11, color: Colors.grey)),
          const SizedBox(height:8),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(10)), child: Row(children:[
            Icon(r.ok? Icons.check_circle_rounded: Icons.error_rounded, size:16, color: r.ok? Colors.green.shade600: Colors.red.shade600),
            const SizedBox(width:8),
            Expanded(child: Text(r.ok? '${r.computed['doseMg']} mg = ${r.computed['displayAmount']}' : r.error??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700))),
          ])),
          if(r.warnings.isNotEmpty) Padding(padding: const EdgeInsets.only(top:6), child: Text(r.warnings.first, style: TextStyle(fontSize:10, color: Colors.orange.shade700, fontWeight: FontWeight.w600))),
          const SizedBox(height:8),
          SizedBox(width: double.infinity, child: FilledButton.tonal(onPressed:(){ setState(()=> selectedForm=f.id); Navigator.pop(context); _compute(); }, child: Text(isSel? 'Selected': 'Use this formulation'))),
        ]));
      }),
    ]))));
  }
  String _fmtTime(dynamic iso){
    try{ final d=DateTime.parse(iso.toString()); return "${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}"; }catch(_){ return ''; }
  }
  IconData _catIcon(DrugCategoryId id){
    switch(id){
      case DrugCategoryId.analgesic: return Icons.medication_rounded;
      case DrugCategoryId.antibiotic: return Icons.shield_rounded;
      case DrugCategoryId.antiemetic: return Icons.sick_rounded;
      case DrugCategoryId.respiratory: return Icons.air_rounded;
      case DrugCategoryId.steroid: return Icons.bolt_rounded;
      case DrugCategoryId.antihistamine: return Icons.spa_rounded;
      case DrugCategoryId.emergency: return Icons.sos_rounded;
      case DrugCategoryId.gi: return Icons.monitor_heart_rounded;
    }
  }
  Color _drugCatColor(DrugCategoryId id){
    switch(id){
      case DrugCategoryId.analgesic: return const Color(0xFF059669);
      case DrugCategoryId.antibiotic: return const Color(0xFF0EA5E9);
      case DrugCategoryId.antiemetic: return const Color(0xFF7C3AED);
      case DrugCategoryId.respiratory: return const Color(0xFF0891B2);
      case DrugCategoryId.steroid: return const Color(0xFFEA580C);
      case DrugCategoryId.antihistamine: return const Color(0xFFDB2777);
      case DrugCategoryId.emergency: return const Color(0xFFEF4444);
      case DrugCategoryId.gi: return const Color(0xFF65A30D);
    }
  }
}

class _DoseResultCard extends StatelessWidget {
  final DoseResult result;
  const _DoseResultCard({required this.result});
  @override Widget build(BuildContext context){
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[const Color(0xFF059669).withOpacity(0.12), const Color(0xFF0D9488).withOpacity(0.08)]),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF059669).withOpacity(0.18)),
    ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: const Color(0xFF059669), borderRadius: BorderRadius.circular(20)), child: Row(children:[const Icon(Icons.verified_rounded, size:12, color: Colors.white), const SizedBox(width:4), Text(result.warnings.isEmpty? 'READY': 'REVIEW WARNINGS', style: const TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.6, color: Colors.white))])),
        const Spacer(),
        Text(result.computed['ageDisplay']??'', style: const TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height:10),
      Text('${result.drug['genericName']}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text(result.formulation['label'], style: TextStyle(fontSize:11, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
      const SizedBox(height:12),
      Row(children:[
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(gradient: const LinearGradient(colors:[Color(0xFF059669), Color(0xFF0D9488)]), borderRadius: BorderRadius.circular(14), boxShadow:[BoxShadow(color: const Color(0xFF059669).withOpacity(0.25), blurRadius: 10, offset: const Offset(0,4))]), child: Column(children:[Text('${result.computed['doseMg']}', style: const TextStyle(color: Colors.white, fontSize:22, fontWeight: FontWeight.w800, height:1)), const Text('mg', style: TextStyle(color: Colors.white70, fontSize:11, fontWeight: FontWeight.w700))])),
        const SizedBox(width:14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(result.computed['displayAmount'], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize:18)),
          Text(result.measuringAdvice, style: TextStyle(fontSize:11, color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
          const SizedBox(height:4),
          Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text('${result.computed['doseMgPerKgActual'].toStringAsFixed(2)} mg/kg actual', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, color: Colors.grey.shade700))),
        ])),
      ]),
      const SizedBox(height:14),
      Wrap(spacing:6, runSpacing:6, children: result.safeguards.map((s){
        Color bg, fg; IconData ic;
        if(s.level=='danger'){ bg=Colors.red.shade50; fg=Colors.red.shade700; ic=Icons.dangerous_rounded; }
        else if(s.level=='warn'){ bg=Colors.amber.shade50; fg=Colors.amber.shade800; ic=Icons.warning_rounded; }
        else { bg=Colors.green.shade50; fg=Colors.green.shade700; ic=Icons.check_circle_rounded; }
        return Container(padding: const EdgeInsets.symmetric(horizontal:9, vertical:5), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: fg.withOpacity(0.2))), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(ic, size:12, color: fg), const SizedBox(width:4), Text(s.label, style: TextStyle(fontSize:10.5, fontWeight: FontWeight.w700, color: fg))]));
      }).toList()),
      if(result.warnings.isNotEmpty) ...[
        const SizedBox(height:10),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.warning_amber_rounded, size:14, color: Colors.amber.shade800), const SizedBox(width:6), Text('Safety alerts', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.amber.shade900, letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.warnings.map((w)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('⚠️ ', style: TextStyle(fontSize:11, color: Colors.amber.shade800)), Expanded(child: Text(w, style: TextStyle(fontSize:11.5, color: Colors.amber.shade900, height:1.4, fontWeight: FontWeight.w500)))]))),
        ])),
      ],
      const SizedBox(height:12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(12)), child: Row(children:[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('Daily total', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, letterSpacing:0.6, color: Colors.grey.shade600)), Text('${result.computed['dailyMg']} mg / 24h  (${result.computed['dailyMgPerKg'].toStringAsFixed(1)} mg/kg/day)', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w800))])),
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)), child: Text('${result.computed['perDay']}× / day', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary))),
      ])),
    ]));
  }
}
