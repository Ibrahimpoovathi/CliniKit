import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});
  @override
  State<UnitConverterPage> createState()=> _S();
}
class _S extends State<UnitConverterPage> {
  final pairs = [
    {'label': "Weight kg ↔ lb", 'a': "kg", 'b': "lb", 'f': 2.20462, 'note': "1 kg = 2.20462 lb"},
    {'label': "Length cm ↔ in", 'a': "cm", 'b': "in", 'f': 0.393701, 'note': "1 cm = 0.393701 in (1 in = 2.54 cm)"},
    {'label': "Temp °C ↔ °F", 'a': "°C", 'b': "°F", 'f': 0.0, 'note': "°F = °C×9/5+32"},
    {'label': "Pressure mmHg ↔ kPa", 'a': "mmHg", 'b': "kPa", 'f': 0.133322, 'note': "1 mmHg = 0.1333 kPa (kPa = mmHg/7.5006)"},
    {'label': "Glucose mg/dL ↔ mmol/L", 'a': "mg/dL", 'b': "mmol/L", 'f': 0.0555, 'note': "mmol/L = mg/dL /18 (glucose 180.16 g/mol)"},
    {'label': "Creatinine mg/dL ↔ µmol/L", 'a': "mg/dL", 'b': "µmol/L", 'f': 88.4, 'note': "µmol/L = mg/dL ×88.4"},
    {'label': "Urea mg/dL ↔ mmol/L", 'a': "mg/dL", 'b': "mmol/L", 'f': 0.1665, 'note': "mmol/L = mg/dL ×0.1665 (BUN×2.8)"},
    {'label': "Bilirubin mg/dL ↔ µmol/L", 'a': "mg/dL", 'b': "µmol/L", 'f': 17.1, 'note': "µmol/L = mg/dL ×17.1"},
    {'label': "Cholesterol mg/dL ↔ mmol/L", 'a': "mg/dL", 'b': "mmol/L", 'f': 0.02586, 'note': "÷38.67"},
    {'label': "HbA1c % ↔ mmol/mol", 'a': "%", 'b': "mmol/mol", 'f': 10.929, 'note': "mmol/mol = (%−2.15)×10.929"},
  ];
  int selected = 0;
  final aCtrl = TextEditingController();
  final bCtrl = TextEditingController();
  bool updating = false;

  double _convertAtoB(double a){
    final p = pairs[selected];
    if(p['label'].toString().contains("°C")){
      return a*9/5+32;
    }
    if(p['label'].toString().contains("kPa") && p['a']=="mmHg"){
      return a*0.133322;
    }
    if(p['label'].toString().contains("HbA1c")){
      return (a-2.15)*10.929;
    }
    return a*(p['f'] as double);
  }
  double _convertBtoA(double b){
    final p = pairs[selected];
    if(p['label'].toString().contains("°C")){
      return (b-32)*5/9;
    }
    if(p['label'].toString().contains("HbA1c")){
      return b/10.929+2.15;
    }
    if(p['label'].toString().contains("kPa") && p['a']=="mmHg"){
      return b/0.133322;
    }
    return b/(p['f'] as double);
  }

  @override
  Widget build(BuildContext context){
    final p = pairs[selected];
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Icon(Icons.swap_horiz_rounded, color: cs.primary),
          const SizedBox(width:8),
          Text("Bedside Unit Converter", style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height:8),
        DropdownButton<int>(
          value: selected,
          isExpanded: true,
          items: List.generate(pairs.length, (i)=> DropdownMenuItem(value: i, child: Text(pairs[i]['label'] as String, style: const TextStyle(fontSize:12)))),
          onChanged: (v){ setState(()=> selected=v!); aCtrl.clear(); bCtrl.clear(); },
        ),
        const SizedBox(height:8),
        Text(p['note'] as String, style: TextStyle(fontSize:11, color: cs.onSurfaceVariant)),
        const SizedBox(height:12),
        Row(children:[
          Expanded(child: TextField(controller: aCtrl, keyboardType: const TextInputType.numberWithOptions(decimal:true), decoration: InputDecoration(labelText: p['a'] as String, border: const OutlineInputBorder()), onChanged: (v){
            if(updating) return;
            final n = double.tryParse(v);
            if(n==null){ bCtrl.text=""; return; }
            updating=true;
            bCtrl.text = _convertAtoB(n).toStringAsFixed(2);
            updating=false;
          })),
          const Padding(padding: EdgeInsets.symmetric(horizontal:8), child: Icon(Icons.swap_horiz_rounded, size:20)),
          Expanded(child: TextField(controller: bCtrl, keyboardType: const TextInputType.numberWithOptions(decimal:true), decoration: InputDecoration(labelText: p['b'] as String, border: const OutlineInputBorder()), onChanged: (v){
            if(updating) return;
            final n = double.tryParse(v);
            if(n==null){ aCtrl.text=""; return; }
            updating=true;
            aCtrl.text = _convertBtoA(n).toStringAsFixed(2);
            updating=false;
          })),
        ]),
        const SizedBox(height:12),
        Row(children:[
          OutlinedButton(onPressed: (){ aCtrl.clear(); bCtrl.clear(); }, child: const Text("Clear")),
          const SizedBox(width:8),
          FilledButton(onPressed: () async {
            if(aCtrl.text.isEmpty || bCtrl.text.isEmpty) return;
            final text = "${aCtrl.text} ${p['a']} = ${bCtrl.text} ${p['b']}";
            await Clipboard.setData(ClipboardData(text: text));
            if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Copied $text")));
          }, child: const Text("Copy")),
        ]),
      ])),
    );
  }
}
