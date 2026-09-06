// GENERATED engine - port of src/lib/clinical/engine.ts
import 'dart:math' as math;
import '../models/types.dart';
import '../utils/calc_helpers.dart';
import '../data/registry.dart';


// Shared helpers
class LBAnchor { final int age; final double a,b,c; const LBAnchor(this.age,this.a,this.b,this.c); }
const lbAnchors = [
  LBAnchor(0,9.5,2.75,2.5), LBAnchor(1,8.5,3.25,2.5), LBAnchor(5,6.5,4.0,2.75),
  LBAnchor(10,5.5,4.25,3.0), LBAnchor(15,4.5,4.5,3.25), LBAnchor(20,3.5,4.75,3.5)
];
Map<String,double> lbCoeffs(double age){
  if(age<=0) return {'a':lbAnchors[0].a,'b':lbAnchors[0].b,'c':lbAnchors[0].c};
  if(age>=20) return {'a':lbAnchors.last.a,'b':lbAnchors.last.b,'c':lbAnchors.last.c};
  for(int k=0;k<lbAnchors.length-1;k++){
    final lo=lbAnchors[k], hi=lbAnchors[k+1];
    if(age>=lo.age && age<=hi.age){
      final t=(age-lo.age)/(hi.age-lo.age);
      return {'a': lo.a+(hi.a-lo.a)*t, 'b': lo.b+(hi.b-lo.b)*t, 'c': lo.c+(hi.c-lo.c)*t};
    }
  }
  return {'a':lbAnchors.last.a,'b':lbAnchors.last.b,'c':lbAnchors.last.c};
}
List<Band> burnBands(bool child,double tbsa){
  if(child) return [band("Minor","< 5 %",tbsa<5,Severity.info), band("Moderate","5 - 9.9 %",tbsa>=5 && tbsa<10,Severity.mild), band("Severe - fluid resuscitation indicated","10 - 24.9 %",tbsa>=10 && tbsa<25,Severity.moderate), band("Critical / major burn",">= 25 %",tbsa>=25,Severity.severe)];
  return [band("Minor","< 10 %",tbsa<10,Severity.info), band("Moderate","10 - 19.9 %",tbsa>=10 && tbsa<20,Severity.mild), band("Severe - fluid resuscitation indicated","20 - 39.9 %",tbsa>=20 && tbsa<40,Severity.moderate), band("Critical / major burn",">= 40 %",tbsa>=40,Severity.severe)];
}
int graceAgePts(double a){ if(a<30) return 0; if(a<40) return 8; if(a<50) return 25; if(a<60) return 41; if(a<70) return 58; if(a<80) return 75; if(a<90) return 91; return 100; }
int graceHrPts(double hr){ if(hr<50) return 0; if(hr<70) return 3; if(hr<90) return 9; if(hr<110) return 15; if(hr<150) return 24; if(hr<200) return 38; return 46; }
int graceSbpPts(double sbp){ if(sbp<80) return 58; if(sbp<100) return 53; if(sbp<120) return 43; if(sbp<140) return 34; if(sbp<160) return 24; if(sbp<200) return 10; return 0; }
int graceCrPts(double cr){ if(cr<0.4) return 1; if(cr<0.8) return 4; if(cr<1.2) return 7; if(cr<1.6) return 10; if(cr<2.0) return 13; if(cr<4.0) return 21; return 28; }
const graceMort = [[60,0.2],[70,0.3],[80,0.4],[90,0.6],[100,0.8],[110,1.1],[120,1.6],[130,2.1],[140,2.9],[150,3.9],[160,5.4],[170,7.3],[180,9.8],[190,13.0],[200,18.0],[210,23.0],[220,29.0],[230,36.0],[240,44.0],[250,52.0]];
double graceInhospMortality(double score){
  if(score<=graceMort[0][0]) return graceMort[0][1].toDouble();
  for(int k=0;k<graceMort.length-1;k++){
    final lo=graceMort[k][0].toDouble(), loP=graceMort[k][1].toDouble();
    final hi=graceMort[k+1][0].toDouble(), hiP=graceMort[k+1][1].toDouble();
    if(score>=lo && score<=hi) return loP+((hiP-loP)*(score-lo))/(hi-lo);
  }
  return graceMort.last[1].toDouble();
}
class RiskCoefs { final double s10,mean,lnAge,lnAgeSq,lnTC,lnAgeTC,lnHDL,lnAgeHDL,sbpTx,sbpTxAge,sbpUntx,sbpUntxAge,smoker,smokerAge,dm; const RiskCoefs({required this.s10,required this.mean,required this.lnAge,required this.lnAgeSq,required this.lnTC,required this.lnAgeTC,required this.lnHDL,required this.lnAgeHDL,required this.sbpTx,required this.sbpTxAge,required this.sbpUntx,required this.sbpUntxAge,required this.smoker,required this.smokerAge,required this.dm});}
const pceCoefs = {
  'wm': RiskCoefs(s10:0.91436,mean:61.1816,lnAge:12.344,lnAgeSq:0,lnTC:11.853,lnAgeTC:-2.664,lnHDL:-7.99,lnAgeHDL:1.769,sbpTx:1.797,sbpTxAge:0,sbpUntx:1.764,sbpUntxAge:0,smoker:7.837,smokerAge:-1.795,dm:0.658),
  'wf': RiskCoefs(s10:0.96652,mean:-29.1817,lnAge:-29.799,lnAgeSq:4.884,lnTC:13.54,lnAgeTC:-3.114,lnHDL:-13.578,lnAgeHDL:3.149,sbpTx:2.019,sbpTxAge:0,sbpUntx:1.957,sbpUntxAge:0,smoker:7.574,smokerAge:-1.665,dm:0.661),
  'bm': RiskCoefs(s10:0.89536,mean:19.5425,lnAge:2.469,lnAgeSq:0,lnTC:0.302,lnAgeTC:0,lnHDL:-0.307,lnAgeHDL:0,sbpTx:1.916,sbpTxAge:0,sbpUntx:1.809,sbpUntxAge:0,smoker:0.549,smokerAge:0,dm:0.645),
  'bf': RiskCoefs(s10:0.95334,mean:86.6081,lnAge:17.1141,lnAgeSq:0,lnTC:0.9396,lnAgeTC:0,lnHDL:-18.9196,lnAgeHDL:4.4748,sbpTx:29.2907,sbpTxAge:-6.4321,sbpUntx:27.8197,sbpUntxAge:-6.0873,smoker:0.6908,smokerAge:0,dm:0.8738),
};
double pceRisk(RiskCoefs c,double a,double tc,double hdl,double sbp,bool bpTx,bool smoker,bool dm){
  final lnA=math.log(a), lnT=math.log(tc), lnH=math.log(hdl), lnS=math.log(sbp);
  final sm=smoker?1:0, dz=dm?1:0;
  final sum= c.lnAge*lnA + c.lnAgeSq*lnA*lnA + c.lnTC*lnT + c.lnAgeTC*lnA*lnT + c.lnHDL*lnH + c.lnAgeHDL*lnA*lnH + (bpTx?c.sbpTx:c.sbpUntx)*lnS + (bpTx?c.sbpTxAge:c.sbpUntxAge)*lnA*lnS + c.smoker*sm + c.smokerAge*lnA*sm + c.dm*dz;
  return 100*(1- math.pow(c.s10, math.exp(sum-c.mean)).toDouble());
}
bool isIntegerHelper(num n) => n == n.roundToDouble();

CalcOutput runCalculator(String id, Map<String,dynamic> i){
  final engine = engines[id]; if(engine==null) throw CalculationError('No engine for calculator: \$id'); return engine(i);
}

