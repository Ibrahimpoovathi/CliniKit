import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/data/drugs.dart';
import '../../core/logic/dose_engine.dart';
import '../../core/models/types.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';
import 'resus_card.dart';
import 'resus_tape.dart';
import 'interaction_checker.dart';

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
  @override void initState(){ super.initState(); selectedDrug=drugs.first; selectedRegimen=selectedDrug!.dosing.regimens.first.id; selectedForm=_forms.first.id; }
  /// Formulations whose route matches the selected regimen.
  List<DrugFormulation> get _forms {
    final reg=selectedDrug!.dosing.regimens.firstWhere((r)=>r.id==selectedRegimen);
    return selectedDrug!.formulations.where((f)=> regimenAllowsRoute(reg, f.route)).toList();
  }
  void _compute(){
    if(!_formKey.currentState!.validate()) return;
    try{
      final w=double.tryParse(weightCtrl.text); if(w==null) throw Exception('Enter valid weight');
      final age=int.tryParse(ageCtrl.text);
      final r=computeDose(drugId:selectedDrug!.id, formulationId:selectedForm!, regimenId:selectedRegimen!, weightKg:w, ageMonths:age, mgPerKg:customMgPerKg);
      if(!r.ok) { setState((){ error=r.error; result=null; }); return; }
      setState(()=> result=r);
      context.read<AppStore>().addDoseLog({'drugId':r.drug['id'],'drugName':r.drug['genericName'],'formulation':r.formulation['label'],'weightKg':w,'doseMg':r.computed['doseMg'],'volumeMl':r.computed['volumeMl'],'createdAt':DateTime.now().toIso8601String()});
      setState(()=> error=null);
    } catch(e){ setState((){ error=e.toString(); result=null; }); }
  }
  @override Widget build(BuildContext context){
    final cats=drugCategories;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final filteredDrugs = filterCat==null? drugs: drugs.where((d)=> d.category==filterCat).toList();
    if(selectedDrug!=null && filterCat!=null && selectedDrug!.category!=filterCat){
      // keep selection but show hint
    }
    return ListView(padding: const EdgeInsets.all(16), children:[
      // Patient card
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.child_care_rounded, color: cs.primary, size:18)),
          const SizedBox(width:10),
          Text('Patient', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20), border: Border.all(color: isDark ? const Color(0xFF166534) : const Color(0xFF86EFAC))), child: Row(children:[Icon(Icons.verified_user_rounded, size:12, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534)), const SizedBox(width:4), Text('OFFLINE dosing', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534), letterSpacing:0.5))])),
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
          avatar: Icon(Icons.monitor_weight_outlined, size:12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          onPressed: (){ weightCtrl.text=w.toString(); final age = const {3:0,5:2,10:12,15:42,20:60,25:72}[w] ?? 0; ageCtrl.text=age.toString(); setState(()=> result=null); },
        )).toList()),
        const SizedBox(height:4),
        Text('Tap a preset to fill weight + estimated age (editable)', style: TextStyle(fontSize:10, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
        const SizedBox(height:12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
          ChoiceChip(label: const Text('All'), selected: filterCat==null, onSelected:(_)=>setState(()=> filterCat=null)),
          const SizedBox(width:8),
          ...cats.map((c)=> Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(
            label: Text(c.label, style: const TextStyle(fontSize:11, fontWeight: FontWeight.w700)),
            selected: filterCat==c.id,
            avatar: Icon(_catIcon(c.id), size:14, color: filterCat==c.id? cs.primary: Theme.of(context).colorScheme.onSurfaceVariant),
            onSelected:(_)=>setState(()=> filterCat= filterCat==c.id? null: c.id)
          ))),
        ])),
        if(filterCat!=null) Padding(padding: const EdgeInsets.only(top:8), child: Text('${filteredDrugs.length} drugs in ${cats.firstWhere((c)=>c.id==filterCat).label}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
      ]))),
      const SizedBox(height:12),
      // Drug card
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.medication_rounded, color: cs.primary, size:18)),
          const SizedBox(width:10),
          Text('Drug & Regimen', style: Theme.of(context).textTheme.titleSmall),
          const Spacer(),
          Text('${filteredDrugs.length} available', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height:12),
        // searchable dropdown mimic
        DropdownButtonFormField<Drug>(
          value: filteredDrugs.contains(selectedDrug)? selectedDrug: filteredDrugs.isNotEmpty? filteredDrugs.first: selectedDrug,
          isExpanded:true,
          decoration: const InputDecoration(labelText:'Select drug', prefixIcon: Icon(Icons.search_rounded, size:18)),
          items: filteredDrugs.map((d)=> DropdownMenuItem(value:d, child: Row(children:[
            Container(padding: const EdgeInsets.symmetric(horizontal:6, vertical:3), decoration: BoxDecoration(color: drugTintBg(context, d.category.name), borderRadius: BorderRadius.circular(6)), child: Text(d.category.toString().split('.').last.toUpperCase(), style: TextStyle(fontSize:8, fontWeight: FontWeight.w800, color: drugTintColor(context, d.category.name)))),
            const SizedBox(width:8),
            Expanded(child: Text(d.genericName, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700))),
          ]))).toList(),
          onChanged:(v)=> setState((){
            selectedDrug=v;
            selectedRegimen=v!.dosing.regimens.first.id;
            selectedForm=_forms.first.id;
            result=null;
            error=null;
          })
        ),
        if(selectedDrug!=null) ...[
          const SizedBox(height:14),
          Text('Regimen', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize:11, letterSpacing:0.8)),
          const SizedBox(height:6),
          ...selectedDrug!.dosing.regimens.map((r)=> Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(
            color: selectedRegimen==r.id? cs.primaryContainer.withOpacity(0.45): cs.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selectedRegimen==r.id? cs.primary.withOpacity(0.3): Theme.of(context).dividerColor),
          ), child: RadioListTile<String>(
            title: Text(r.label, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700)),
            subtitle: Text('${r.fixedMg!=null ? 'Fixed ${r.fixedMg} mg' : '${r.mgPerKg} mg/kg'} • ${r.perDay}×/day${r.note!=null?' • ${r.note}':''}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            value:r.id, groupValue:selectedRegimen, onChanged:(v)=> setState((){
              selectedRegimen=v; result=null; error=null;
              if(!_forms.any((f)=>f.id==selectedForm)) selectedForm=_forms.first.id;
            }), activeColor: cs.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), dense:true,
          ))),
          const SizedBox(height:6),
          Text('Formulation', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize:11, letterSpacing:0.8)),
          const SizedBox(height:6),
          ..._forms.map((f)=> Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(
            color: selectedForm==f.id? cs.primary.withOpacity(0.08): cs.surfaceContainerHighest.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selectedForm==f.id? cs.primary.withOpacity(0.25): Theme.of(context).dividerColor),
          ), child: RadioListTile<String>(
            title: Text(f.label, style: const TextStyle(fontSize:12.5, fontWeight: FontWeight.w700)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Text('${f.route} • ${f.strengthMg} mg / ${f.perUnit} • ${f.device}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              if(f.note!=null) Padding(padding: const EdgeInsets.only(top:2), child: Text(f.note!, style: TextStyle(fontSize:10, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700, fontWeight: FontWeight.w600))),
            ]),
            value:f.id, groupValue:selectedForm, onChanged:(v)=> setState((){ selectedForm=v; result=null; error=null; }), activeColor: cs.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), dense:true,
          ))),
          // Indications + cautions
          const SizedBox(height:8),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? cs.primary.withOpacity(0.08) : const Color(0xFFEFF6FF).withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? cs.primary.withOpacity(0.15) : const Color(0xFFBFDBFE))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Row(children:[Icon(Icons.info_rounded, size:14, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF2563EB)), const SizedBox(width:6), Text('Indications', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8)))]),
            const SizedBox(height:6),
            Wrap(spacing:6, runSpacing:6, children: selectedDrug!.indications.map((e)=> Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(20)), child: Text(e, style: TextStyle(fontSize:11, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8), fontWeight: FontWeight.w600)))).toList()),
            if(selectedDrug!.cautions.isNotEmpty) ...[
              const SizedBox(height:10),
              Row(children:[Icon(Icons.warning_amber_rounded, size:14, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700), const SizedBox(width:6), Text('Cautions', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade800))]),
              const SizedBox(height:4),
              ...selectedDrug!.cautions.take(2).map((c)=> Padding(padding: const EdgeInsets.only(bottom:3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('• ', style: TextStyle(color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700, fontWeight: FontWeight.w800)), Expanded(child: Text(c, style: TextStyle(fontSize:11, color: isDark ? const Color(0xFFFDE68A) : Colors.orange.shade900, height:1.35)))]))),
            ],
          ])),
        ],
        const SizedBox(height:14),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _compute, icon: const Icon(Icons.calculate_rounded), label: const Text('Calculate dose'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)))),
        if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? cs.error.withOpacity(0.1) : cs.error.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: cs.error.withOpacity(0.2))), child: Row(children:[Icon(Icons.error_rounded, color: cs.error, size:18), const SizedBox(width:8), Expanded(child: Text(error!, style: TextStyle(color: cs.error, fontSize:12, fontWeight: FontWeight.w600)))]))),
      ]))),
      if(result!=null) ...[
        const SizedBox(height:12),
        _DoseResultCard(result: result!),
        const SizedBox(height:12),
        Row(children:[
          Expanded(child: OutlinedButton.icon(onPressed: ()=> _showCompare(), icon: const Icon(Icons.compare_rounded, size:18), label: const Text('Compare formulations'))),
          const SizedBox(width:10),
          Expanded(child: OutlinedButton.icon(onPressed: () async {
            final d=result!;
            final text='${d.drug['genericName']} (${d.formulation['label']}): ${d.computed['doseMg']} mg = ${d.computed['displayAmount']}, ${d.computed['frequencyDisplay']} • ${d.computed['weightKg']} kg';
            await Clipboard.setData(ClipboardData(text: text));
            if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied $text')));
          }, icon: const Icon(Icons.copy_rounded, size:18), label: const Text('Copy'))),
        ]),
      ],
      const SizedBox(height:16),
      ResusCard(weightKg: double.tryParse(weightCtrl.text) ?? 0, ageYears: int.tryParse(ageCtrl.text)==null ? null : int.parse(ageCtrl.text)/12),
      const SizedBox(height:12),
      ResusTape(weightKg: double.tryParse(weightCtrl.text) ?? 0, onSelectWeight: (w){ setState((){ weightCtrl.text=w.toStringAsFixed(w.truncateToDouble()==w?0:1); ageCtrl.clear(); /* the old age belongs to another child */ result=null; error=null; }); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Weight set to ${w.toStringAsFixed(1)} kg via Broselow tape"))); }),
      const InteractionChecker(),
      const SizedBox(height:16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Text('Recent doses', style: Theme.of(context).textTheme.titleSmall), const Spacer(), TextButton(onPressed:()=> DefaultTabController.of(context), child: const Text(''))]),
        const SizedBox(height:8),
        Consumer<AppStore>(builder: (ctx, store, _)=> store.doseLog.isEmpty? Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[Icon(Icons.medication_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant), const SizedBox(width:10), Text('No doses logged yet', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize:12))])): Column(children: store.doseLog.take(5).map((e)=> Container(margin: const EdgeInsets.only(bottom:8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.medication_rounded, size:16, color: cs.primary)),
          const SizedBox(width:10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(e['drugName']??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700)), Text('${e['doseMg']} mg • ${e['volumeMl']!=null?'${e['volumeMl']} mL • ':''}${e['formulation']??''}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant))])),
          Text(_fmtTime(e['createdAt']), style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
        ]))).toList())),
        if(context.watch<AppStore>().doseLog.isNotEmpty) Align(alignment: Alignment.centerRight, child: TextButton(onPressed:(){ context.read<AppStore>().clearDoseLog(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dose log cleared'))); }, child: const Text('Clear'))),
      ]))),
    ]);
  }
  void _showCompare(){
    final w=double.tryParse(weightCtrl.text)??16; final age=int.tryParse(ageCtrl.text);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    showModalBottomSheet(context: context, isScrollControlled:true, backgroundColor: Colors.transparent, builder: (_)=> DraggableScrollableSheet(expand:false, initialChildSize:0.7, maxChildSize:0.92, builder: (ctx, sc)=> Container(decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))), child: ListView(controller: sc, padding: const EdgeInsets.all(16), children:[
      Center(child: Container(width:40,height:4,decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(20)))),
      const SizedBox(height:12),
      Text('Compare formulations — ${selectedDrug!.genericName}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text('Weight ${w}kg • All doses recalculated per formulation', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height:12),
      ..._forms.map((f){
        final r=computeDose(drugId:selectedDrug!.id, formulationId:f.id, regimenId:selectedRegimen!, weightKg:w, ageMonths:age);
        final isSel = f.id==selectedForm;
        return Container(margin: const EdgeInsets.only(bottom:10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: isSel? cs.primaryContainer.withOpacity(0.5): cs.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: isSel? cs.primary.withOpacity(0.3): Theme.of(context).dividerColor)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[
            Expanded(child: Text(f.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize:13))),
            if(isSel) Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(20)), child: Text('SELECTED', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, color: cs.onPrimary, letterSpacing:0.6))),
          ]),
          Text('Route: ${f.route} • ${f.device}', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height:8),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(10)), child: Row(children:[
            Icon(r.ok? Icons.check_circle_rounded: Icons.error_rounded, size:16, color: r.ok? const Color(0xFF22C55E) : cs.error),
            const SizedBox(width:8),
            Expanded(child: Text(r.ok? '${r.computed['doseMg']} mg = ${r.computed['displayAmount']}' : r.error??'', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w700))),
          ])),
          if(r.warnings.isNotEmpty) Padding(padding: const EdgeInsets.only(top:6), child: Text(r.warnings.first, style: TextStyle(fontSize:10, color: isDark ? const Color(0xFFFBBF24) : Colors.orange.shade700, fontWeight: FontWeight.w600))),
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
      case DrugCategoryId.cardio: return Icons.favorite_rounded;
      case DrugCategoryId.anthelmintic: return Icons.bug_report_rounded;
      case DrugCategoryId.antiviral: return Icons.biotech_rounded;
      case DrugCategoryId.supplement: return Icons.health_and_safety_rounded;
    }
  }
}

