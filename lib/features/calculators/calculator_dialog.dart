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
  CalcOutput? result; String? error;
  @override void initState(){ super.initState(); for(final f in widget.calc.fields){ if(f is Map){ if(f['kind']=='select') values[f['id']]= (f['options'] as List).first['value']; else if(f['kind']=='checkbox') values[f['id']]=false; } else if(f is SelectField){ values[f.id]=f.options.first.value; } else if(f is CheckboxField){ values[f.id]=false; } } }
  void _calc(){
    try{
      final inputs=Map<String,dynamic>.from(values);
      // convert text fields to numbers where needed
      for(final f in widget.calc.fields){
        if(f is Map && f['kind']=='number'){
          final v=inputs[f['id']];
          if(v is String && v.isEmpty) throw CalculationError('Please enter ${f['label']}.');
          if(v is String) inputs[f['id']]= double.tryParse(v) ?? v;
        }
      }
      final r=runCalculator(widget.calc.id, inputs);
      setState((){ result=r; error=null; });
      // save history
      context.read<AppStore>().addHistory({'calculatorId':widget.calc.id,'calculatorName':widget.calc.name,'category':widget.calc.category.toString(),'primaryValue':r.primary['value'],'primaryUnit':r.primary['unit']??'','createdAt':DateTime.now().toIso8601String()});
    } on CalculationError catch(e){ setState((){ error=e.message; result=null;});}
    catch(e){ setState((){ error=e.toString();});}
  }
  @override Widget build(BuildContext context){
    return DraggableScrollableSheet(expand:false, initialChildSize:0.92, builder: (ctx, scroll)=> Container(decoration: BoxDecoration(color: Theme.of(context).canvasColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))), child: ListView(controller: scroll, padding: const EdgeInsets.all(16), children:[
      Row(children:[Expanded(child: Text(widget.calc.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))), IconButton(onPressed:()=>Navigator.pop(context), icon: const Icon(Icons.close))]),
      Text(widget.calc.description, style: const TextStyle(color: Colors.grey, fontSize:12)),
      const SizedBox(height:12),
      ...widget.calc.fields.map((f){
        if(f is Map){
          if(f['kind']=='number'){
            return Padding(padding: const EdgeInsets.only(bottom:12), child: TextFormField(decoration: InputDecoration(labelText: f['label'] + (f['unit']!=null?' (${f['unit']})':''), hintText: f['placeholder']?.toString(), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: const TextInputType.numberWithOptions(decimal:true), onChanged:(v)=> values[f['id']]=v));
          } else if(f['kind']=='select'){
            final opts=(f['options'] as List).cast<Map>();
            return Padding(padding: const EdgeInsets.only(bottom:12), child: DropdownButtonFormField<String>(value: values[f['id']] as String?, decoration: InputDecoration(labelText: f['label'], border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), items: opts.map((o)=> DropdownMenuItem(value: o['value'].toString(), child: Text(o['label'].toString()))).toList(), onChanged:(v)=> setState(()=> values[f['id']]=v)));
          } else if(f['kind']=='checkbox'){
            return CheckboxListTile(value: values[f['id']]==true, title: Text(f['label'].toString(), style: const TextStyle(fontSize:13)), onChanged:(v)=> setState(()=> values[f['id']]=v));
          }
        }
        return const SizedBox();
      }),
      const SizedBox(height:8),
      FilledButton.icon(onPressed: _calc, icon: const Icon(Icons.calculate), label: const Text('Calculate')),
      if(error!=null) Padding(padding: const EdgeInsets.only(top:12), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.shade200)), child: Text(error!, style: TextStyle(color: Colors.red.shade800)))),
      if(result!=null) ...[
        const SizedBox(height:16),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(result!.primary['label'], style: const TextStyle(fontSize:12, color: Colors.grey)),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children:[Text('${result!.primary['value']}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(width:6), Text(result!.primary['unit']??'', style: const TextStyle(fontSize:14))]),
          const SizedBox(height:8),
          Text(result!.interpretation, style: const TextStyle(fontSize:13)),
          if(result!.formula.isNotEmpty) Padding(padding: const EdgeInsets.only(top:8), child: Chip(label: Text('Formula: ${result!.formula}', style: const TextStyle(fontSize:11)))),
          if(result!.secondary.isNotEmpty) ...[
            const SizedBox(height:12),
            ...result!.secondary.map((s)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text(s['label'], style: const TextStyle(fontSize:12, color: Colors.grey)), Text('${s['value']} ${s['unit']??''}', style: const TextStyle(fontSize:12, fontWeight: FontWeight.w600))]))) ,
          ],
          if(result!.bands!=null) ...[
            const SizedBox(height:12),
            Text('Bands', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height:6),
            ...result!.bands!.map((b)=> Container(margin: const EdgeInsets.only(bottom:6), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: b.active? Theme.of(context).colorScheme.primary.withOpacity(0.12): Colors.transparent, border: Border.all(color: b.active? Theme.of(context).colorScheme.primary: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text(b.label, style: TextStyle(fontWeight: b.active? FontWeight.bold: FontWeight.normal, fontSize:12)), Text(b.range, style: const TextStyle(fontSize:11, color: Colors.grey))]))),
          ],
          if(result!.notes.isNotEmpty) ...[
            const SizedBox(height:12),
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: result!.notes.map((n)=> Padding(padding: const EdgeInsets.only(bottom:4), child: Text('• $n', style: const TextStyle(fontSize:11)))).toList())),
          ],
        ])),
      ],
      const SizedBox(height:24),
      Text('Reference: ${widget.calc.reference??'—'}', style: const TextStyle(fontSize:11, color: Colors.grey)),
    ])));
  }
}
