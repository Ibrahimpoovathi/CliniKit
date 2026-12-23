import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/types.dart';
import '../../core/logic/engine.dart';
import '../../core/utils/calc_helpers.dart';
import '../../core/store/app_store.dart';
import '../../core/theme.dart';

/// Opens a calculator from anywhere: the browser, favourites, recents or search.
void openCalculator(BuildContext context, String id){
  final calc=getCalculator(id);
  if(calc==null) return;
  showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_)=> CalculatorDialog(calc: calc));
}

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
          if(v is String && v.trim().isEmpty) inputs.remove(f['id']); // validateAgainstFields reports it if required
          else if(v is String) inputs[f['id']]= double.tryParse(v) ?? v;
        }
      }
      validateAgainstFields(inputs, widget.calc.id);
      final r=runCalculator(widget.calc.id, inputs);
      setState((){ result=r; error=null; });
      context.read<AppStore>().addHistory({'calculatorId':widget.calc.id,'calculatorName':widget.calc.name,'category':widget.calc.category.toString(),'primaryValue':r.primary['value'],'primaryUnit':r.primary['unit']??'','createdAt':DateTime.now().toIso8601String(), 'inputs': inputs.toString()});
    } on CalculationError catch(e){ setState((){ error=e.message; result=null;});}
    catch(e){ setState((){ error=e.toString(); result=null; });}
  }
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return DraggableScrollableSheet(expand:false, initialChildSize:0.92, maxChildSize:0.96, minChildSize:0.6, builder: (ctx, scroll)=> Container(decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))), child: ListView(controller: scroll, padding: const EdgeInsets.all(16), children:[
      Center(child: Container(width:40,height:4,decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(20)))),
      const SizedBox(height:12),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)), child: Icon(_catIcon(widget.calc.category), color: cs.primary, size:20)),
        const SizedBox(width:12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(widget.calc.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize:16, height:1.2)),
          const SizedBox(height:4),
          Text(widget.calc.description, style: TextStyle(color: cs.onSurfaceVariant, fontSize:12, height:1.4)),
          const SizedBox(height:6),
          Wrap(spacing:6, children:[
            Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text(widget.calc.category.toString().replaceAll('CalculatorCategoryId.', ''), style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, letterSpacing:0.5, color: cs.primary))),
            if(widget.calc.popular) Container(padding: const EdgeInsets.symmetric(horizontal:7, vertical:3), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(Icons.star_rounded, size:10, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E)), const SizedBox(width:3), Text('POPULAR', style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F)))])),
          ]),
        ])),
        IconButton(onPressed:()=>Navigator.pop(context), icon: const Icon(Icons.close_rounded), style: IconButton.styleFrom(backgroundColor: cs.surfaceContainerHighest)),
      ]),
      const SizedBox(height:14),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? cs.primary.withOpacity(0.08) : const Color(0xFFEFF6FF).withOpacity(0.7), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? cs.primary.withOpacity(0.15) : const Color(0xFFBFDBFE))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Icon(Icons.info_rounded, size:16, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF2563EB)), const SizedBox(width:8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('Use case', style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8), letterSpacing:0.5)), const SizedBox(height:2), Text(widget.calc.useCase, style: TextStyle(fontSize:12, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8), height:1.4))])),
      ])),
      const SizedBox(height:16),
      Form(key: _formKey, child: Column(children: widget.calc.fields.map((f){
        if(f is Map){
          if(f['kind']=='number'){
            final label = f['label'] as String; final unit = f['unit'] as String?; final min = f['min'] as num?; final max = f['max'] as num?; final req = f['required']!=false;
            return Padding(padding: const EdgeInsets.only(bottom:12), child: TextFormField(
              decoration: InputDecoration(labelText: unit!=null? '$label ($unit)': label, hintText: f['placeholder']?.toString(), helperMaxLines: 4, helperText: f['helpText']?.toString(), suffixText: unit),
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
              // A shown result must always match the inputs on screen.
              onChanged:(v){ values[f['id']]=v; if(result!=null) setState(()=> result=null); },
            ));
          } else if(f['kind']=='select'){
            final opts=(f['options'] as List).cast<Map>();
            return Padding(padding: const EdgeInsets.only(bottom:12), child: DropdownButtonFormField<String>(
              value: values[f['id']] as String?,
              decoration: InputDecoration(labelText: f['label'], helperMaxLines: 4, helperText: f['helpText']?.toString()),
              isExpanded: true,
              items: opts.map((o)=> DropdownMenuItem(value: o['value'].toString(), child: Text(o['label'].toString(), style: const TextStyle(fontSize:13), overflow: TextOverflow.ellipsis))).toList(),
              onChanged:(v)=> setState((){ values[f['id']]=v; result=null; }),
              validator: (v)=> v==null||v.isEmpty? 'Please select': null,
            ));
          } else if(f['kind']=='checkbox'){
            return Container(margin: const EdgeInsets.only(bottom:8), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: values[f['id']]==true? cs.primary.withOpacity(0.3): Theme.of(context).dividerColor)), child: CheckboxListTile(
              value: values[f['id']]==true,
              title: Text(f['label'].toString(), style: const TextStyle(fontSize:13, fontWeight: FontWeight.w600)),
              subtitle: f['helpText']!=null? Text(f['helpText'].toString(), style: TextStyle(fontSize:12, color: cs.onSurfaceVariant)): null,
              activeColor: cs.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onChanged:(v)=> setState((){ values[f['id']]=v; result=null; }),
              controlAffinity: ListTileControlAffinity.leading,
            ));
          }
        }
        return const SizedBox();
      }).toList())),
      const SizedBox(height:8),
      FilledButton.icon(onPressed: _calc, icon: const Icon(Icons.calculate_rounded), label: const Text('Calculate'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48))),
      if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? cs.error.withOpacity(0.1) : cs.error.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: cs.error.withOpacity(0.2))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Icon(Icons.error_rounded, color: cs.error, size:18), const SizedBox(width:8), Expanded(child: Text(error!, style: TextStyle(color: cs.error, fontSize:12, fontWeight: FontWeight.w600)))]))),
      if(result!=null) ...[
        const SizedBox(height:16),
        _ResultCard(result: result!),
      ],
      const SizedBox(height:16),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.6), borderRadius: BorderRadius.circular(12)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Icon(Icons.menu_book_rounded, size:14, color: cs.onSurfaceVariant), const SizedBox(width:8),
        Expanded(child: Text('Reference: ${widget.calc.reference??'—'}', style: TextStyle(fontSize:12, color: cs.onSurfaceVariant, height:1.4))),
      ])),
      const SizedBox(height:8),
      Row(children:[
        Icon(Icons.shield_rounded, size:12, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706)), const SizedBox(width:6),
        Expanded(child: Text('Verify against local protocols. Not a substitute for clinical judgment.', style: TextStyle(fontSize:12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w500))),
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
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final sevStyle = severityFor(context, _sevKey(result.primary is Map ? result.primary['severity'] : null));
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[cs.primaryContainer.withOpacity(0.55), cs.primaryContainer.withOpacity(0.25)]),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cs.primary.withOpacity(0.15)),
    ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Row(children:[
        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(color: sevStyle.chipBg, borderRadius: BorderRadius.circular(20)), child: Row(children:[Icon(_sevIcon(result.primary['severity']), size:12, color: sevStyle.chipText), const SizedBox(width:4), Text(_sevLabel(result.primary['severity']), style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, letterSpacing:0.6, color: sevStyle.chipText))])),
        const Spacer(),
        Icon(Icons.verified_rounded, size:14, color: cs.primary.withOpacity(0.7)),
      ]),
      const SizedBox(height:10),
      Text(result.primary['label'], style: TextStyle(fontSize:12, fontWeight: FontWeight.w700, letterSpacing:0.6, color: cs.onSurfaceVariant)),
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children:[
        // Word-style results ("Bishop ≥ …", vital ranges) wrap instead of running off a phone screen.
        Flexible(child: Text('${result.primary['value']}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: '${result.primary['value']}'.length>12?-0.3:-1, height:1.1, fontSize: '${result.primary['value']}'.length>12?20:null))),
        const SizedBox(width:6),
        Text(result.primary['unit']??'', style: TextStyle(fontSize:14, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
      ]),
      const SizedBox(height:8),
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(12)), child: Text(result.interpretation, style: const TextStyle(fontSize:12.5, height:1.5, fontWeight: FontWeight.w500))),
      if(result.formula.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:7), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(Icons.functions_rounded, size:12, color: cs.onSurfaceVariant), const SizedBox(width:6), Flexible(child: Text('Formula: ${result.formula}', style: TextStyle(fontSize:12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)))]))),
      if(result.secondary.isNotEmpty) ...[
        const SizedBox(height:14),
        Text('Details', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize:12, letterSpacing:0.6)),
        const SizedBox(height:6),
        ...result.secondary.map((s)=> Container(margin: const EdgeInsets.only(bottom:6), padding: const EdgeInsets.symmetric(horizontal:12, vertical:9), decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children:[Flexible(flex:2, child: Text(s['label'], style: TextStyle(fontSize:12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600))), const SizedBox(width:10), Flexible(flex:3, child: Text('${s['value']} ${s['unit']??''}', textAlign: TextAlign.right, style: const TextStyle(fontSize:12, fontWeight: FontWeight.w800)))]))),
      ],
      if(result.bands!=null) ...[
        const SizedBox(height:14),
        Text('Interpretation bands', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize:12, letterSpacing:0.6)),
        const SizedBox(height:8),
        ...result.bands!.map((b){
          final active = b.active;
          final bc = _sevColor(b.severity, context);
          final bStyle = severityFor(context, b.severity.name);
          return Container(margin: const EdgeInsets.only(bottom:6), padding: const EdgeInsets.symmetric(horizontal:12, vertical:10), decoration: BoxDecoration(color: active? bStyle.chipBg: cs.surface, border: Border.all(color: active? bStyle.border: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[
            Flexible(flex:3, child: Row(mainAxisSize: MainAxisSize.min, children:[if(active) Icon(Icons.check_circle_rounded, size:14, color: bc), if(active) const SizedBox(width:6), Flexible(child: Text(b.label, style: TextStyle(fontWeight: active? FontWeight.w800: FontWeight.w600, fontSize:12, color: active? bc: cs.onSurface)))])),
            const SizedBox(width:10),
            Flexible(flex:2, child: Text(b.range, textAlign: TextAlign.right, style: TextStyle(fontSize:12, color: active? bc.withOpacity(0.85): cs.onSurfaceVariant, fontWeight: FontWeight.w600))),
          ]));
        }),
      ],
      if(result.notes.isNotEmpty) ...[
        const SizedBox(height:14),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? const Color(0xFF92400E) : const Color(0xFFFCD34D))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.lightbulb_rounded, size:14, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E)), const SizedBox(width:6), Text('Clinical notes', style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F), letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.notes.map((n)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('• ', style: TextStyle(color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E), fontWeight: FontWeight.w800)), Expanded(child: Text(n, style: TextStyle(fontSize:12, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F), height:1.4)))]))),
        ])),
      ],
      if(result.followUp!=null && result.followUp!.isNotEmpty) ...[
        const SizedBox(height:10),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? const Color(0xFF052E16) : const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? const Color(0xFF166534) : const Color(0xFF86EFAC))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Icon(Icons.task_alt_rounded, size:14, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534)), const SizedBox(width:6), Text('Follow-up', style: TextStyle(fontSize:12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFBBF7D0) : const Color(0xFF14532D), letterSpacing:0.5))]),
          const SizedBox(height:6),
          ...result.followUp!.map((f){
            final fColor = isDark ? const Color(0xFF86EFAC) : const Color(0xFF16A34A);
            final fTextStyle = TextStyle(fontSize:12, color: isDark ? const Color(0xFFBBF7D0) : const Color(0xFF14532D));
            return Padding(padding: const EdgeInsets.only(bottom:3), child: Row(children:[Icon(Icons.arrow_right_rounded, size:16, color: fColor), const SizedBox(width:4), Expanded(child: Text(f, style: fTextStyle))]));
          }),
        ])),
      ],
    ]));
  }
  String _sevKey(dynamic s){
    if(s is Severity) return s.name;
    if(s is String && s.isNotEmpty) return s.toLowerCase();
    return 'info';
  }
  Color _sevColor(dynamic s, BuildContext c){
    final cs = Theme.of(c).colorScheme;
    if(s==Severity.severe) return cs.error;
    if(s==Severity.moderate) return const Color(0xFFEA580C);
    if(s==Severity.mild) return const Color(0xFFD97706);
    if(s==Severity.borderline) return const Color(0xFF2563EB);
    if(s==Severity.info) return cs.onSurfaceVariant;
    return const Color(0xFF16A34A);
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