class _DoseResultCard extends StatelessWidget {
  final DoseResult result;
  const _DoseResultCard({required this.result});
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final sevStyle = result.warnings.isEmpty ? severityFor(context, 'normal') : severityFor(context, 'severe');
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[cs.primary.withOpacity(isDark?0.08:0.12), cs.primary.withOpacity(isDark?0.04:0.08)]),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cs.primary.withOpacity(0.18)),
    ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: sevStyle.chipBg, borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(Icons.verified_rounded, size:12, color: sevStyle.chipText), const SizedBox(width:4), Text(result.warnings.isEmpty? 'READY': 'REVIEW WARNINGS', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.6, color: sevStyle.chipText))])),
        const Spacer(),
        Text(result.computed['ageDisplay']??'', style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height:10),
      Text('${result.drug['genericName']}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text(result.formulation['label'], style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
      const SizedBox(height:12),
      Row(children:[
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(gradient: LinearGradient(colors:[cs.primary, cs.primary.withOpacity(0.8)]), borderRadius: BorderRadius.circular(14), boxShadow:[BoxShadow(color: cs.primary.withOpacity(0.25), blurRadius: 10, offset: const Offset(0,4))]), child: Column(children:[Text('${result.computed['doseMg']}', style: TextStyle(color: cs.onPrimary, fontSize:22, fontWeight: FontWeight.w800, height:1)), Text('mg', style: TextStyle(color: cs.onPrimary.withOpacity(0.7), fontSize:11, fontWeight: FontWeight.w700))])),
        const SizedBox(width:14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(result.computed['displayAmount'], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize:18)),
          Text(result.measuringAdvice, style: TextStyle(fontSize:11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
          const SizedBox(height:4),
          Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)), child: Text('${result.computed['doseMgPerKgActual'].toStringAsFixed(2)} mg/kg actual', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurfaceVariant))),
        ])),
      ]),
      const SizedBox(height:14),
      Wrap(spacing:6, runSpacing:6, children: result.safeguards.map((s){
        final style = severityFor(context, s.level == 'danger' ? 'severe' : s.level == 'warn' ? 'moderate' : 'normal');
        final ic = s.level=='danger'? Icons.dangerous_rounded : s.level=='warn'? Icons.warning_rounded : Icons.check_circle_rounded;
        return Container(padding: const EdgeInsets.symmetric(horizontal:9, vertical:5), decoration: BoxDecoration(color: style.chipBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: style.chipBorder)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(ic, size:12, color: style.chipText), const SizedBox(width:4), Flexible(child: Text(s.label, style: TextStyle(fontSize:10.5, fontWeight: FontWeight.w700, color: style.chipText)))]));
      }).toList()),
      if(result.warnings.isNotEmpty) ...[
        const SizedBox(height:10),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? const Color(0xFF92400E) : const Color(0xFFFCD34D))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.warning_amber_rounded, size:14, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E)), const SizedBox(width:6), Text('Safety alerts', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F), letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.warnings.map((w)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('⚠️ ', style: TextStyle(fontSize:11, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E))), Expanded(child: Text(w, style: TextStyle(fontSize:11.5, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F), height:1.4, fontWeight: FontWeight.w500)))]))),
        ])),
      ],
      const SizedBox(height:12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(12)), child: Row(children:[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('Daily total', style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, letterSpacing:0.6, color: Theme.of(context).colorScheme.onSurfaceVariant)), Text('${result.computed['dailyMg']} mg / 24h  (${result.computed['dailyMgPerKg'].toStringAsFixed(1)} mg/kg/day)', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w800))])),
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(20)), child: Text('${result.computed['perDay']}× / day', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: cs.primary))),
      ])),
    ]));
  }
}
