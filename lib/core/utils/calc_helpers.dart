import '../models/types.dart';
import 'dart:math' as math;

class CalculationError implements Exception { final String message; CalculationError(this.message); @override String toString()=>message; }

double numVal(Map<String,dynamic> inputs, String id, [double? fallback]) {
  final v = inputs[id];
  if (v==null || v=='' ) { if(fallback!=null) return fallback; throw CalculationError('Missing required value: $id');}
  final n = v is num ? v.toDouble() : double.tryParse(v.toString());
  if(n==null || !n.isFinite) throw CalculationError('Invalid number for $id');
  return n;
}
double? optNum(Map<String,dynamic> inputs, String id) {
  final v = inputs[id]; if(v==null||v=='' ) return null;
  final n = v is num ? v.toDouble() : double.tryParse(v.toString()); if(n==null||!n.isFinite) return null; return n;
}
String strVal(Map<String,dynamic> inputs, String id, [String? fallback]) {
  final v = inputs[id]; if(v==null||v==''){ if(fallback!=null) return fallback; throw CalculationError('Missing required selection: $id');}
  return v.toString();
}
bool boolVal(Map<String,dynamic> inputs, String id) => inputs[id]==true || inputs[id]=='true' || inputs[id]==1;

String r1(num n) => n==n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
String r2(num n) => n==n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
double clamp(num n,num lo,num hi)=> math.min(math.max(n.toDouble(), lo.toDouble()), hi.toDouble());
Band band(String label,String range,bool active,Severity s)=> Band(label,range,active,s);

String normalizeSearchTerm(String s){
  // Approximate web normalizeSearchTerm: NFKD + strip diacritics + subscript/superscript → ascii + punctuation→space
  var t = s.toLowerCase();
  const subMap = {
    '₀':'0','₁':'1','₂':'2','₃':'3','₄':'4','₅':'5','₆':'6','₇':'7','₈':'8','₉':'9',
    '⁰':'0','¹':'1','²':'2','³':'3','⁴':'4','⁵':'5','⁶':'6','⁷':'7','⁸':'8','⁹':'9',
    '–':' ','—':' ','−':' ','·':' ','•':' ',
  };
  subMap.forEach((k,v)=> t=t.replaceAll(k, v));
  // strip combining diacritics left by NFKD approximation
  t=t.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
  t=t.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
  t=t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return t;
}

// Checkbox value helpers for burn calculators (convert checkbox to percentage value)
double checkboxVal(Map<String,dynamic> inputs, String id, double checkedValue) {
  final v = inputs[id];
  if (v == true) return checkedValue;
  if (v == false) return 0;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}