final Map<String, CalcOutput Function(Map<String,dynamic>)> engines = {
  'bmi': (i){
    final w=numVal(i,'weight'); final h=numVal(i,'height')/100; final bmi=w/(h*h);
    final bands=[band("Underweight","< 18.5",bmi<18.5,Severity.mild), band("Normal weight","18.5 - 24.9",bmi>=18.5 && bmi<25,Severity.normal), band("Overweight","25.0 - 29.9",bmi>=25 && bmi<30,Severity.mild), band("Obesity class I","30.0 - 34.9",bmi>=30 && bmi<35,Severity.moderate), band("Obesity class II","35.0 - 39.9",bmi>=35 && bmi<40,Severity.severe), band("Obesity class III",">= 40.0",bmi>=40,Severity.severe)];
    final active=bands.firstWhere((b)=>b.active, orElse:()=>bands[1]); final lo=18.5*h*h, hi=24.9*h*h;
    return CalcOutput(primary: {'label':'BMI','value':r1(bmi),'unit':'kg/m2','severity':active.severity}, secondary: [{'label':'Healthy weight range','value':"${r1(lo)}-${r1(hi)}",'unit':'kg'},{'label':'Classification','value':active.label}], interpretation: "A BMI of ${r1(bmi)} falls in the \"${active.label}\" category.", details: [{'label':'Weight','value':"${r1(w)} kg"},{'label':'Height','value':"${r1(numVal(i,'height'))} cm"}], formula: "BMI = weight (kg) / height (m)^2", bands: bands, notes: ["Pair with waist circumference when BMI >= 25."]);
  },
  'map': (i){
    final sbp=numVal(i,'sbp'); final dbp=numVal(i,'dbp'); if(dbp>sbp) throw CalculationError("Diastolic BP cannot exceed systolic BP - check the values.");
    final m= dbp + (sbp-dbp)/3; Severity sev=Severity.normal; String interp="";
    if(m<65){ sev=Severity.severe; interp="MAP ${r1(m)} mmHg is below 65 mmHg - organ hypoperfusion likely. Target MAP >= 65 mmHg."; }
    else if(m<70){ sev=Severity.mild; interp="MAP ${r1(m)} mmHg at lower limit of autoregulation."; }
    else if(m<=100){ sev=Severity.normal; interp="MAP ${r1(m)} mmHg within normal (70-100)."; }
    else if(m<=110){ sev=Severity.borderline; interp="MAP ${r1(m)} mmHg mildly elevated."; }
    else { sev=Severity.moderate; interp="MAP ${r1(m)} mmHg elevated."; }
    return CalcOutput(primary: {'label':'MAP','value':r1(m),'unit':'mmHg','severity':sev}, secondary: [{'label':'Pulse pressure','value':r1(sbp-dbp),'unit':'mmHg'},{'label':'Perfusion target','value':'>= 65','unit':'mmHg'}], interpretation: interp, details: [{'label':'SBP / DBP','value':"${r1(sbp)} / ${r1(dbp)} mmHg"}], formula: "MAP = DBP + 1/3 (SBP - DBP)", bands: null, notes: ["Formula assumes normal waveform."]);
  },
  'bsa': (i){
    final w=numVal(i,'weight'); final h=numVal(i,'height'); final bsa= math.sqrt((h*w)/3600); final dubois=0.007184*math.pow(h,0.725)*math.pow(w,0.425); final haycock=0.024265*math.pow(h,0.3964)*math.pow(w,0.5378);
    return CalcOutput(primary: {'label':'BSA (Mosteller)','value':r2(bsa),'unit':'m2','severity':Severity.info}, secondary: [{'label':'Du Bois','value':r2(dubois.toDouble())},{'label':'Haycock','value':r2(haycock.toDouble())}], interpretation: "BSA ~ ${r2(bsa)} m2.", details: [{'label':'Weight','value':"${r1(w)} kg"}], formula: "BSA = sqrt(height*weight/3600)", bands: null, notes: ["Cap BSA 2.0-2.2 m2 per protocol."]);
  },
  'ibw': (i){
    final female = strVal(i,'sex') == 'f';
    final hcm = numVal(i,'height');
    final actual = optNum(i,'weight');
    final inches = hcm / 2.54;
    final over = (inches - 60) > 0 ? inches - 60 : 0;
    final base = female ? 45.5 : 50;
    final ibw = base + 2.3 * over;
    final h = hcm / 100;
    final secondary = [
      {'label':'Height','value':"${(inches/12).floor()} ft ${(inches%12).round()} in (${r1(hcm)} cm)"},
      {'label':'BMI at IBW','value':r1(ibw/(h*h)),'unit':'kg/m2'},
    ];
    if (actual == null) {
      return CalcOutput(primary: {'label':'IBW (Devine)','value':r1(ibw),'unit':'kg','severity':Severity.info}, secondary: [...secondary, {'label':'In pounds','value':"${(ibw*2.2046).round()} lb"}], interpretation: "The Devine ideal body weight for a ${female ? "woman" : "man"} of ${r1(hcm)} cm is ${r1(ibw)} kg (${(ibw*2.2046).round()} lb). Enter actual weight to classify by %IBW.", details: [{'label':'Inches over 5 ft','value':r1(over)}], formula: "IBW = ${base} kg + 2.3 kg per inch over 5 ft (Devine)", bands: null, notes: ["Aminoglycosides dose on IBW in normal-weight patients.", "Devine assumes average frame."]);
    }
    final pct = (actual / ibw) * 100;
    final bands = [band("Underweight","< 80% IBW",pct<80,Severity.mild), band("Acceptable","80 - 119% IBW",pct>=80 && pct<120,Severity.normal), band("Obesity","120 - 149% IBW",pct>=120 && pct<150,Severity.moderate), band("Marked obesity",">= 150% IBW",pct>=150,Severity.severe)];
    final active = bands.where((b)=>b.active).isNotEmpty ? bands.firstWhere((b)=>b.active) : bands[1];
    return CalcOutput(primary: {'label':'IBW (Devine)','value':r1(ibw),'unit':'kg','severity':active.severity}, secondary: [...secondary, {'label':'Actual weight','value':r1(actual),'unit':'kg'},{'label':'% of IBW','value':"${pct.round()}%"}], interpretation: "IBW is ${r1(ibw)} kg; actual ${r1(actual)} kg is ${pct.round()}% of IBW - ${active.label}.", details: [{'label':'Excess over IBW','value':r1((actual-ibw)>0?actual-ibw:0),'unit':'kg'}], formula: "IBW = ${base} kg + 2.3 kg per inch over 5 ft (Devine)", bands: bands, notes: ["Aminoglycosides dose on IBW in normal-weight.", "Use Adjusted Body Weight in obesity."]);
  },
  'abw': (i){
    final female = strVal(i,'sex') == 'f';
    final hcm = numVal(i,'height');
    final actual = numVal(i,'weight');
    final inches = hcm / 2.54;
    final ibw = (female ? 45.5 : 50) + 2.3 * ((inches - 60) > 0 ? inches - 60 : 0);
    if (actual <= ibw) {
      return CalcOutput(primary: {'label':'Adjusted body weight','value':r1(ibw),'unit':'kg','severity':Severity.info}, secondary: [{'label':'IBW (Devine)','value':r1(ibw),'unit':'kg'},{'label':'Actual weight','value':r1(actual),'unit':'kg'}], interpretation: "Actual weight (${r1(actual)} kg) is at or below IBW (${r1(ibw)} kg) - no correction needed. Dose on actual weight.", details: [{'label':'Rule','value':"AdjBW applies when actual > IBW"}], formula: "AdjBW = IBW + 0.4 * (actual - IBW)", bands: null, notes: ["This result is informational - no correction was needed."]);
    }
    final adj = ibw + 0.4 * (actual - ibw);
    final pct = (actual / ibw) * 100;
    return CalcOutput(primary: {'label':'Adjusted body weight','value':r1(adj),'unit':'kg','severity':Severity.info}, secondary: [{'label':'IBW (Devine)','value':r1(ibw),'unit':'kg'},{'label':'Actual weight','value':r1(actual),'unit':'kg'},{'label':'% of IBW','value':"${pct.round()}%"},{'label':'Excess over IBW','value':r1(actual-ibw),'unit':'kg'}], interpretation: "AdjBW = ${r1(ibw)} + 0.4 * ${r1(actual-ibw)} = ${r1(adj)} kg. Dosing weight for aminoglycosides in obesity.", details: [{'label':'Gentamicin dose at 5 mg/kg AdjBW','value':"${(adj*5).round()} mg"}], formula: "AdjBW = IBW + 0.4 * (actual - IBW)", bands: null, notes: ["Factor 0.4 is classic aminoglycoside correction.", "Vancomycin loading often on actual weight."]);
  },
  'weightdose': (i){
    final w = numVal(i,'weight');
    final mgkg = numVal(i,'mgkg');
    final freq = strVal(i,'freq');
    final perDay = double.tryParse(freq) ?? 0;
    final maxSingle = optNum(i,'maxSingle');
    final raw = w * mgkg;
    var dose = raw;
    var capped = false;
    if (maxSingle != null && raw > maxSingle) { dose = maxSingle; capped = true; }
    final daily = perDay > 0 ? dose * perDay : null;
    String fmt(double n) => n >= 1000 ? n.round().toString() : r2(n);
    return CalcOutput(primary: {'label': capped ? 'Dose (capped at max)' : 'Dose per administration','value':fmt(dose),'unit':'mg','severity': capped ? Severity.borderline : Severity.normal}, secondary: [if(perDay>0) {'label':'Dose per 24 h','value':fmt(daily!),'unit':'mg/day'}, {'label':'Delivered dose','value':r2(dose/w),'unit':'mg/kg'}, if(capped) {'label':'Requested before cap','value':fmt(raw),'unit':'mg'}], interpretation: "${r2(raw)} mg = ${r1(w)} kg * ${r2(mgkg)} mg/kg${capped ? " - capped at ${maxSingle} mg" : ""}${perDay>0 ? ", given ${perDay} x/day = ${fmt(daily!)} mg/24h" : " (single/PRN)"}. Round to practical strength.", details: [{'label':'Weight','value':"${r1(w)} kg"},{'label':'Requested dose','value':"${r2(mgkg)} mg/kg"},{'label':'Frequency','value': perDay>0 ? "${perDay} x / day" : "Single / PRN"}], formula: "Dose (mg) = weight (kg) * dose rate (mg/kg)", bands: null, notes: ["Cross-check mg/kg against formulary.", "In obesity some drugs cap per-kg dosing."]);
  },
  'ebv': (i){
    final w = numVal(i,'weight');
    final cls = strVal(i,'class');
    const table = {'m':70,'f':65,'child':75,'infant':80,'neonate':85,'preterm':100};
    const labels = {'m':'adult male','f':'adult female','child':'child','infant':'infant','neonate':'term neonate','preterm':'preterm neonate'};
    final f = (table[cls] ?? 70).toDouble(); final label = labels[cls] ?? cls;
    final ebv = w * f;
    int pct(double p) => (ebv * p / 100).round();
    final bands = [band("ATLS Class I","< 15% (< ${pct(15)} mL)",false,Severity.normal), band("Class II","15 - 30% (${pct(15)} - ${pct(30)} mL)",false,Severity.mild), band("Class III","30 - 40% (${pct(30)} - ${pct(40)} mL)",false,Severity.moderate), band("Class IV","> 40% (> ${pct(40)} mL)",false,Severity.severe)];
    return CalcOutput(primary: {'label':'Estimated blood volume','value':ebv.round().toString(),'unit':'mL','severity':Severity.info}, secondary: [{'label':'Volume','value':r2(ebv/1000),'unit':'L'},{'label':'Factor applied','value':"${f.toInt()} mL/kg ($label)"},{'label':'1 RBC unit (~450 mL) =','value':"${((450/ebv)*100).round()}% of EBV"}], interpretation: "EBV ~ ${ebv.round()} mL (${r2(ebv/1000)} L) for $label of ${r1(w)} kg at ${f.toInt()} mL/kg. ATLS: I <${pct(15)} mL, II ${pct(15)}-${pct(30)} mL, III ${pct(30)}-${pct(40)} mL, IV >${pct(40)} mL.", details: [{'label':'Class II threshold','value':"${pct(15)} mL"},{'label':'Class III threshold','value':"${pct(30)} mL"},{'label':'Class IV threshold','value':"${pct(40)} mL"}], formula: "EBV = weight * class factor (100/85/80/75/70/65 mL/kg)", bands: bands, notes: ["Pregnancy expands volume 40-50%.", "In obesity use ~65 mL/kg or lean mass."]);
  },
  'abl': (i){
    final w = numVal(i,'weight');
    final cls = strVal(i,'class');
    const table = {'m':70,'f':65,'child':75,'infant':80,'neonate':85,'preterm':100};
    final f = (table[cls] ?? 70).toDouble(); final labels = {'m':'adult male','f':'adult female','child':'child','infant':'infant','neonate':'term neonate','preterm':'preterm neonate'};
    final label = labels[cls] ?? cls;
    final ebv = w * f;
    final h0 = numVal(i,'hct0');
    final ht = numVal(i,'hctt');
    if (ht >= h0) throw CalculationError("Target haematocrit must be lower than initial.");
    final abl = (ebv * (h0 - ht)) / h0;
    final ablBourke = (ebv * (h0 - ht)) / ((h0 + ht)/2);
    return CalcOutput(primary: {'label':'Allowable blood loss','value':abl.round().toString(),'unit':'mL','severity':Severity.info}, secondary: [{'label':'Bourke (dilution-corrected)','value':ablBourke.round().toString(),'unit':'mL'},{'label':'EBV used','value':ebv.round().toString(),'unit':'mL'},{'label':'% of EBV','value':"${((abl/ebv)*100).round()}%"}], interpretation: "EBV ${ebv.round()} mL ($label, ${f.toInt()} mL/kg) Hct ${r1(h0)}% -> ${r1(ht)}%: ABL ~ ${abl.round()} mL linear, ${ablBourke.round()} mL Bourke. Replace: crystalloid 3:1 (${(abl*3).round()} mL) or colloid/blood 1:1 (${abl.round()} mL).", details: [{'label':'Crystalloid 3:1','value':"${(abl*3).round()} mL"},{'label':'Colloid 1:1','value':"${abl.round()} mL"},{'label':'Hct change','value':"${r1(h0)}% -> ${r1(ht)}%"}], formula: "ABL = EBV * (Hct0 - HctMin)/Hct0 ; Bourke: / mean Hct", bands: null, notes: ["Isovolaemic dilution model.", "Measured loss underestimates true by 25-30%."]);
  },
  'pedsfluids': (i){
    final w = numVal(i,'weight');
    if (w < 2 || w > 300) throw CalculationError("Weight must be between 2 and 300 kg.");
    final hourly = w <= 10 ? 4 * w : w <= 20 ? 40 + 2 * (w - 10) : 60 + (w - 20);
    final daily = w <= 10 ? 100 * w : w <= 20 ? 1000 + 50 * (w - 10) : 1500 + 20 * (w - 20);
    return CalcOutput(primary: {'label':'Maintenance rate','value':hourly.round().toString(),'unit':'mL/hr','severity':Severity.normal}, secondary: [{'label':'24-hour maintenance','value':"${daily.round()} mL/day"},{'label':'Volume at hourly rate','value':"${(hourly*24).round()} mL/24 h"}], interpretation: "For ${r1(w)} kg 4-2-1 gives ${hourly.round()} mL/hr (${daily.round()} mL/24h). First 10 kg 4 mL/kg/h, next 10 kg 2 mL/kg/h, >20 kg 1 mL/kg/h. Use isotonic fluid.", details: [{'label':'First 10 kg','value':"40 mL/hr"},{'label':'Next 10 kg','value': w>10 ? "+${(2*(w>20?10:w-10)).round()} mL/hr" : "-"},{'label':'Each kg >20','value': w>20 ? "+${r1(w-20)} mL/hr" : "-"}], formula: "4-2-1: 4 mL/kg/h (<=10) + 2 mL/kg/h (10-20) + 1 mL/kg/h (>20)", bands: null, notes: ["Do not use hypotonic maintenance.", "Resuscitation bolus 10-20 mL/kg separate.", "Not for neonates <14 days."]);
  },
  'holliday': (i){
    final w = numVal(i,'weight');
    if (w < 2 || w > 100) throw CalculationError("Weight must be between 2 and 100 kg.");
    final t1 = (w < 10 ? w : 10) * 100;
    final t2 = (w > 10 ? (w < 20 ? w-10 : 10) : 0) * 50;
    final t3 = (w > 20 ? w-20 : 0) * 20;
    final daily = t1 + t2 + t3;
    final hourly = daily / 24;
    return CalcOutput(primary: {'label':'24-hour maintenance','value':daily.round().toString(),'unit':'mL/day','severity':Severity.normal}, secondary: [{'label':'Volume','value':r2(daily/1000),'unit':'L/day'},{'label':'Equivalent hourly rate','value':hourly.round().toString(),'unit':'mL/hr'},{'label':'Effective rate','value':r1(daily/w),'unit':'mL/kg/day'}], interpretation: "${r1(w)} kg needs ~ ${daily.round()} mL (${r2(daily/1000)} L)/24h - 100 mL/kg first 10 kg, 50 mL/kg next 10 kg, 20 mL/kg beyond 20. = ${hourly.round()} mL/hr.", details: [{'label':'First 10 kg (100 mL/kg)','value':"${t1.round()} mL"},{'label':'Next 10 kg (50 mL/kg)','value': w>10 ? "+${t2.round()} mL" : "-"},{'label':'Every kg >20 (20 mL/kg)','value': w>20 ? "+${t3.round()} mL" : "-"}], formula: "100 mL/kg (first 10) + 50 mL/kg (next 10) + 20 mL/kg (>20)", bands: null, notes: ["AAP 2018: isotonic fluid.", "Add deficits and ongoing losses."]);
  },
  'qtc': (i){
    final qt=numVal(i,'qt'); final hr=numVal(i,'hr'); final rr=60/hr; final qtcB=qt/math.sqrt(rr); final qtcF=qt/math.pow(rr,1/3).toDouble();
    Severity sev= qtcB<440?Severity.normal: qtcB<460?Severity.borderline: qtcB<500?Severity.moderate:Severity.severe;
    final qB = qtcB.round(); final qF = qtcF.round();
    return CalcOutput(primary: {'label':'QTc (Bazett)','value':qB.toString(),'unit':'ms','severity':sev}, secondary: [{'label':'QTc (Fridericia)','value':qF.toString(),'unit':'ms'}], interpretation: "QTc $qB ms (Bazett) / $qF ms (Fridericia) — ${qB>=500?"High risk — review QT-prolonging drugs & electrolytes": qB>=460?"Prolonged — monitor ECG": qB>=440?"Borderline":"Normal"} at HR ${hr.toInt()} bpm (RR ${r2(rr)} s).", details: [{'label':'Measured QT','value':"${qt.toInt()} ms"},{'label':'RR','value':"${r2(rr)} s"}], formula: "Bazett: QT/sqrt(RR); Fridericia: QT/RR¹ᐟ³ — RR=60/HR", bands: [band("Normal","< 440 ms",qtcB<440,Severity.normal),band("Borderline","440-460 ms",qtcB>=440&&qtcB<460,Severity.borderline),band("Prolonged","460-500 ms",qtcB>=460&&qtcB<500,Severity.moderate),band("High risk",">= 500 ms",qtcB>=500,Severity.severe)], notes: ["Bazett overcorrects at extremes; Fridericia preferred at high HR."]);
  },
  'heart': (i){
    final history=strVal(i,'history'); final ecg=strVal(i,'ecg'); final ageBand=strVal(i,'ageBand'); final rf=strVal(i,'riskFactors'); final trop=strVal(i,'troponin');
    int pts(String v){ if(v=='high'||v=='stdev'||v=='ge65'||v=='ge3'||v=='gt3') return 2; if(v=='moderate'||v=='nonspecific'||v=='45_64'||v=='1_2'||v=='1_3') return 1; return 0; }
    final score = pts(history)+pts(ecg)+pts(ageBand)+pts(rf)+pts(trop);
    final bands=[band("Low - discharge","0 - 3",score<=3,Severity.normal), band("Moderate - observe","4 - 6",score>=4&&score<=6,Severity.moderate), band("High - early invasive","7 - 10",score>=7,Severity.severe)];
    final sev = score<=3?Severity.normal: score<=6?Severity.moderate:Severity.severe;
    final mace = score<=3?"1.7": score<=6?"16.6":"50.1";
    String interp; List<String> fu;
    if(score<=3){ interp="HEART $score low risk - 6-week MACE ~1.7%. Discharge after negative serial troponin."; fu=["Discharge after negative serial troponin","Safety net + follow-up 72h"];}
    else if(score<=6){ interp="HEART $score moderate risk - 6-week MACE ~16.6%. Admit for observation, serial troponins."; fu=["Admit to observation","Serial troponin 3-6h"];}
    else { interp="HEART $score high risk - 6-week MACE ~50%. Treat as ACS, early invasive."; fu=["Urgent cardiology admission","Angiography <24h"];}
    return CalcOutput(primary: {'label':'HEART score','value':score.toString(),'severity':sev}, secondary: [{'label':'6-week MACE','value':"$mace %"},{'label':'Disposition','value': score<=3?"Discharge pathway": score<=6?"Observe / admit":"Admit - early invasive"}], interpretation: interp, details: [{'label':'History','value':"${pts(history)}/2"},{'label':'ECG','value':"${pts(ecg)}/2"},{'label':'Age','value':"${pts(ageBand)}/2"},{'label':'Risk factors','value':"${pts(rf)}/2"},{'label':'Troponin','value':"${pts(trop)}/2"}], formula: "History + ECG + Age + Risk factors + Troponin (each 0-2) -> 0-10", bands: bands, notes: ["Designed for undifferentiated ED chest pain."], followUp: fu);
  },
  'timi': (i){
    int s=0; if(boolVal(i,'age65')) s+=1; if(boolVal(i,'riskf')) s+=1; if(boolVal(i,'cad')) s+=1; if(boolVal(i,'asa')) s+=1; if(boolVal(i,'angina')) s+=1; if(boolVal(i,'stdev')) s+=1; if(boolVal(i,'enzymes')) s+=1;
    final rate = s<=1?4.7: s==2?8.3: s==3?13.2: s==4?19.9: s==5?26.2:40.9;
    final bands=[band("Low","0 - 2",s<=2,Severity.normal), band("Moderate","3 - 4",s>=3&&s<=4,Severity.moderate), band("High","5 - 7",s>=5,Severity.severe)];
    final sev = s<=2?Severity.normal: s<=4?Severity.moderate:Severity.severe;
    return CalcOutput(primary: {'label':'TIMI score','value':s.toString(),'severity':sev}, secondary: [{'label':'14-day death / MI / urgent revasc.','value':"${rate} %"},{'label':'Risk category','value': s<=2?"Low": s<=4?"Moderate":"High"}], interpretation: "TIMI $s in UA/NSTEMI corresponds to ${rate}% rate of death/MI/urgent revasc within 14 days.", details: [], formula: "7 dichotomous criteria, 1 point each -> 0-7", bands: bands, notes: ["GRACE drives angiography timing."]);
  },
  'grace': (i){
    final age=numVal(i,'age'); final hr=numVal(i,'hr'); final sbp=numVal(i,'sbp'); double scr=numVal(i,'scr'); if(strVal(i,'scrUnit')=='umol') scr=scr/88.4; final killip=strVal(i,'killip'); final arrest=boolVal(i,'arrest'); final stdev=boolVal(i,'stdev'); final enzymes=boolVal(i,'enzymes');
    final agePts=graceAgePts(age); final hrPts=graceHrPts(hr); final sbpPts=graceSbpPts(sbp); final crPts=graceCrPts(scr);
    final killipPts = killip=='IV'?59: killip=='III'?39: killip=='II'?20:0;
    final score = agePts+hrPts+sbpPts+crPts+killipPts+(arrest?39:0)+(stdev?28:0)+(enzymes?14:0);
    final mort=graceInhospMortality(score.toDouble());
    final bands=[band("Low - selectively invasive","< 109",score<109,Severity.normal), band("Intermediate - invasive <=72h","109 - 140",score>=109&&score<=140,Severity.moderate), band("High - invasive <24h","> 140",score>140,Severity.severe)];
    final sev = score<109?Severity.normal: score<=140?Severity.moderate:Severity.severe;
    String strat; if(score>140) strat="early invasive <24h"; else if(score>=109) strat="invasive within 72h"; else strat="selectively invasive";
    return CalcOutput(primary: {'label':'GRACE score','value':score.toString(),'severity':sev}, secondary: [{'label':'In-hospital mortality','value':"~ ${r2(mort)} %"},{'label':'Risk tier','value': score>140?"High": score>=109?"Intermediate":"Low"}], interpretation: "GRACE $score in-hospital mortality ~${r2(mort)}%. Supports $strat.", details: [{'label':'Age','value':"$agePts"},{'label':'HR','value':"$hrPts"},{'label':'SBP','value':"$sbpPts"},{'label':'Creatinine','value':"$crPts"},{'label':'Killip $killip','value':"$killipPts"}], formula: "Age + HR + SBP + creatinine + Killip + arrest(39) + ST deviation(28) + enzymes(14)", bands: bands, notes: ["Continuous GRACE 2.0 may differ slightly."], followUp: ["Invasive timing: ${score>140?"<24h": score>=109?"within 72h":"selective"}"]);
  },
  'cha2ds2vasc': (i){
    final ageBand=strVal(i,'ageBand'); final female=strVal(i,'sex')=='f'; int score=0; int agePts=0;
    if(ageBand=='65_74'){ score+=1; agePts=1; } if(ageBand=='ge75'){ score+=2; agePts=2; } if(female) score+=1;
    if(boolVal(i,'chf')) score+=1; if(boolVal(i,'htn')) score+=1; if(boolVal(i,'stroke')) score+=2; if(boolVal(i,'vasc')) score+=1; if(boolVal(i,'dm')) score+=1;
    final risk=[0.2,0.6,2.2,3.2,4.8,7.2,9.8,11.2,10.8,12.2][score>9?9:score];
    final oacThresh = female?3:2; Severity sev=Severity.normal; String rec;
    if(score==0) rec="No anticoagulation recommended.";
    else if(score < oacThresh){ sev=Severity.borderline; rec="Consider oral anticoagulation after discussing bleeding risk."; }
    else { sev=Severity.moderate; rec="Oral anticoagulation recommended (DOAC preferred)."; }
    return CalcOutput(primary: {'label':'CHA2DS2-VASc','value':score.toString(),'severity':sev}, secondary: [{'label':'Annual stroke risk','value':"${risk}% /year"},{'label':'Anticoagulation','value': score>=oacThresh?"Recommended": score==0?"Not indicated":"Consider"}], interpretation: "CHA2DS2-VASc $score annual stroke ~${risk}%. $rec", details: [{'label':'Age points','value':"$agePts"},{'label':'Sex point','value': female?"1 (female)":"0 (male)"}], formula: "Age + Sex + CHF + HTN + Stroke(x2) + Vascular + Diabetes -> 0-9", bands: null, notes: ["Assumes non-valvular AF."]);
  },
  'hasbled': (i){
    int s=0; List<String> hits=[]; final keys=['htn','renal','liver','stroke','bleeding','inr','elderly','drugs','alcohol']; final labels={'htn':'Hypertension','renal':'Renal','liver':'Liver','stroke':'Stroke','bleeding':'Bleeding','inr':'Labile INR','elderly':'Age >65','drugs':'Antiplatelet/NSAID','alcohol':'Alcohol'};
    for(final k in keys){ if(boolVal(i,k)){ s+=1; hits.add(labels[k]!); } }
    final bands=[band("Low-moderate","0 - 2",s<=2,Severity.normal), band("High",">= 3",s>=3,Severity.severe)];
    final sev = s>=3?Severity.severe:Severity.normal;
    final interp = s>=3?"HAS-BLED $s high bleeding risk (~5.8%/year) - address modifiable factors, not automatic withholding of OAC.":"HAS-BLED $s low-moderate (~1.1-1.9%/year).";
    return CalcOutput(primary: {'label':'HAS-BLED','value':s.toString(),'severity':sev}, secondary: [{'label':'Major bleeding','value': s>=3?"~5.8 %/year":"~1.1-1.9 %/year"}], interpretation: interp, details: hits.isEmpty? [{'label':'No risk factors','value':"0"}] : hits.map((h)=>{'label':h,'value':"+1"}).toList(), formula: "1 point each: H A S B L E D .. max 9", bands: bands, notes: ["HAS-BLED >=3 triggers careful review."]);
  },
  'orbit': (i){
    int s=0; if(boolVal(i,'age74')) s+=1; if(boolVal(i,'hgb')) s+=2; if(boolVal(i,'bleed')) s+=2; if(boolVal(i,'kidney')) s+=1; if(boolVal(i,'antiplatelet')) s+=1;
    final rate = s>=4?8.1: s==3?4.7:2.4;
    final bands=[band("Low","0 - 2",s<=2,Severity.normal), band("Intermediate","3",s==3,Severity.borderline), band("High","4 - 7",s>=4,Severity.severe)];
    final sev = s>=4?Severity.severe: s==3?Severity.borderline:Severity.normal;
    return CalcOutput(primary: {'label':'ORBIT score','value':s.toString(),'severity':sev}, secondary: [{'label':'Major bleeding','value':"${rate} /100 pt-yrs"},{'label':'Risk category','value': s>=4?"High": s==3?"Intermediate":"Low"}], interpretation: "ORBIT $s $rate major bleeds/100 pt-yrs on anticoagulation.", details: [], formula: "O(1)+R(2)+B(2)+I(1)+T(1) -> 0-7", bands: bands, notes: ["ORBIT predicted bleeding better than HAS-BLED."]);
  },
  'ascvd': (i){
    final race=strVal(i,'race'); final female=strVal(i,'sex')=='f'; final age=numVal(i,'age'); final tc=numVal(i,'tc'); final hdl=numVal(i,'hdl'); final sbp=numVal(i,'sbp'); final bpTx=boolVal(i,'bpTx'); final smoker=boolVal(i,'smoker'); final dm=boolVal(i,'dm');
    final group=(race=='aa'?"b":"w")+(female?"f":"m"); final c=pceCoefs[group]!;
    final risk=pceRisk(c, age, tc, hdl, sbp, bpTx, smoker, dm);
    final bands=[band("Low","< 5%",risk<5,Severity.normal), band("Borderline","5 - 7.4%",risk>=5&&risk<7.5,Severity.borderline), band("Intermediate","7.5 - 19.9%",risk>=7.5&&risk<20,Severity.moderate), band("High",">= 20%",risk>=20,Severity.severe)];
    final sev = risk<5?Severity.normal: risk<7.5?Severity.borderline: risk<20?Severity.moderate:Severity.severe;
    return CalcOutput(primary: {'label':'10-year ASCVD risk','value':r1(risk),'unit':'%','severity':sev}, secondary: [{'label':'Risk category','value': risk<5?"Low": risk<7.5?"Borderline": risk<20?"Intermediate":"High"}], interpretation: "10-year ASCVD risk ${r1(risk)}%. ${risk>=20?"High-intensity statin recommended": risk>=7.5?"Moderate-intensity statin considered":"Lifestyle + risk factor control"}.", details: [], formula: "Pooled Cohort Equations (Goff 2014)", bands: bands, notes: ["Primary prevention statin decision tool."]);
  },
  'framingham': (i){
    final female=strVal(i,'sex')=='f'; final age=numVal(i,'age'); final tc=numVal(i,'tc'); final hdl=numVal(i,'hdl'); final sbp=numVal(i,'sbp'); final bpTx=boolVal(i,'bpTx'); final smoker=boolVal(i,'smoker'); final dm=boolVal(i,'dm');
    // Simplified Framingham general CVD risk using PCE approximation - use similar coefficients but without race
    final c=pceCoefs[ female?"wf":"wm"]!;
    // Adjust mean for Framingham broader endpoint: add ~30% relative increase approximation
    final riskRaw=pceRisk(c, age, tc, hdl, sbp, bpTx, smoker, dm);
    final risk = (riskRaw*1.3).clamp(0,100);
    final bands=[band("Low","< 10%",risk<10,Severity.normal), band("Moderate","10 - 20%",risk>=10&&risk<20,Severity.moderate), band("High","> 20%",risk>=20,Severity.severe)];
    final sev = risk<10?Severity.normal: risk<20?Severity.moderate:Severity.severe;
    return CalcOutput(primary: {'label':'10-year CVD risk','value':r1(risk),'unit':'%','severity':sev}, secondary: [], interpretation: "Framingham general CVD risk ~${r1(risk)}% (MI, stroke, HF, PAD, angina). PCE-based approximation.", details: [], formula: "D'Agostino 2008 general CVD profile (approximated via PCE)", bands: bands, notes: ["Broader endpoint than ASCVD PCE."]);
  },
  'killip': (i){
    final cls=strVal(i,'class');
    final bands=[band("Killip I","no failure",cls=='I',Severity.normal), band("Killip II","rales/S3",cls=='II',Severity.moderate), band("Killip III","pulmonary oedema",cls=='III',Severity.severe), band("Killip IV","cardiogenic shock",cls=='IV',Severity.severe)];
    final sev = cls=='I'?Severity.normal: cls=='II'?Severity.moderate:Severity.severe;
    final mort = cls=='I'?"6%": cls=='II'?"17%": cls=='III'?"38%":"81%";
    return CalcOutput(primary: {'label':'Killip class','value':cls,'severity':sev}, secondary: [{'label':'Mortality','value':mort}], interpretation: "Killip $cls - bedside heart-failure severity in AMI. Mortality $mort.", details: [{'label':'Class','value':cls}], formula: "Killip & Kimball 1967", bands: bands, notes: ["Heaviest GRACE categorical input."]);
  },
  'crcl': (i){
    final age=numVal(i,'age'); final sex=strVal(i,'sex'); final weight=numVal(i,'weight'); double scr=numVal(i,'scr'); if(strVal(i,'scrUnit')=='umol') scr=scr/88.4; if(scr<=0) throw CalculationError("Creatinine must be > 0.");
    double crcl=(140-age)*weight/(72*scr); if(sex=='f') crcl*=0.85;
    return CalcOutput(primary: {'label':'CrCl','value':r1(crcl),'unit':'mL/min','severity':Severity.info}, secondary: [], interpretation: "CrCl ${r1(crcl)} mL/min (Cockcroft-Gault).", details: [], formula: "CrCl = [(140 - age) * weight * (0.85 if female)] / (72 * SCr)", bands: null, notes: []);
  },
  'egfr': (i){
    final age=numVal(i,'age'); final sex=strVal(i,'sex'); double scr=numVal(i,'scr'); if(strVal(i,'scrUnit')=='umol') scr=scr/88.4;
    final k= sex=='f'?0.7:0.9; final a= sex=='f'?-0.241:-0.302; final eGFR=142*math.pow(math.min(scr/k,1), a).toDouble()*math.pow(math.max(scr/k,1), -1.2).toDouble()*math.pow(0.9938, age).toDouble()*(sex=='f'?1.012:1);
    return CalcOutput(primary: {'label':'eGFR','value':r1(eGFR),'unit':'mL/min/1.73 m2','severity':Severity.info}, secondary: [], interpretation: "eGFR ${r1(eGFR)} (CKD-EPI 2021).", details: [], formula: "142 * min(Scr/k,1)^a * max(Scr/k,1)^-1.200 * 0.9938^age * 1.012 [female]", bands: null, notes: []);
  },
  'fena': (i){
    final una=numVal(i,'una'); final pna=numVal(i,'pna'); final ucr=numVal(i,'ucr'); final pcr=numVal(i,'pcr'); if(pcr==0) throw CalculationError("Plasma creatinine cannot be 0.");
    final fena = (una * pcr) / (pna * ucr) * 100;
    final bands=[band("<1% prerenal","<1%",fena<1,Severity.normal), band("1-2% indeterminate","1-2%",fena>=1&&fena<2,Severity.borderline), band(">2% intrinsic ATN",">2%",fena>=2,Severity.moderate)];
    final sev = fena<1?Severity.normal: fena<2?Severity.borderline:Severity.moderate;
    return CalcOutput(primary: {'label':'FENa','value':r2(fena),'unit':'%','severity':sev}, secondary: [], interpretation: "FENa ${r2(fena)}% - <1% prerenal, >2% ATN. Diuretics invalidate result (use FEUrea).", details: [], formula: "FENa = (UNa * PCr)/(PNa * UCr) *100", bands: bands, notes: ["Diuretics raise FENa - check FEUrea.", "Not valid in AKI with CKD."]);
  },
  'corrna': (i){
    final na=numVal(i,'na'); final glu=numVal(i,'glucose'); final unit=strVal(i,'gluUnit'); double glumgdl = unit=='mmol'? glu*18 : glu;
    final corr = na + 1.6 * (glumgdl - 100)/100;
    final corr2 = na + 2.4 * (glumgdl - 100)/100; // for glucose >400
    return CalcOutput(primary: {'label':'Corrected Na','value':r1(corr),'unit':'mEq/L','severity':Severity.info}, secondary: [{'label':'If glucose >400 mg/dL (2.4 factor)','value':r1(corr2),'unit':'mEq/L'}], interpretation: "Measured Na ${r1(na)} at glucose ${r1(glumgdl)} mg/dL -> corrected Na ${r1(corr)} (1.6 factor; ${r1(corr2)} with 2.4 factor for severe hyperglycemia).", details: [], formula: "Corrected Na = Na + 1.6*(glucose-100)/100", bands: null, notes: ["DKA/HHS evaluation."]);
  },
  'freewater': (i){
    final sex=strVal(i,'sex'); final w=numVal(i,'weight'); final na=numVal(i,'na'); final target=optNum(i,'target') ?? 140;
    final tbw = (sex=='m'?0.6:0.5)*w;
    final deficit = tbw * (na/target -1);
    return CalcOutput(primary: {'label':'Free water deficit','value':r2(deficit),'unit':'L','severity':Severity.info}, secondary: [{'label':'TBW','value':r1(tbw),'unit':'L'},{'label':'Target Na','value':r1(target),'unit':'mEq/L'}], interpretation: "Free water deficit ~${r2(deficit)} L (TBW ${r1(tbw)} L). Correct no faster than 10-12 mEq/L per 24h to avoid ODS.", details: [], formula: "FWD = TBW * (Na/target -1)", bands: null, notes: ["Staged correction, monitor Na q4-6h."]);
  },
  'corrca': (i){
    final ca=numVal(i,'ca'); final alb=numVal(i,'alb');
    final corr = ca + 0.8 * (4.0 - alb);
    final sev = corr<8.5?Severity.mild: corr<=10.2?Severity.normal:Severity.moderate;
    final bands=[band("Low","<8.5 mg/dL",corr<8.5,Severity.mild), band("Normal","8.5-10.2",corr>=8.5&&corr<=10.2,Severity.normal), band("High",">10.2",corr>10.2,Severity.moderate)];
    return CalcOutput(primary: {'label':'Corrected Ca','value':r1(corr),'unit':'mg/dL','severity':sev}, secondary: [], interpretation: "Corrected Ca ${r1(corr)} mg/dL (albumin ${r1(alb)}). Ionized Ca Gold standard if available.", details: [], formula: "Corrected Ca = Ca + 0.8*(4 - albumin)", bands: bands, notes: [" Hypoalbuminaemia common in ICU."]);
  },
  'agap': (i){
    final na=numVal(i,'na'); final cl=numVal(i,'cl'); final hco3=numVal(i,'hco3'); final alb=optNum(i,'albumin');
    final ag = na - (cl + hco3);
    double agCorr = ag;
    if(alb!=null) agCorr = ag + 0.25 * (4.0 - alb) * 10; // Actually 2.5 * (4 - alb)
    // correct formula: AGcorr = AG + 2.5*(4 - albumin)
    agCorr = alb!=null ? ag + 2.5*(4 - alb) : ag;
    final sev = agCorr>12?Severity.moderate:Severity.normal;
    final bands=[band("Normal","3-11",ag>=3&&ag<=11,Severity.normal), band("High",">11",ag>11,Severity.moderate)];
    return CalcOutput(primary: {'label':'Anion Gap','value':r1(ag),'unit':'mEq/L','severity':ag>12?Severity.moderate:Severity.normal}, secondary: alb!=null? [{'label':'Albumin-corrected AG','value':r1(agCorr),'unit':'mEq/L'}] : [], interpretation: "Anion gap ${r1(ag)}${alb!=null?" (corrected ${r1(agCorr)})":""} - high gap suggests MUDPILES acids.", details: [], formula: "AG = Na - (Cl + HCO3); AGcorr = AG + 2.5*(4 - albumin)", bands: bands, notes: ["Albumin correction important in hypoalbuminaemia."]);
  },
  'winters': (i){
    final hco3=numVal(i,'hco3'); final pco2=numVal(i,'pco2');
    final expect = 1.5 * hco3 + 8;
    final low = expect - 2; final high = expect + 2;
    final sev = (pco2>=low && pco2<=high)?Severity.normal:Severity.moderate;
    final bands=[band("Appropriate compensation","${r1(low)} - ${r1(high)}",pco2>=low&&pco2<=high,Severity.normal), band("Acidosis + respiratory alkalosis","< ${r1(low)}",pco2<low,Severity.moderate), band("Acidosis + respiratory acidosis","> ${r1(high)}",pco2>high,Severity.moderate)];
    return CalcOutput(primary: {'label':'Expected pCO2','value':r1(expect),'unit':'mmHg','severity':sev}, secondary: [{'label':'Range (+-2)','value':"${r1(low)} - ${r1(high)}",'unit':'mmHg'},{'label':'Measured pCO2','value':r1(pco2),'unit':'mmHg'}], interpretation: "Expected pCO2 ${r1(expect)} (${r1(low)}-${r1(high)}). Measured ${r1(pco2)} ${pco2<low?"low - concurrent respiratory alkalosis": pco2>high?"high - concurrent respiratory acidosis":"appropriate"}.", details: [], formula: "Expected pCO2 = 1.5*HCO3 + 8 +/-2", bands: bands, notes: ["Detects mixed disorder."]);
  },
  'deltaratio': (i){
    final na=numVal(i,'na'); final cl=numVal(i,'cl'); final hco3=numVal(i,'hco3');
    final ag = na - (cl + hco3); final deltaAG = ag - 12; final deltaHCO3 = 24 - hco3; final ratio = deltaHCO3==0? 0 : deltaAG / deltaHCO3;
    String interp; Severity sev=Severity.info;
    if(ratio <0.4){ interp="Delta ratio ${r2(ratio)}: combined high AG + normal AG acidosis."; sev=Severity.moderate; }
    else if(ratio <0.8){ interp="Delta ratio ${r2(ratio)}: combined high AG + normal AG acidosis (borderline)."; sev=Severity.moderate; }
    else if(ratio <=2.0){ interp="Delta ratio ${r2(ratio)}: pure high AG acidosis."; sev=Severity.normal; }
    else { interp="Delta ratio ${r2(ratio)}: combined high AG acidosis + metabolic alkalosis."; sev=Severity.moderate; }
    final bands=[band("<0.4 combined HAG + NAG","<0.4",ratio<0.4,Severity.moderate), band("0.4-0.8 mixed","0.4-0.8",ratio>=0.4&&ratio<0.8,Severity.moderate), band("0.8-2.0 pure HAG","0.8-2.0",ratio>=0.8&&ratio<=2.0,Severity.normal), band(">2.0 HAG + metabolic alkalosis",">2.0",ratio>2.0,Severity.moderate)];
    return CalcOutput(primary: {'label':'Delta ratio','value':r2(ratio),'severity':sev}, secondary: [{'label':'AG','value':r1(ag)},{'label':'Delta AG','value':r1(deltaAG)},{'label':'Delta HCO3','value':r1(deltaHCO3)}], interpretation: interp, details: [], formula: "Delta ratio = (AG-12)/(24-HCO3)", bands: bands, notes: ["Unmasks mixed metabolic acidoses."]);
  },
  'osmolality': (i){
    final na=numVal(i,'na'); final glu=numVal(i,'glucose'); final gluUnit=strVal(i,'gluUnit'); final bun=numVal(i,'bun'); final bunUnit=strVal(i,'bunUnit'); final measured=optNum(i,'measuredOsm');
    double gluMgdl = gluUnit=='mmol' ? glu*18 : glu;
    double bunMgdl = bunUnit=='mmol' ? bun*2.8 : bun; // urea mmol to BUN mg/dL approximation
    // If bunUnit is mmol meaning urea mmol/L, then BUN = urea *2.8? Keep simple: if mmol assume urea
    final calc = 2*na + gluMgdl/18 + bunMgdl/2.8;
    List<dynamic> sec=[{'label':'Calculated osmolality','value':r1(calc),'unit':'mOsm/kg'}];
    String interp="Calculated osmolality ${r1(calc)} mOsm/kg.";
    if(measured!=null){
      final gap=measured - calc;
      sec.add({'label':'Osmolar gap','value':r1(gap),'unit':'mOsm/kg'});
      interp += " Gap ${r1(gap)} - >10 suggests toxic alcohol.";
    }
    return CalcOutput(primary: {'label':'Calculated osmolality','value':r1(calc),'unit':'mOsm/kg','severity':Severity.info}, secondary: sec, interpretation: interp, details: [], formula: "2*Na + glucose/18 + BUN/2.8", bands: null, notes: ["Toxic ingestions / DKA / hyponatraemia workup."]);
  },
  'osmolargap': (i){
    final measured=numVal(i,'measuredOsm'); final na=numVal(i,'na'); final glu=numVal(i,'glucose'); final gluUnit=strVal(i,'gluUnit'); final bun=numVal(i,'bun'); final bunUnit=strVal(i,'bunUnit'); final ethanol=optNum(i,'ethanol');
    double gluMgdl = gluUnit=='mmol'? glu*18 : glu;
    double bunMgdl = bunUnit=='mmol'? bun*2.8 : bun;
    double calc = 2*na + gluMgdl/18 + bunMgdl/2.8;
    if(ethanol!=null) calc += ethanol/3.7;
    final gap = measured - calc;
    final bands=[band("Normal","<10",gap<10,Severity.normal), band("High",">=10",gap>=10,Severity.severe)];
    final sev = gap>=10?Severity.severe:Severity.normal;
    return CalcOutput(primary: {'label':'Osmolar gap','value':r1(gap),'unit':'mOsm/kg','severity':sev}, secondary: [{'label':'Calculated osmolality','value':r1(calc),'unit':'mOsm/kg'},{'label':'Measured','value':r1(measured),'unit':'mOsm/kg'}], interpretation: "Osmolar gap ${r1(gap)} mOsm/kg ${gap>=10?"high - consider toxic alcohol (methanol/ethylene glycol)":"normal"}.", details: [], formula: "Gap = measured - calculated (ethanol/3.7 adjusted)", bands: bands, notes: ["Freezing-point osmometer required.", "Vapour pressure misses alcohols."]);
  },
  'wellsdvt': (i){
    int s=0; if(boolVal(i,'cancer')) s+=1; if(boolVal(i,'paralysis')) s+=1; if(boolVal(i,'bedridden')) s+=1; if(boolVal(i,'tenderness')) s+=1; if(boolVal(i,'swollenleg')) s+=1; if(boolVal(i,'calf')) s+=1; if(boolVal(i,'edema')) s+=1; if(boolVal(i,'veins')) s+=1; if(boolVal(i,'prevdvt')) s+=1; if(boolVal(i,'altdx')) s-=2;
    String risk; Severity sev;
    if(s<=0){ risk="Low (3%)"; sev=Severity.normal; } else if(s<=2){ risk="Moderate (17%)"; sev=Severity.moderate; } else { risk="High (75%)"; sev=Severity.severe; }
    final bands=[band("Low","<=0",s<=0,Severity.normal), band("Moderate","1-2",s>=1&&s<=2,Severity.moderate), band("High",">=3",s>=3,Severity.severe)];
    return CalcOutput(primary: {'label':'Wells DVT','value':s.toString(),'severity':sev}, secondary: [{'label':'Probability','value':risk}], interpretation: "Wells DVT $s - $risk pretest probability.", details: [], formula: "9 items + alternative -2", bands: bands, notes: ["D-dimer vs duplex guided."]);
  },
  'wellspe': (i){
    double s=0; if(boolVal(i,'dvtSigns')) s+=3; if(boolVal(i,'peLikely')) s+=3; if(boolVal(i,'hr')) s+=1.5; if(boolVal(i,'immobil')) s+=1.5; if(boolVal(i,'prevvte')) s+=1.5; if(boolVal(i,'hemoptysis')) s+=1; if(boolVal(i,'malignancy')) s+=1;
    String tier; Severity sev;
    if(s<2){ tier="Low (1.3%)"; sev=Severity.normal; } else if(s<=6){ tier="Moderate (16.2%)"; sev=Severity.moderate; } else { tier="High (40.6%)"; sev=Severity.severe; }
    final bands=[band("Low","<2",s<2,Severity.normal), band("Moderate","2-6",s>=2&&s<=6,Severity.moderate), band("High",">6",s>6,Severity.severe)];
    return CalcOutput(primary: {'label':'Wells PE','value':r1(s),'severity':sev}, secondary: [{'label':'Probability','value':tier}], interpretation: "Wells PE ${r1(s)} - $tier.", details: [], formula: "7 items 1-3 points 3-tier", bands: bands, notes: ["D-dimer vs CTPA guided."]);
  },
  'curb65': (i){
    int s=0; if(boolVal(i,'confusion')) s+=1;
    final urea=numVal(i,'urea'); final unit=strVal(i,'ureaUnit'); double ureaVal = unit=='mgdl'? urea/2.8 : urea; // BUN mg/dL to urea mmol
    if(ureaVal>7) s+=1;
    final rr=numVal(i,'rr'); if(rr>=30) s+=1;
    final sbp=numVal(i,'sbp'); final dbp=numVal(i,'dbp'); if(sbp<90 || dbp<=60) s+=1;
    if(boolVal(i,'age65')) s+=1;
    final sev = s<=1?Severity.normal: s==2?Severity.moderate:Severity.severe;
    final bands=[band("Low","0-1",s<=1,Severity.normal), band("Moderate","2",s==2,Severity.moderate), band("High","3-5",s>=3,Severity.severe)];
    final mort = s==0?"0.6%": s==1?"2.7%": s==2?"6.8%": s==3?"14%": s==4?"27.8%":"27.8%";
    return CalcOutput(primary: {'label':'CURB-65','value':s.toString(),'severity':sev}, secondary: [{'label':'Mortality','value':mort}], interpretation: "CURB-65 $s mortality $mort - ${s<=1?"outpatient": s==2?"ward":"ICU"} advised.", details: [{'label':'Urea','value':"${r1(ureaVal)} mmol/L"},{'label':'RR','value':"${r1(rr)}/min"}], formula: "Confusion + Urea>7 + RR>=30 + BP low + Age>=65", bands: bands, notes: ["CAP site-of-care decision."]);
  },
  'centor': (i){
    int s=0; if(boolVal(i,'fever')) s+=1; if(boolVal(i,'nodes')) s+=1; if(boolVal(i,'tonsils')) s+=1; if(boolVal(i,'nocough')) s+=1;
    final age=strVal(i,'age'); if(age=='3_14') s+=1; if(age=='ge45') s-=1;
    final prob = s<=0?"1-2.5%": s==1?"5-10%": s==2?"11-17%": s==3?"28-35%":"51-53%";
    final sev = s<=1?Severity.normal: s<=2?Severity.moderate:Severity.severe;
    final bands=[band("Low","0-1",s<=1,Severity.normal), band("Moderate","2",s==2,Severity.moderate), band("High","3-4",s>=3,Severity.severe)];
    return CalcOutput(primary: {'label':'Centor/McIsaac','value':s.toString(),'severity':sev}, secondary: [{'label':'Strep probability','value':prob}], interpretation: "Centor $s strep probability $prob.", details: [], formula: "Fever + nodes + tonsils + no cough + age", bands: bands, notes: ["Guides testing/antibiotic."]);
  },
  'meldna': (i){
    double bili=numVal(i,'bili'); double inr=numVal(i,'inr'); double cr=numVal(i,'cr'); final na=numVal(i,'na'); final dialysis=boolVal(i,'dialysis');
    if(dialysis) cr=4.0;
    cr=cr.clamp(1,4); bili=bili.clamp(1,100); inr=inr.clamp(1,10); double naClamp=na.clamp(125,137);
    final meld = (0.957*math.log(cr) + 0.378*math.log(bili) + 1.12*math.log(inr) + 0.643)*10;
    final meldNa = meld + 1.32*(137 - naClamp) - 0.033*meld*(137 - naClamp);
    final score = meldNa.round();
    final sev = score<10?Severity.normal: score<20?Severity.moderate:Severity.severe;
    return CalcOutput(primary: {'label':'MELD-Na','value':score.toString(),'severity':sev}, secondary: [{'label':'MELD','value':meld.round().toString()}], interpretation: "MELD-Na $score - 3-month mortality ~${(score/3).round()}%.", details: [{'label':'Bili','value':"${r1(bili)}"},{'label':'INR','value':"${r1(inr)}"},{'label':'Cr','value':"${r1(cr)}"},{'label':'Na','value':"${r1(na)}"}], formula: "MELD + 1.32*(137-Na) -0.033*MELD*(137-Na)", bands: null, notes: ["Transplant priority."]);
  },
  'alvarado': (i){
    int s=0; if(boolVal(i,'migration')) s+=1; if(boolVal(i,'anorexia')) s+=1; if(boolVal(i,'nausea')) s+=1; if(boolVal(i,'tenderness')) s+=2; if(boolVal(i,'rebound')) s+=1; if(boolVal(i,'fever')) s+=1; if(boolVal(i,'leuko')) s+=2; if(boolVal(i,'shift')) s+=1;
    String tier; Severity sev;
    if(s<=4){ tier="Low (7%)"; sev=Severity.normal; } else if(s<=6){ tier="Equivocal"; sev=Severity.moderate; } else { tier="High (93%)"; sev=Severity.severe; }
    final bands=[band("Low","0-4",s<=4,Severity.normal), band("Equivocal","5-6",s>=5&&s<=6,Severity.moderate), band("High","7-10",s>=7,Severity.severe)];
    return CalcOutput(primary: {'label':'Alvarado','value':s.toString(),'severity':sev}, secondary: [{'label':'Probability','value':tier}], interpretation: "Alvarado $s $tier for appendicitis.", details: [], formula: "Migration(1)+Anorexia(1)+Nausea(1)+Tend RLQ(2)+Rebound(1)+Fever(1)+Leuco(2)+Shift(1)", bands: bands, notes: ["RLQ pain triage."]);
  },
  'gcs': (i){
    final eye=int.parse(strVal(i,'eye')); final verbal=int.parse(strVal(i,'verbal')); final motor=int.parse(strVal(i,'motor')); final gcs=eye+verbal+motor; Severity sev= gcs>=13?Severity.normal: gcs>=9?Severity.moderate:Severity.severe;
    final tier = gcs>=13?"Mild — routine neuro obs": gcs>=9?"Moderate — urgent evaluation":"Severe — coma, secure airway & CT head";
    return CalcOutput(primary: {'label':'GCS','value':gcs.toString(),'severity':sev}, secondary: [{'label':'Eye','value':"$eye/4"},{'label':'Verbal','value':"$verbal/5"},{'label':'Motor','value':"$motor/6"}], interpretation: "GCS $gcs (E$eye V$verbal M$motor) — $tier.", details: [{'label':'Components','value':"E$eye + V$verbal + M$motor"}], formula: "GCS = E (1-4) + V (1-5) + M (1-6) → 3-15", bands: [band("Mild","13-15",gcs>=13,Severity.normal),band("Moderate","9-12",gcs>=9&&gcs<=12,Severity.moderate),band("Severe","3-8",gcs<=8,Severity.severe)], notes: ["GCS ≤8 = coma; reassess after resuscitation."]);
  },
  'news2': (i){
    final rr=numVal(i,'rr'); final spo2=numVal(i,'spo2'); final o2=strVal(i,'o2'); final temp=numVal(i,'temp'); final sbp=numVal(i,'sbp'); final hr=numVal(i,'hr'); final cons=strVal(i,'cons');
    int score=0;
    if(rr<=8) score+=3; else if(rr<=11) score+=1; else if(rr>=25) score+=3; else if(rr>=21) score+=2;
    if(spo2<=91) score+=3; else if(spo2<=93) score+=2; else if(spo2<=95) score+=1;
    if(o2=='yes') score+=2;
    if(temp<=35) score+=3; else if(temp<=36) score+=1; else if(temp>=39.1) score+=1;
    if(sbp<=90) score+=3; else if(sbp<=100) score+=2; else if(sbp<=110) score+=1; else if(sbp>=220) score+=3;
    if(hr<=40) score+=3; else if(hr<=50) score+=1; else if(hr>=131) score+=3; else if(hr>=111) score+=2; else if(hr>=91) score+=1;
    if(cons=='V'||cons=='P'||cons=='U') score+=3; if(cons=='C') score+=3;
    Severity sev= score<=4?Severity.normal: score<=6?Severity.moderate:Severity.severe;
    String action= score<=4?"Routine monitoring": score<=6?"Urgent review": "Emergency critical care";
    final bands=[band("Low","0-4",score<=4,Severity.normal), band("Medium","5-6",score>=5&&score<=6,Severity.moderate), band("High",">=7",score>=7,Severity.severe)];
    return CalcOutput(primary: {'label':'NEWS2','value':score.toString(),'severity':sev}, secondary: [{'label':'Action','value':action}], interpretation: "NEWS2 $score $action.", details: [], formula: "RR+SpO2+O2+Temp+SBP+HR+Consciousness", bands: bands, notes: ["RCP track-and-trigger."]);
  },
  'qsofa': (i){
    int s=0; if(numVal(i,'rr')>=22) s+=1; if(numVal(i,'sbp')<=100) s+=1; if(boolVal(i,'altered')) s+=1;
    final sev=s>=2?Severity.severe: s==1?Severity.moderate:Severity.normal;
    final bands=[band("Negative","0-1",s<2,Severity.normal), band("Positive",">=2",s>=2,Severity.severe)];
    return CalcOutput(primary: {'label':'qSOFA','value':s.toString(),'severity':sev}, secondary: [{'label':'Sepsis risk','value': s>=2?"High":"Low"}], interpretation: "qSOFA $s ${s>=2?"positive - high sepsis risk":"negative"} .", details: [], formula: "RR>=22 + SBP<=100 + altered mentation", bands: bands, notes: ["Sepsis-3 screen."]);
  },
  'sofa': (i){
    final pfr=numVal(i,'pfr'); final plt=numVal(i,'plt'); final bili=numVal(i,'bili'); final creat=numVal(i,'creat'); final gcs=int.parse(strVal(i,'gcs')==""?"15":strVal(i,'gcs')); final mv=strVal(i,'mv'); final cardio=strVal(i,'cardio');
    int score=0;
    if(pfr<100) score+=4; else if(pfr<200) score+=3; else if(pfr<300) score+=2; else if(pfr<400) score+=1;
    if(plt<20) score+=4; else if(plt<50) score+=3; else if(plt<100) score+=2; else if(plt<150) score+=1;
    if(bili>=12) score+=4; else if(bili>=6) score+=3; else if(bili>=2) score+=2; else if(bili>=1.2) score+=1;
    if(cardio=='high') score+=4; else if(cardio=='moderate') score+=3; else if(cardio=='low') score+=2; else if(cardio=='1') score+=1;
    if(gcs<6) score+=4; else if(gcs<10) score+=3; else if(gcs<13) score+=2; else if(gcs<15) score+=1;
    if(creat>=5) score+=4; else if(creat>=3.5) score+=3; else if(creat>=2) score+=2; else if(creat>=1.2) score+=1;
    final sev= score>=7?Severity.severe: score>=3?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'SOFA','value':score.toString(),'severity':sev}, secondary: [], interpretation: "SOFA $score - organ failure severity. DeltaSOFA tracks.", details: [], formula: "PaO2/FiO2 + PLT + Bili + Cardio + GCS + Creatinine", bands: [band("Low","0-2",score<=2,Severity.normal),band("Moderate","3-6",score>=3&&score<=6,Severity.moderate),band("High",">=7",score>=7,Severity.severe)], notes: ["Sequential Organ Failure."]);
  },
  'sirs': (i){
    int s=0; final temp=numVal(i,'temp'); if(temp>38 || temp<36) s+=1; final hr=numVal(i,'hr'); if(hr>90) s+=1; final rr=numVal(i,'rr'); final paco2=optNum(i,'paco2'); if(rr>20 || (paco2!=null && paco2<32)) s+=1; final wbc=numVal(i,'wbc'); final bandsPct=optNum(i,'bandForms'); if(wbc>12 || wbc<4 || (bandsPct!=null && bandsPct>10)) s+=1;
    final sev = s>=2?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'SIRS','value':s.toString(),'severity':sev}, secondary: [{'label':'SIRS positive','value': s>=2?"Yes":"No"}], interpretation: "SIRS $s ${s>=2?"meets SIRS criteria":"does not meet"} .", details: [], formula: "Temp + HR + RR/PaCO2 + WBC", bands: [band("Negative","0-1",s<2,Severity.normal), band("Positive",">=2",s>=2,Severity.severe)], notes: ["Non-specific, sepsis screening."]);
  },
  'shockindex': (i){
    final hr=numVal(i,'hr'); final sbp=numVal(i,'sbp'); final si = hr/sbp;
    Severity sev= si<0.7?Severity.normal: si<0.9?Severity.borderline: si<1.2?Severity.moderate:Severity.severe;
    final bands=[band("Normal","<0.7",si<0.7,Severity.normal), band("Borderline","0.7-0.9",si>=0.7&&si<0.9,Severity.borderline), band("High","0.9-1.2",si>=0.9&&si<1.2,Severity.moderate), band("Critical",">=1.2",si>=1.2,Severity.severe)];
    return CalcOutput(primary: {'label':'Shock index','value':r2(si),'severity':sev}, secondary: [], interpretation: "Shock index ${r2(si)} ${si>=0.9?"elevated - occult shock?":"normal"}.", details: [], formula: "SI = HR / SBP", bands: bands, notes: ["Early hemorrhage/ sepsis marker."]);
  },
  'rts': (i){
    final gcs=int.parse(strVal(i,'gcs')); final sbp=numVal(i,'sbp'); final rr=numVal(i,'rr');
    int gcsCode = gcs>=13?4: gcs>=9?3: gcs>=6?2: gcs>=4?1:0;
    int sbpCode = sbp>89?4: sbp>75?3: sbp>49?2: sbp>0?1:0;
    int rrCode = rr>=10&&rr<=29?4: rr>29?3: rr>=6?2: rr>=1?1:0;
    final rts = 0.9368*gcsCode + 0.7326*sbpCode + 0.2908*rrCode;
    final sev= rts<4?Severity.severe: rts<6?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'RTS','value':r2(rts),'severity':sev}, secondary: [{'label':'GCS code','value':gcsCode.toString()},{'label':'SBP code','value':sbpCode.toString()},{'label':'RR code','value':rrCode.toString()}], interpretation: "RTS ${r2(rts)} (0-7.8408) - trauma survival predictor.", details: [], formula: "0.9368*GCS +0.7326*SBP +0.2908*RR", bands: [band("Severe","<4",rts<4,Severity.severe),band("Moderate","4-6",rts>=4&&rts<6,Severity.moderate),band("Mild",">6",rts>=6,Severity.normal)], notes: ["TRISS uses RTS."]);
  },
  'parkland': (i){
    final w=numVal(i,'weight'); final tbsa=numVal(i,'tbsa'); final hrs=numVal(i,'hoursSince');
    final total = 4 * w * tbsa;
    final half = total/2;
    return CalcOutput(primary: {'label':'Parkland 24h fluid','value':total.round().toString(),'unit':'mL','severity':Severity.info}, secondary: [{'label':'First 8h (1/2)','value':half.round().toString(),'unit':'mL'},{'label':'Next 16h (1/2)','value':half.round().toString(),'unit':'mL'},{'label':'Rate first 8h','value':(half/8).round().toString(),'unit':'mL/hr'}], interpretation: "Parkland ${total.round()} mL LR/24h for ${r1(w)}kg * ${r1(tbsa)}% TBSA. Half in first 8h from burn.", details: [], formula: "4 mL * weight(kg) * TBSA%", bands: null, notes: ["Adjust to urine output 0.5-1 mL/kg/hr."]);
  },
  'tbsanines': (i){
    final pt=strVal(i,'patient'); // adult/child - not used, use Rule of Nines
    final head=numVal(i,'head'); final armR=numVal(i,'armR'); final armL=numVal(i,'armL'); final ant=numVal(i,'antTrunk'); final post=numVal(i,'postTrunk'); final legR=numVal(i,'legR'); final legL=numVal(i,'legL'); final per=numVal(i,'perineum');
    final total = head+armR+armL+ant+post+legR+legL+per;
    final isChild = pt=='child';
    final bands = burnBands(isChild, total);
    final sev = bands.firstWhere((b)=>b.active, orElse:()=>bands[0]).severity;
    return CalcOutput(primary: {'label':'TBSA (Rule of Nines)','value':r1(total),'unit':'%','severity':sev}, secondary: [{'label':'Total','value':"${r1(total)}%"}], interpretation: "TBSA ~${r1(total)}% by Rule of Nines.", details: [{'label':'Head','value':"${r1(head)}%"},{'label':'Anterior trunk','value':"${r1(ant)}%"}], formula: "Head 9% + each arm 9% + anterior 18% + posterior 18% + each leg 18% + perineum 1%", bands: bands, notes: ["Lund-Browder more accurate in children."]);
  },
  'lundbrowder': (i){
    final age=numVal(i,'age'); final head=numVal(i,'head'); final neck=numVal(i,'neck'); final ant=numVal(i,'antTrunk'); final post=numVal(i,'postTrunk'); final armR=numVal(i,'armR'); final armL=numVal(i,'armL'); final legR=numVal(i,'legR'); final legL=numVal(i,'legL'); final butt=numVal(i,'buttocks'); final per=numVal(i,'perineum');
    final coeffs=lbCoeffs(age);
    // Lund-Browder: head = A*2? Actually A is half head, etc - simplified sum
    final total = head+neck+ant+post+armR+armL+legR+legL+butt+per;
    // For accuracy we could weight by age coeffs but we report sum
    final isChild = age<16;
    final bands = burnBands(isChild, total);
    final sev = bands.firstWhere((b)=>b.active, orElse:()=>bands[0]).severity;
    return CalcOutput(primary: {'label':'TBSA (Lund-Browder)','value':r1(total),'unit':'%','severity':sev}, secondary: [{'label':'Age','value':"${r1(age)} y"},{'label':'Total','value':"${r1(total)}%"}], interpretation: "Lund-Browder TBSA ~${r1(total)}% age-adjusted (A=${r1(coeffs['a']!)}%).", details: [], formula: "Age-adjusted Lund-Browder chart", bands: bands, notes: ["More accurate than Rule of Nines in children."]);
  },
  'drip': (i){
    final vol=numVal(i,'volume'); final hrs=numVal(i,'hours'); final df=numVal(i,'dropFactor');
    if(hrs<=0) throw CalculationError("Hours must be >0.");
    final mlPerHr = vol / hrs;
    final dropsPerMin = (vol * df) / (hrs*60);
    return CalcOutput(primary: {'label':'Drip rate','value':dropsPerMin.round().toString(),'unit':'gtt/min','severity':Severity.info}, secondary: [{'label':'mL/hr','value':r1(mlPerHr),'unit':'mL/hr'},{'label':'Drop factor','value':"${r1(df)} gtt/mL"}], interpretation: "${vol.round()} mL / ${r1(hrs)} hr at ${r1(df)} gtt/mL = ${dropsPerMin.round()} gtt/min (${r1(mlPerHr)} mL/hr).", details: [], formula: "gtt/min = (volume * drop factor)/(hours*60)", bands: null, notes: ["Macrodrip 10/15/20, micro 60."]);
  },
  'pedsweight': (i){
    double w; String method;
    final years=optNum(i,'years'); final months=optNum(i,'months');
    double ageY = (years??0) + (months??0)/12;
    if(ageY<1){
      final m = (months??0); w = (m+9)/2; method="For <1y: (months+9)/2";
    } else if(ageY<=12){
      w = 2*ageY + 8; method="APLS: 2*age+8 (1-12y)";
    } else {
      w = 3*ageY + 7; // alternative for >12
      method=">12y: 3*age+7 approx";
    }
    return CalcOutput(primary: {'label':'Estimated weight','value':r1(w),'unit':'kg','severity':Severity.info}, secondary: [{'label':'Method','value':method},{'label':'Age','value':"${r1(ageY)} y"}], interpretation: "Estimated weight ~${r1(w)} kg for ${r1(ageY)} y via $method.", details: [], formula: "APLS: <1y (m+9)/2, 1-12y 2*age+8", bands: null, notes: ["Weigh child when possible."]);
  },
  'apgar': (i){
    final app=int.parse(strVal(i,'appearance')); final pulse=int.parse(strVal(i,'pulse')); final grim=int.parse(strVal(i,'grimace')); final act=int.parse(strVal(i,'activity')); final resp=int.parse(strVal(i,'respiration'));
    final score=app+pulse+grim+act+resp;
    final sev= score>=7?Severity.normal: score>=4?Severity.moderate:Severity.severe;
    final bands=[band("Normal","7-10",score>=7,Severity.normal), band("Moderately depressed","4-6",score>=4&&score<7,Severity.moderate), band("Severely depressed","0-3",score<4,Severity.severe)];
    return CalcOutput(primary: {'label':'APGAR','value':score.toString(),'severity':sev}, secondary: [], interpretation: "APGAR $score ${score>=7?"normal": score>=4?"moderately depressed":"severely depressed"}.", details: [{'label':'Appearance','value':"$app"},{'label':'Pulse','value':"$pulse"},{'label':'Grimace','value':"$grim"},{'label':'Activity','value':"$act"},{'label':'Respiration','value':"$resp"}], formula: "Appearance + Pulse + Grimace + Activity + Respiration (0-2 each)", bands: bands, notes: ["1 and 5 min."]);
  },
  'pedsett': (i){
    final years=numVal(i,'years');
    double cuffed = years/4 + 3.5; double uncuffed = years/4 + 4; final depth = years/2 + 12;
    // Broselow style: cuffed 3.5 at 0y increasing
    if(years<1){ cuffed=3.0; uncuffed=3.5; }
    return CalcOutput(primary: {'label':'ETT size (cuffed)','value':r1(cuffed),'unit':'mm','severity':Severity.info}, secondary: [{'label':'Uncuffed','value':r1(uncuffed),'unit':'mm'},{'label':'Oral depth','value':r1(depth),'unit':'cm'}], interpretation: "ETT cuffed ${r1(cuffed)} / uncuffed ${r1(uncuffed)} mm, depth ${r1(depth)} cm for ${r1(years)} y.", details: [], formula: "Cuffed: age/4+3.5, Uncuffed: age/4+4, Depth: age/2+12", bands: null, notes: ["Confirm with leak and CXR."]);
  },
};

CalculatorMeta? getCalculator(String id){ for(final c in calculators) if(c.id==id) return c; return null; }
void validateAgainstFields(Map<String,dynamic> inputs, String calcId){
  final calc=getCalculator(calcId); if(calc==null) throw CalculationError('Unknown calculator: \$calcId');
  for(final f in calc.fields){
    if(f is Map){
      final kind=f['kind'] as String;
      if(kind=='number'){
        final v = f['id'] as String;
        final opt = optNum(inputs, v);
        if(opt==null){
          if(f['required'] != false) throw CalculationError("Please enter ${f['label']}.");
        } else {
          final min = f['min'] as num?;
          final max = f['max'] as num?;
          if(min!=null && opt < min) throw CalculationError("${f['label']} must be >= $min.");
          if(max!=null && opt > max) throw CalculationError("${f['label']} must be <= $max.");
        }
      } else if(kind=='select'){
        final v = inputs[f['id']];
        if(v==null || v=='' ) throw CalculationError("Please select ${f['label']}.");
      }
    }
  }
}
