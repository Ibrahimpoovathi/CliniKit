import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/types.dart';
import '../../core/logic/engine.dart';
import '../../core/utils/calc_helpers.dart';
import '../../core/store/app_store.dart';

class CalculatorDialog extends StatefulWidget {
  final CalculatorMeta calc;
  const CalculatorDialog({super.key, required this.calc});
  @override State<CalculatorDialog> createState()=> _S();
}
class _S extends State<CalculatorDialog>{
  final Map<String,dynamic> values={};
  final _formKey = GlobalKey<FormState>();
  CalcOutput? result; String? error;
  @override void initState(){ super.initState(); for(final f in widget.calc.fields){ if(f is Map){ if(f['kind']=='select') values[f['id']]= (f['options'] as List).first['value']; else if(f['kind']=='checkbox') values[f['id']]=false; } }}
  void _calc(){
    if(!_formKey.currentState!.validate()) return;
    try{
      final inputs=Map<String,dynamic>.from(values);
      for(final f in widget.calc.fields){
        if(f is Map && f['kind']=='number'){
          final v=inputs[f['id']];
          if(v is String && v.trim().isEmpty) throw CalculationError('Please enter ${f['label']}.');
          if(v is String) inputs[f['id']]= double.tryParse(v) ?? v;
        }
      }
      // field min/max validation
      validateAgainstFields(inputs, widget.calc.id);
      final r=runCalculator(widget.calc.id, inputs);
      setState((){ result=r; error=null; });
      context.read<AppStore>().addHistory({'calculatorId':widget.calc.id,'calculatorName':widget.calc.name,'category':widget.calc.category.toString(),'primaryValue':r.primary['value'],'primaryUnit':r.primary['unit']??'','createdAt':DateTime.now().toIso8601String(), 'inputs': inputs.toString()});
    } on CalculationError catch(e){ setState((){ error=e.message; result=null;});}
    catch(e){ setState((){ error=e.toString();});}
  }
  @override Widget build(BuildContext context){
    return DraggableScrollableSheet(expand:false, initialChildSize:0.92, maxChildSize:0.96, minChildSize:0.6, builder: (ctx, scroll)=> Container(decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))), child: ListView(controller: scroll, padding: const EdgeInsets.all(16), children:[
      // Handle + header
      Center(child: Container(width:40,height:4,decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(20)))),
      const SizedBox(height:12),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)), child: Icon(_catIcon(widget.calc.category), color: Theme.of(context).colorScheme.primary, size:20)),
        const SizedBox(width:12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(widget.calc.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize:16, height:1.2)),
          const SizedBox(height:4),
          Text(widget.calc.description, style: TextStyle(color: Colors.grey.shade600, fontSize:12, height:1.4)),
          const SizedBox(height:6),
          Wrap(spacing:6, children:[
            Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text(widget.calc.category.toString().replaceAll('CalculatorCategoryId.', ''), style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, letterSpacing:0.5, color: Theme.of(context).colorScheme.primary))),
            if(widget.calc.popular) Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(Icons.star_rounded, size:10, color: Colors.amber.shade700), const SizedBox(width:3), Text('POPULAR', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, color: Colors.amber.shade800))])),
          ]),
        ])),
        IconButton(onPressed:()=>Navigator.pop(context), icon: const Icon(Icons.close_rounded), style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest)),
      ]),
      const SizedBox(height:14),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50.withOpacity(0.7), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade100)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Icon(Icons.info_rounded, size:16, color: Colors.blue.shade700), const SizedBox(width:8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('Use case', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.blue.shade800, letterSpacing:0.5)), const SizedBox(height:2), Text(widget.calc.useCase, style: TextStyle(fontSize:11, color: Colors.blue.shade800, height:1.4))])),
      ])),
      const SizedBox(height:16),
      // Fields
      Form(key: _formKey, child: Column(children: widget.calc.fields.map((f){
        if(f is Map){
          if(f['kind']=='number'){
            final label = f['label'] as String; final unit = f['unit'] as String?; final min = f['min'] as num?; final max = f['max'] as num?; final req = f['required']!=false;
            return Padding(padding: const EdgeInsets.only(bottom:12), child: TextFormField(
              decoration: InputDecoration(labelText: unit!=null? '$label ($unit)': label, hintText: f['placeholder']?.toString(), helperText: f['helpText']?.toString(), suffixText: unit),
              keyboardType: const TextInputType.numberWithOptions(decimal:true, signed:false),
              validator: (v){
                if(!req && (v==null||v.trim().isEmpty)) return null;
                if(req && (v==null||v.trim().isEmpty)) return 'Required';
                final n = double.tryParse(v!);
                if(n==null) return 'Enter a number';
                if(min!=null && n < min) return 'Must be ≥ $min';
                if(max!=null && n > max) return 'Must be ≤ $max';
                return null;
              },
              onChanged:(v)=> values[f['id']]=v,
            ));
          } else if(f['kind']=='select'){
            final opts=(f['options'] as List).cast<Map>();
            return Padding(padding: const EdgeInsets.only(bottom:12), child: DropdownButtonFormField<String>(
              value: values[f['id']] as String?,
              decoration: InputDecoration(labelText: f['label'], helperText: f['helpText']?.toString()),
              isExpanded: true,
              items: opts.map((o)=> DropdownMenuItem(value: o['value'].toString(), child: Text(o['label'].toString(), style: const TextStyle(fontSize:13), overflow: TextOverflow.ellipsis))).toList(),
              onChanged:(v)=> setState(()=> values[f['id']]=v),
              validator: (v)=> v==null||v.isEmpty? 'Please select': null,
            ));
          } else if(f['kind']=='checkbox'){
            return Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(12), border: Border.all(color: values[f['id']]==true? Theme.of(context).colorScheme.primary.withOpacity(0.3): Theme.of(context).dividerColor)), child: CheckboxListTile(
              value: values[f['id']]==true,
              title: Text(f['label'].toString(), style: const TextStyle(fontSize:13, fontWeight: FontWeight.w600)),
              subtitle: f['helpText']!=null? Text(f['helpText'].toString(), style: const TextStyle(fontSize:11, color: Colors.grey)): null,
              activeColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onChanged:(v)=> setState(()=> values[f['id']]=v),
              controlAffinity: ListTileControlAffinity.leading,
            ));
          }
        }
        return const SizedBox();
      }).toList())),
      const SizedBox(height:8),
      FilledButton.icon(onPressed: _calc, icon: const Icon(Icons.calculate_rounded), label: const Text('Calculate'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48))),
      if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Icon(Icons.error_rounded, color: Colors.red.shade700, size:18), const SizedBox(width:8), Expanded(child: Text(error!, style: TextStyle(color: Colors.red.shade800, fontSize:12, fontWeight: FontWeight.w600)))]))),
      if(result!=null) ...[
        const SizedBox(height:16),
        _ResultCard(result: result!),
      ],
      const SizedBox(height:16),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6), borderRadius: BorderRadius.circular(12)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Icon(Icons.menu_book_rounded, size:14, color: Colors.grey.shade600), const SizedBox(width:8),
        Expanded(child: Text('Reference: ${widget.calc.reference??'—'}', style: TextStyle(fontSize:11, color: Colors.grey.shade600, height:1.4))),
      ])),
      const SizedBox(height:8),
      Row(children:[
        Icon(Icons.shield_rounded, size:12, color: Colors.amber.shade700), const SizedBox(width:6),
        const Expanded(child: Text('Verify against local protocols. Not a substitute for clinical judgment.', style: TextStyle(fontSize:10, color: Colors.grey, fontWeight: FontWeight.w500))),
      ]),
      const SizedBox(height:24),
    ])));
  }
  IconData _catIcon(CalculatorCategoryId id){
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

class _ResultCard extends StatelessWidget {
  final CalcOutput result;
  const _ResultCard({required this.result});
  @override Widget build(BuildContext context){
    final sevColor = _sevColor(result.primary['severity'], context);
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[Theme.of(context).colorScheme.primaryContainer.withOpacity(0.55), Theme.of(context).colorScheme.primaryContainer.withOpacity(0.25)]),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.15)),
    ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: sevColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(_sevIcon(result.primary['severity']), size:12, color: sevColor), const SizedBox(width:4), Text(_sevLabel(result.primary['severity']), style: TextStyle(fontSize:10, fontWeight: FontWeight.w800, letterSpacing:0.6, color: sevColor))])),
        const Spacer(),
        Icon(Icons.verified_rounded, size:14, color: Theme.of(context).colorScheme.primary.withOpacity(0.7)),
      ]),
      const SizedBox(height:10),
      Text(result.primary['label'], style: TextStyle(fontSize:11, fontWeight: FontWeight.w700, letterSpacing:0.6, color: Colors.grey.shade600)),
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children:[
        Text('${result.primary['value']}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing:-1, height:1)),
        const SizedBox(width:6),
        Text(result.primary['unit']??'', style: TextStyle(fontSize:14, fontWeight: FontWeight.w700, color: Colors.grey.shade700)),
      ]),
      const SizedBox(height:8),
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(12)), child: Text(result.interpretation, style: const TextStyle(fontSize:12.5, height:1.5, fontWeight: FontWeight.w500))),
      if(result.formula.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:7), decoration: BoxDecoration(color: Colors.black.withOpacity(0.04), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(Icons.functions_rounded, size:12, color: Colors.grey.shade600), const SizedBox(width:6), Flexible(child: Text('Formula: ${result.formula}', style: TextStyle(fontSize:11, color: Colors.grey.shade700, fontWeight: FontWeight.w600)))]))),
      if(result.secondary.isNotEmpty) ...[
        const SizedBox(height:14),
        Text('Details', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize:11, letterSpacing:0.6)),
        const SizedBox(height:6),
        ...result.secondary.map((s)=> Container(margin: const EdgeInsets.only(bottom:6), padding: const EdgeInsets.symmetric(horizontal:12, vertical:9), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text(s['label'], style: TextStyle(fontSize:11, color: Colors.grey.shade600, fontWeight: FontWeight.w600)), Text('${s['value']} ${s['unit']??''}', style: const TextStyle(fontSize:11, fontWeight: FontWeight.w800))]))),
      ],
      if(result.bands!=null) ...[
        const SizedBox(height:14),
        Text('Interpretation bands', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize:11, letterSpacing:0.6)),
        const SizedBox(height:8),
        ...result.bands!.map((b){
          final active = b.active;
          final bc = _sevColor(b.severity, context);
          return Container(margin: const EdgeInsets.only(bottom:6), padding: const EdgeInsets.symmetric(horizontal:12, vertical:10), decoration: BoxDecoration(color: active? bc.withOpacity(0.12): Theme.of(context).cardTheme.color, border: Border.all(color: active? bc.withOpacity(0.35): Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[
            Row(children:[if(active) Icon(Icons.check_circle_rounded, size:14, color: bc), if(active) const SizedBox(width:6), Text(b.label, style: TextStyle(fontWeight: active? FontWeight.w800: FontWeight.w600, fontSize:11.5, color: active? bc: Colors.grey.shade800))]),
            Text(b.range, style: TextStyle(fontSize:10.5, color: active? bc.withOpacity(0.85): Colors.grey.shade600, fontWeight: FontWeight.w600)),
          ]));
        }),
      ],
      if(result.notes.isNotEmpty) ...[
        const SizedBox(height:14),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade100)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.lightbulb_rounded, size:14, color: Colors.amber.shade700), const SizedBox(width:6), Text('Clinical notes', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.amber.shade800, letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.notes.map((n)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('• ', style: TextStyle(color: Colors.amber.shade700, fontWeight: FontWeight.w800)), Expanded(child: Text(n, style: TextStyle(fontSize:11.5, color: Colors.amber.shade900, height:1.4)))]))),
        ])),
      ],
      if(result.followUp!=null && result.followUp!.isNotEmpty) ...[
        const SizedBox(height:10),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade100)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.task_alt_rounded, size:14, color: Colors.green.shade700), const SizedBox(width:6), Text('Follow-up', style: TextStyle(fontSize:11, fontWeight: FontWeight.w800, color: Colors.green.shade800, letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.followUp!.map((f)=> Padding(padding: const EdgeInsets.only(bottom:3), child: Row(children:[Icon(Icons.arrow_right_rounded, size:16, color: Colors.green.shade600), const SizedBox(width:4), Expanded(child: Text(f, style: TextStyle(fontSize:11.5, color: Colors.green.shade900)))]))),
        ])),
      ],
    ]));
  }
  Color _sevColor(dynamic s, BuildContext c){
    if(s==Severity.severe) return Colors.red.shade600;
    if(s==Severity.moderate) return Colors.orange.shade700;
    if(s==Severity.mild) return Colors.amber.shade700;
    if(s==Severity.borderline) return Colors.blue.shade600;
    if(s==Severity.info) return Colors.grey.shade600;
    return Colors.green.shade700;
  }
  IconData _sevIcon(dynamic s){
    if(s==Severity.severe) return Icons.warning_rounded;
    if(s==Severity.moderate) return Icons.error_outline_rounded;
    if(s==Severity.info) return Icons.info_rounded;
    return Icons.check_circle_rounded;
  }
  String _sevLabel(dynamic s){
    if(s==Severity.severe) return 'SEVERE';
    if(s==Severity.moderate) return 'MODERATE';
    if(s==Severity.mild) return 'MILD';
    if(s==Severity.borderline) return 'BORDERLINE';
    if(s==Severity.info) return 'INFO';
    return 'NORMAL';
  }
}
