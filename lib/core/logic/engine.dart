// GENERATED engine - port of src/lib/clinical/engine.ts
import 'dart:math' as math;
import '../models/types.dart';
import '../utils/calc_helpers.dart';
import '../data/registry.dart';


// Shared helpers
/// APLS weight estimate (kg) from age in months.
double apls(int months) => months < 12 ? 0.5*months + 4 : months < 72 ? 2*(months/12) + 8 : 3*(months/12) + 7;
/// Endotracheal tube size (mm) and oral depth (cm) for age. Age-formula sizes start at 2 years.
({double cuffed, double uncuffed, double depth}) ettForAge(double years) {
  if (years < 1) return (cuffed: 3.0, uncuffed: 3.5, depth: 10);
  if (years < 2) return (cuffed: 3.5, uncuffed: 4.0, depth: 11);
  double half(double v) => (v*2).round()/2;
  return (cuffed: half(years/4 + 3.5), uncuffed: half(years/4 + 4), depth: years/2 + 12);
}
DateTime realDate(double y, double m, double d, String what) {
  final t = DateTime.utc(y.toInt(), m.toInt(), d.toInt());
  if (t.month != m.toInt() || t.day != d.toInt()) throw CalculationError("The $what date does not exist - check day and month.");
  return t;
}
String dmy(DateTime t) => "${t.day.toString().padLeft(2,'0')}/${t.month.toString().padLeft(2,'0')}/${t.year}";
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
  final engine = engines[id]; if(engine==null) throw CalculationError('No engine for calculator: $id'); return engine(i);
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
      return CalcOutput(primary: {'label':'Dosing weight (actual, no adjustment)','value':r1(actual),'unit':'kg','severity':Severity.info}, secondary: [{'label':'IBW (Devine)','value':r1(ibw),'unit':'kg'},{'label':'Actual weight','value':r1(actual),'unit':'kg'}], interpretation: "Actual weight (${r1(actual)} kg) is at or below IBW (${r1(ibw)} kg) - no correction needed. Dose on actual weight.", details: [{'label':'Rule','value':"AdjBW applies when actual > IBW"}], formula: "AdjBW = IBW + 0.4 * (actual - IBW)", bands: null, notes: ["This result is informational - no correction was needed."]);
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
    final none = score==0 || (female && score==1); // female sex alone is not an indication
    if(none) rec="No anticoagulation recommended${female?" (female sex alone does not count)":""}.";
    else if(score < oacThresh){ sev=Severity.borderline; rec="Consider oral anticoagulation after discussing bleeding risk."; }
    else { sev=Severity.moderate; rec="Oral anticoagulation recommended (DOAC preferred)."; }
    return CalcOutput(primary: {'label':'CHA2DS2-VASc','value':score.toString(),'severity':sev}, secondary: [{'label':'Annual stroke risk','value':"${risk}% /year"},{'label':'Anticoagulation','value': score>=oacThresh?"Recommended": none?"Not indicated":"Consider"}], interpretation: "CHA2DS2-VASc $score annual stroke ~${risk}%. $rec", details: [{'label':'Age points','value':"$agePts"},{'label':'Sex point','value': female?"1 (female)":"0 (male)"}], formula: "Age + Sex + CHF + HTN + Stroke(x2) + Vascular + Diabetes -> 0-9", bands: null, notes: ["Assumes non-valvular AF."]);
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
    // D'Agostino 2008, general CVD, lipid model.
    final sum = female
      ? 2.32888*math.log(age) + 1.20904*math.log(tc) - 0.70833*math.log(hdl) + (bpTx?2.82263:2.76157)*math.log(sbp) + (smoker?0.52873:0) + (dm?0.69154:0)
      : 3.06117*math.log(age) + 1.12370*math.log(tc) - 0.93263*math.log(hdl) + (bpTx?1.99881:1.93303)*math.log(sbp) + (smoker?0.65451:0) + (dm?0.57367:0);
    final risk = 100*(1 - math.pow(female?0.95012:0.88936, math.exp(sum - (female?26.1931:23.9802))).toDouble());
    final bands=[band("Low","< 10%",risk<10,Severity.normal), band("Moderate","10 - 20%",risk>=10&&risk<20,Severity.moderate), band("High",">= 20%",risk>=20,Severity.severe)];
    final sev = risk<10?Severity.normal: risk<20?Severity.moderate:Severity.severe;
    return CalcOutput(primary: {'label':'10-year CVD risk','value':r1(risk),'unit':'%','severity':sev}, secondary: [], interpretation: "Framingham general CVD risk ${r1(risk)}% over 10 years (coronary disease, stroke, heart failure, peripheral arterial disease).", details: [], formula: "D'Agostino 2008 general CVD profile (lipid model)", bands: bands, notes: ["Broader endpoint than ASCVD PCE, so the figure is higher.", "Derived in ages 30-74 without prior CVD."]);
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
    final agCorr = alb!=null ? ag + 2.5*(4 - alb) : ag;
    final high = agCorr>12;
    final sev = high?Severity.moderate: agCorr<3?Severity.borderline:Severity.normal;
    final bands=[band("Low - recheck sample","< 3",agCorr<3,Severity.borderline), band("Normal","3-12",agCorr>=3&&!high,Severity.normal), band("High","> 12",high,Severity.moderate)];
    return CalcOutput(primary: {'label':alb!=null?'Anion Gap (albumin-corrected)':'Anion Gap','value':r1(agCorr),'unit':'mEq/L','severity':sev}, secondary: alb!=null? [{'label':'Uncorrected AG','value':r1(ag),'unit':'mEq/L'}] : [], interpretation: "Anion gap ${r1(ag)}${alb!=null?", corrected for albumin ${r1(agCorr)}":""} - ${high?"raised: consider lactate, ketoacidosis, renal failure and toxins (methanol, ethylene glycol, salicylate)": agCorr<3?"low: consider laboratory error, low albumin, paraprotein, lithium or bromide":"normal"}.", details: [], formula: "AG = Na - (Cl + HCO3); AGcorr = AG + 2.5*(4 - albumin)", bands: bands, notes: [if(alb==null) "Enter albumin: a low albumin can hide a raised gap.", "Reference range varies by laboratory."]);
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
    final ag = na - (cl + hco3); final deltaAG = ag - 12; final deltaHCO3 = 24 - hco3;
    final sec=[{'label':'AG','value':r1(ag)},{'label':'Delta AG','value':r1(deltaAG)},{'label':'Delta HCO3','value':r1(deltaHCO3)}];
    if(deltaAG<=0) return CalcOutput(primary: {'label':'Delta ratio','value':'Not applicable','severity':Severity.info}, secondary: sec, interpretation: "Anion gap ${r1(ag)} is not raised, so the delta ratio does not apply.${hco3<22?" A low bicarbonate with a normal gap points to normal anion gap acidosis.":""}", details: [], formula: "Delta ratio = (AG-12)/(24-HCO3)", bands: null, notes: ["Only valid with a raised anion gap; correct for albumin first."]);
    if(deltaHCO3<=0) return CalcOutput(primary: {'label':'Delta ratio','value':'Not calculable','severity':Severity.moderate}, secondary: sec, interpretation: "Anion gap ${r1(ag)} is raised but bicarbonate is not low (${r1(hco3)}): suggests high AG acidosis with metabolic alkalosis, or compensated chronic respiratory acidosis.", details: [], formula: "Delta ratio = (AG-12)/(24-HCO3)", bands: null, notes: ["Ratio is undefined when bicarbonate is 24 or above."]);
    final ratio = deltaAG / deltaHCO3;
    String interp; Severity sev;
    if(ratio <0.4){ interp="Delta ratio ${r2(ratio)}: mainly normal AG acidosis."; sev=Severity.moderate; }
    else if(ratio <0.8){ interp="Delta ratio ${r2(ratio)}: combined high AG + normal AG acidosis."; sev=Severity.moderate; }
    else if(ratio <=2.0){ interp="Delta ratio ${r2(ratio)}: pure high AG acidosis."; sev=Severity.mild; }
    else { interp="Delta ratio ${r2(ratio)}: high AG acidosis + metabolic alkalosis (or prior chronic respiratory acidosis)."; sev=Severity.moderate; }
    final bands=[band("<0.4 normal AG acidosis","<0.4",ratio<0.4,Severity.moderate), band("0.4-0.8 mixed","0.4-0.8",ratio>=0.4&&ratio<0.8,Severity.moderate), band("0.8-2.0 pure HAG","0.8-2.0",ratio>=0.8&&ratio<=2.0,Severity.mild), band(">2.0 HAG + metabolic alkalosis",">2.0",ratio>2.0,Severity.moderate)];
    return CalcOutput(primary: {'label':'Delta ratio','value':r2(ratio),'severity':sev}, secondary: sec, interpretation: interp, details: [], formula: "Delta ratio = (AG-12)/(24-HCO3)", bands: bands, notes: ["Unmasks mixed metabolic acidoses."]);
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
    cr=clamp(cr,1,4); bili=math.max(bili,1); inr=math.max(inr,1); final naC=clamp(na,125,137);
    final raw = (0.957*math.log(cr) + 0.378*math.log(bili) + 1.12*math.log(inr) + 0.643)*10;
    final meld = (raw*10).round()/10;
    // OPTN 2016: sodium only applies above MELD 11; score is capped at 40.
    final adj = meld>11 ? meld + 1.32*(137-naC) - 0.033*meld*(137-naC) : meld;
    final score = math.min(adj.round(), 40);
    final mort = score>=40?"~71 %": score>=30?"~53 %": score>=20?"~20 %": score>=10?"~6 %":"~2 %";
    final sev = score<10?Severity.normal: score<20?Severity.moderate:Severity.severe;
    final bands=[band("< 10 (~2 %)","6-9",score<10,Severity.normal),band("10-19 (~6 %)","10-19",score>=10&&score<20,Severity.moderate),band("20-29 (~20 %)","20-29",score>=20&&score<30,Severity.severe),band("30-39 (~53 %)","30-39",score>=30&&score<40,Severity.severe),band("40 (~71 %)",">= 40",score>=40,Severity.severe)];
    return CalcOutput(primary: {'label':'MELD-Na','value':score.toString(),'severity':sev}, secondary: [{'label':'MELD','value':math.min(meld.round(),40).toString()},{'label':'3-month mortality','value':mort}], interpretation: "MELD-Na $score - 3-month mortality $mort (hospitalised patients, Wiesner 2003).", details: [{'label':'Bili','value':r1(bili)},{'label':'INR','value':r2(inr)},{'label':'Cr used','value':r1(cr)},{'label':'Na used','value':r1(naC)}], formula: "MELD + 1.32*(137-Na) - 0.033*MELD*(137-Na), if MELD > 11; max 40", bands: bands, notes: ["MELD 3.0 has replaced MELD-Na for US transplant allocation since 2023.", "Mortality figures derive from the original MELD bands."]);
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
    final parts = <String,int>{
      'Respiratory rate': rr<=8?3: rr<=11?1: rr>=25?3: rr>=21?2:0,
      'SpO2': spo2<=91?3: spo2<=93?2: spo2<=95?1:0,
      'Oxygen': o2=='yes'?2:0,
      'Temperature': temp<=35?3: temp<=36?1: temp>=39.1?2: temp>=38.1?1:0,
      'Systolic BP': sbp<=90?3: sbp<=100?2: sbp<=110?1: sbp>=220?3:0,
      'Heart rate': hr<=40?3: hr<=50?1: hr>=131?3: hr>=111?2: hr>=91?1:0,
      'Consciousness': cons=='A'?0:3,
    };
    final score = parts.values.fold<int>(0,(a,b)=>a+b);
    final single = parts.entries.where((e)=>e.value==3).map((e)=>e.key).toList();
    final red = score<=4 && single.isNotEmpty;
    final sev= score>=7?Severity.severe: (score>=5||red)?Severity.moderate:Severity.normal;
    final action= score>=7?"Emergency assessment by a critical-care competent team; continuous monitoring": score>=5?"Urgent review by a clinician; observations at least hourly": red?"Urgent ward-based review: ${single.join(', ')} scores 3 alone; observations at least hourly": score==0?"Routine monitoring, at least 12-hourly":"Nurse assessment; observations at least 4-6 hourly";
    final bands=[band("Low","0-4",score<=4&&!red,Severity.normal), band("Low-medium: any single 3","3 in one parameter",red,Severity.moderate), band("Medium","5-6",score>=5&&score<=6,Severity.moderate), band("High",">=7",score>=7,Severity.severe)];
    return CalcOutput(primary: {'label':'NEWS2','value':score.toString(),'severity':sev}, secondary: [{'label':'Action','value':action}], interpretation: "NEWS2 $score. $action.", details: parts.entries.map((e)=>{'label':e.key,'value':"${e.value}"}).toList(), formula: "RR+SpO2+O2+Temp+SBP+HR+Consciousness", bands: bands, notes: ["Uses SpO2 Scale 1. Do not use for confirmed hypercapnic respiratory failure (target 88-92%), which needs Scale 2.", "Consider sepsis if the score is 5 or more with suspected infection."]);
  },
  'qsofa': (i){
    int s=0; if(numVal(i,'rr')>=22) s+=1; if(numVal(i,'sbp')<=100) s+=1; if(boolVal(i,'altered')) s+=1;
    final sev=s>=2?Severity.severe: s==1?Severity.moderate:Severity.normal;
    final bands=[band("Negative","0-1",s<2,Severity.normal), band("Positive",">=2",s>=2,Severity.severe)];
    return CalcOutput(primary: {'label':'qSOFA','value':s.toString(),'severity':sev}, secondary: [{'label':'Sepsis risk','value': s>=2?"High":"Low"}], interpretation: "qSOFA $s ${s>=2?"positive - high sepsis risk":"negative"} .", details: [], formula: "RR>=22 + SBP<=100 + altered mentation", bands: bands, notes: ["Sepsis-3 screen."]);
  },
  'sofa': (i){
    final pfr=numVal(i,'pfr'); final plt=numVal(i,'plt'); final bili=numVal(i,'bili'); final creat=numVal(i,'creat'); final gcs=numVal(i,'gcs').round(); final mv=boolVal(i,'mv');
    // Respiratory scores of 3 and 4 require respiratory support.
    final resp = pfr<100 ? (mv?4:2) : pfr<200 ? (mv?3:2) : pfr<300 ? 2 : pfr<400 ? 1 : 0;
    final coag = plt<20?4: plt<50?3: plt<100?2: plt<150?1:0;
    final liver = bili>=12?4: bili>=6?3: bili>=2?2: bili>=1.2?1:0;
    final cardio = int.parse(strVal(i,'cardio'));
    final cns = gcs<6?4: gcs<10?3: gcs<13?2: gcs<15?1:0;
    final renal = creat>=5?4: creat>=3.5?3: creat>=2?2: creat>=1.2?1:0;
    final score = resp+coag+liver+cardio+cns+renal;
    final sev= score>=7?Severity.severe: score>=3?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'SOFA','value':score.toString(),'severity':sev}, secondary: [], interpretation: "SOFA $score/24 - organ failure severity. A rise of 2 or more from baseline with suspected infection meets the Sepsis-3 definition.", details: [{'label':'Respiratory','value':"$resp"},{'label':'Coagulation','value':"$coag"},{'label':'Liver','value':"$liver"},{'label':'Cardiovascular','value':"$cardio"},{'label':'CNS','value':"$cns"},{'label':'Renal','value':"$renal"}], formula: "PaO2/FiO2 + PLT + Bili + Cardio + GCS + Creatinine (0-4 each)", bands: [band("Low","0-2",score<=2,Severity.normal),band("Moderate","3-6",score>=3&&score<=6,Severity.moderate),band("High",">=7",score>=7,Severity.severe)], notes: ["Respiratory scores of 3-4 need ventilatory support.", "Renal score uses creatinine only - score 3 if urine output is < 500 mL/day and 4 if < 200 mL/day."]);
  },
  'sirs': (i){
    int s=0; final temp=numVal(i,'temp'); if(temp>38 || temp<36) s+=1; final hr=numVal(i,'hr'); if(hr>90) s+=1; final rr=numVal(i,'rr'); final paco2=optNum(i,'paco2'); if(rr>20 || (paco2!=null && paco2<32)) s+=1; final wbc=optNum(i,'wbc'); if((wbc!=null && (wbc>12 || wbc<4)) || boolVal(i,'bandForms')) s+=1;
    final sev = s>=2?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'SIRS','value':s.toString(),'severity':sev}, secondary: [{'label':'SIRS positive','value': s>=2?"Yes":"No"}], interpretation: "SIRS $s ${s>=2?"meets SIRS criteria":"does not meet"}.${wbc==null?" White cell count not entered, so that criterion may be missed.":""}", details: [], formula: "Temp + HR + RR/PaCO2 + WBC", bands: [band("Negative","0-1",s<2,Severity.normal), band("Positive",">=2",s>=2,Severity.severe)], notes: ["Non-specific, sepsis screening."]);
  },
  'shockindex': (i){
    final hr=numVal(i,'hr'); final sbp=numVal(i,'sbp'); final si = hr/sbp;
    Severity sev= si<0.7?Severity.normal: si<0.9?Severity.borderline: si<1.2?Severity.moderate:Severity.severe;
    final bands=[band("Normal","<0.7",si<0.7,Severity.normal), band("Borderline","0.7-0.9",si>=0.7&&si<0.9,Severity.borderline), band("High","0.9-1.2",si>=0.9&&si<1.2,Severity.moderate), band("Critical",">=1.2",si>=1.2,Severity.severe)];
    return CalcOutput(primary: {'label':'Shock index','value':r2(si),'severity':sev}, secondary: [], interpretation: "Shock index ${r2(si)} ${si>=0.9?"elevated - occult shock?":"normal"}.", details: [], formula: "SI = HR / SBP", bands: bands, notes: ["Early hemorrhage/ sepsis marker."]);
  },
  'rts': (i){
    final gcs=numVal(i,'gcs').round(); final sbp=numVal(i,'sbp'); final rr=numVal(i,'rr');
    int gcsCode = gcs>=13?4: gcs>=9?3: gcs>=6?2: gcs>=4?1:0;
    int sbpCode = sbp>89?4: sbp>75?3: sbp>49?2: sbp>0?1:0;
    int rrCode = rr>=10&&rr<=29?4: rr>29?3: rr>=6?2: rr>=1?1:0;
    final rts = 0.9368*gcsCode + 0.7326*sbpCode + 0.2908*rrCode;
    final sev= rts<4?Severity.severe: rts<6?Severity.moderate:Severity.normal;
    return CalcOutput(primary: {'label':'RTS','value':r2(rts),'severity':sev}, secondary: [{'label':'GCS code','value':gcsCode.toString()},{'label':'SBP code','value':sbpCode.toString()},{'label':'RR code','value':rrCode.toString()}], interpretation: "RTS ${r2(rts)} (0-7.8408) - trauma survival predictor.", details: [], formula: "0.9368*GCS +0.7326*SBP +0.2908*RR", bands: [band("Severe","<4",rts<4,Severity.severe),band("Moderate","4-6",rts>=4&&rts<6,Severity.moderate),band("Mild",">6",rts>=6,Severity.normal)], notes: ["TRISS uses RTS."]);
  },
  'parkland': (i){
    final w=numVal(i,'weight'); final tbsa=numVal(i,'tbsa'); final hrs=optNum(i,'hoursSince') ?? 0;
    final total = 4 * w * tbsa; final half = total/2; final left = 8 - hrs;
    final late = left <= 0;
    return CalcOutput(primary: {'label':'Parkland 24h fluid','value':total.round().toString(),'unit':'mL','severity':Severity.info}, secondary: [{'label':'First 8 h after burn (1/2)','value':half.round().toString(),'unit':'mL'}, late ? {'label':'Rate now','value':"8 h window over - specialist advice"} : {'label':"Rate for the next ${r1(left)} h",'value':(half/left).round().toString(),'unit':'mL/hr'}, {'label':'Next 16 h (1/2)','value':half.round().toString(),'unit':'mL'}, {'label':'Rate for those 16 h','value':(half/16).round().toString(),'unit':'mL/hr'}], interpretation: "Parkland ${total.round()} mL LR/24h for ${r1(w)}kg * ${r1(tbsa)}% TBSA. ${late ? "The first 8 hours have passed; base catch-up fluid on urine output and specialist advice." : "Half is due by 8 h after the burn: ${(half/left).round()} mL/hr over the remaining ${r1(left)} h, if no fluid has been given yet."}", details: [], formula: "4 mL * weight(kg) * TBSA%; first-half rate = half / (8 - hours since burn)", bands: null, notes: ["Subtract fluid already given since the burn before setting the rate.", if (hrs >= 6 && !late) "Late presentation gives a very high catch-up rate - discuss with a burns centre before using it.", "Adjust to urine output (0.5 mL/kg/hr adult, 1 mL/kg/hr child).", "Count partial- and full-thickness burns only."]);
  },
  'tbsanines': (i){
    final isChild=strVal(i,'patient')=='child';
    final headPct=isChild?18.0:9.0; final legPct=isChild?13.5:18.0;
    final head=checkboxVal(i,'head', headPct); final armR=checkboxVal(i,'armR', 9); final armL=checkboxVal(i,'armL', 9);
    final ant=checkboxVal(i,'antTrunk', 18); final post=checkboxVal(i,'postTrunk', 18);
    final legR=checkboxVal(i,'legR', legPct); final legL=checkboxVal(i,'legL', legPct);
    final per=checkboxVal(i,'perineum', 1);
    final total = head+armR+armL+ant+post+legR+legL+per;
    final bands = burnBands(isChild, total);
    final sev = bands.firstWhere((b)=>b.active, orElse:()=>bands[0]).severity;
    return CalcOutput(primary: {'label':'TBSA (Rule of Nines)','value':r1(total),'unit':'%','severity':sev}, secondary: [{'label':'Head & neck','value':"${r1(headPct)}% if burned"},{'label':'Each leg','value':"${r1(legPct)}% if burned"}], interpretation: "TBSA ~${r1(total)}% by Rule of Nines (${isChild?"infant / young child":"adult"} proportions).", details: [{'label':'Head','value':"${r1(head)}%"},{'label':'Anterior trunk','value':"${r1(ant)}%"}], formula: isChild ? "Head 18% + each arm 9% + anterior 18% + posterior 18% + each leg 13.5% + perineum 1%" : "Head 9% + each arm 9% + anterior 18% + posterior 18% + each leg 18% + perineum 1%", bands: bands, notes: ["Child setting uses infant proportions; between about 1 and 10 years use Lund-Browder instead.", "Exclude simple erythema."]);
  },
  'lundbrowder': (i){
    final age=numVal(i,'age'); final c=lbCoeffs(age);
    // Chart constants are for one side (front or back) of half the head, one thigh, one lower leg.
    final headPct=2*c['a']!; final legPct=2*c['b']!+2*c['c']!+3.5;
    final head=checkboxVal(i,'head', headPct); final neck=checkboxVal(i,'neck', 2);
    final ant=checkboxVal(i,'antTrunk', 13); final post=checkboxVal(i,'postTrunk', 13);
    final armR=checkboxVal(i,'armR', 9.5); final armL=checkboxVal(i,'armL', 9.5);
    final legR=checkboxVal(i,'legR', legPct); final legL=checkboxVal(i,'legL', legPct);
    final butt=checkboxVal(i,'buttocks', 5); final per=checkboxVal(i,'perineum', 1);
    final total = head+neck+ant+post+armR+armL+legR+legL+butt+per;
    final isChild = age<16;
    final bands = burnBands(isChild, total);
    final sev = bands.firstWhere((b)=>b.active, orElse:()=>bands[0]).severity;
    return CalcOutput(primary: {'label':'TBSA (Lund-Browder)','value':r1(total),'unit':'%','severity':sev}, secondary: [{'label':'Head at this age','value':"${r1(headPct)}%"},{'label':'Each leg at this age','value':"${r1(legPct)}%"}], interpretation: "Lund-Browder TBSA ~${r1(total)}% at age ${r1(age)} y (whole head ${r1(headPct)}%, whole leg ${r1(legPct)}%).", details: [], formula: "Head 2A + neck 2 + trunk 26 + arms 9.5 each + buttocks 5 + genitalia 1 + legs (2B + 2C + 3.5) each", bands: bands, notes: ["More accurate than Rule of Nines in children.", "Each box counts the whole region; for a partly burned region, estimate the fraction separately.", "Exclude simple erythema."]);
  },
  'drip': (i){
    final vol=numVal(i,'volume'); final hrs=numVal(i,'hours'); final df=numVal(i,'dropFactor');
    if(hrs<=0) throw CalculationError("Hours must be >0.");
    final mlPerHr = vol / hrs;
    final dropsPerMin = (vol * df) / (hrs*60);
    return CalcOutput(primary: {'label':'Drip rate','value':dropsPerMin.round().toString(),'unit':'gtt/min','severity':Severity.info}, secondary: [{'label':'mL/hr','value':r1(mlPerHr),'unit':'mL/hr'},{'label':'Drop factor','value':"${r1(df)} gtt/mL"}], interpretation: "${vol.round()} mL / ${r1(hrs)} hr at ${r1(df)} gtt/mL = ${dropsPerMin.round()} gtt/min (${r1(mlPerHr)} mL/hr).", details: [], formula: "gtt/min = (volume * drop factor)/(hours*60)", bands: null, notes: ["Macrodrip 10/15/20, micro 60."]);
  },
  'pedsweight': (i){
    final years=numVal(i,'years'); final months=optNum(i,'months') ?? 0;
    final ageM=(years*12+months).round(); final w=apls(ageM);
    final method = ageM<12?"<1 y: 0.5 * months + 4": ageM<72?"1-5 y: 2 * age + 8": ageM<=155?"6-12 y: 3 * age + 7":">12 y: 3 * age + 7 (extrapolated, unreliable)";
    return CalcOutput(primary: {'label':'Estimated weight','value':r1(w),'unit':'kg','severity':ageM>155?Severity.borderline:Severity.info}, secondary: [{'label':'Method','value':method},{'label':'Age','value':"${r1(ageM/12)} y"}], interpretation: "Estimated weight ~${r1(w)} kg for ${r1(ageM/12)} y (APLS, $method).", details: [], formula: "APLS: <1y 0.5m+4; 1-5y 2*age+8; 6-12y 3*age+7", bands: null, notes: ["Weigh the child whenever possible.", if(ageM>155) "APLS formulae stop at 12 years; measure or use a growth chart."]);
  },
  'apgar': (i){
    final app=int.parse(strVal(i,'appearance')); final pulse=int.parse(strVal(i,'pulse')); final grim=int.parse(strVal(i,'grimace')); final act=int.parse(strVal(i,'activity')); final resp=int.parse(strVal(i,'respiration'));
    final score=app+pulse+grim+act+resp;
    final sev= score>=7?Severity.normal: score>=4?Severity.moderate:Severity.severe;
    final bands=[band("Normal","7-10",score>=7,Severity.normal), band("Moderately depressed","4-6",score>=4&&score<7,Severity.moderate), band("Severely depressed","0-3",score<4,Severity.severe)];
    return CalcOutput(primary: {'label':'APGAR','value':score.toString(),'severity':sev}, secondary: [], interpretation: "APGAR $score ${score>=7?"normal": score>=4?"moderately depressed":"severely depressed"}.", details: [{'label':'Appearance','value':"$app"},{'label':'Pulse','value':"$pulse"},{'label':'Grimace','value':"$grim"},{'label':'Activity','value':"$act"},{'label':'Respiration','value':"$resp"}], formula: "Appearance + Pulse + Grimace + Activity + Respiration (0-2 each)", bands: bands, notes: ["1 and 5 min."]);
  },
  'pedsett': (i){
    final years=numVal(i,'years'); final e=ettForAge(years);
    return CalcOutput(primary: {'label':'ETT size (cuffed)','value':e.cuffed.toStringAsFixed(1),'unit':'mm','severity':Severity.info}, secondary: [{'label':'Uncuffed','value':e.uncuffed.toStringAsFixed(1),'unit':'mm'},{'label':'Oral depth','value':r1(e.depth),'unit':'cm'}], interpretation: "ETT cuffed ${e.cuffed.toStringAsFixed(1)} / uncuffed ${e.uncuffed.toStringAsFixed(1)} mm, about ${r1(e.depth)} cm at the lips for ${r1(years)} y. Confirm position with capnography and chest X-ray.", details: [], formula: "2 y and over: cuffed age/4+3.5, uncuffed age/4+4 (nearest 0.5), depth age/2+12. Under 2 y: fixed sizes, depth 3 x tube size", bands: null, notes: ["Have tubes 0.5 mm smaller and larger ready.", "Preterm or under 3 kg: use neonatal sizes (2.5-3.0 uncuffed)."]);
  },
  'perc': (i){
    final items = [
      {'label': "Age ≥ 50 years", 'key': "age50"},
      {'label': "Heart rate ≥ 100", 'key': "hr100"},
      {'label': "SpO₂ < 95 % on room air", 'key': "spo2"},
      {'label': "Unilateral leg swelling", 'key': "legswell"},
      {'label': "Haemoptysis", 'key': "hemoptysis"},
      {'label': "Surgery / trauma ≤ 4 weeks", 'key': "trauma"},
      {'label': "Previous DVT / PE", 'key': "priorvte"},
      {'label': "Oestrogen / combined OCP", 'key': "hormones"},
    ];
    int met = 0;
    List<String> metLabels = [];
    for (var it in items) {
      if (boolVal(i, it['key']!)) { met++; metLabels.add(it['label']!); }
    }
    final negative = met == 0;
    final bands = [
      band("PERC negative — PE excluded without testing", "0 criteria", negative, Severity.normal),
      band("PERC positive — testing pathway required", "≥ 1 criterion", !negative, Severity.mild),
    ];
    final active = bands.firstWhere((b) => b.active);
    final interp = negative
        ? "All 8 PERC criteria are negative. When clinical suspicion is low (Wells ≤ 1 or gestalt < 15 %), PE can be excluded with NO D-dimer or imaging — 45-day PE risk < 2 %. Document the low pre-test probability alongside the negative PERC."
        : "${met} of 8 criteria positive (${metLabels.join(" · ")}) — PERC cannot exclude PE. Proceed with D-dimer (age-adjusted if > 50 years) or go straight to imaging if Wells is moderate/high.";
    return CalcOutput(primary: {'label': "PERC", 'value': negative ? "Negative" : "Positive", 'severity': active.severity}, secondary: [{'label': "Criteria met", 'value': "$met / 8"}], interpretation: interp, details: items.map((e) => {'label': e['label']!, 'value': boolVal(i, e['key']!) ? "Present" : "Absent"}).toList(), formula: "PE rule-out only if ALL 8 criteria are negative AND pre-test probability is low", bands: bands, notes: ["PERC applies only to patients already judged low-risk — it is not a rule-out strategy for moderate/high suspicion.", "Once any box is ticked, history alone cannot rule out PE — D-dimer or imaging is required."]);
  },
  'pesi': (i){
    final age = numVal(i,'age');
    final male = strVal(i,'sex') == 'M';
    int score = age.round() + (male ? 10 : 0);
    final crit = [
      {'label': "Active cancer", 'pts': 30, 'key': "cancer"},
      {'label': "Heart failure", 'pts': 10, 'key': "chf"},
      {'label': "Chronic lung disease", 'pts': 10, 'key': "cld"},
      {'label': "Pulse ≥ 110 bpm", 'pts': 20, 'key': "hr110"},
      {'label': "Systolic BP < 100 mmHg", 'pts': 30, 'key': "sbp100"},
      {'label': "Respiratory rate ≥ 30", 'pts': 20, 'key': "rr30"},
      {'label': "Temperature < 36 °C", 'pts': 20, 'key': "temp"},
      {'label': "Altered mental status", 'pts': 60, 'key': "ams"},
      {'label': "O₂ saturation < 90 %", 'pts': 20, 'key': "spo2"},
    ];
    List<String> hits = [];
    for (var c in crit) {
      if (boolVal(i, c['key'] as String)) { score += c['pts'] as int; hits.add("${c['label']} (+${c['pts']})"); }
    }
    String cls, mort, plan; Severity sev;
    if (score <= 65) { cls = "I"; mort = "0 – 1.6 %"; sev = Severity.normal; plan = "Outpatient anticoagulation candidate"; }
    else if (score <= 85) { cls = "II"; mort = "1.7 – 3.5 %"; sev = Severity.mild; plan = "Outpatient or early discharge possible"; }
    else if (score <= 105) { cls = "III"; mort = "3.2 – 7.1 %"; sev = Severity.moderate; plan = "Short inpatient stay / monitored bed"; }
    else if (score <= 125) { cls = "IV"; mort = "4.0 – 11.4 %"; sev = Severity.moderate; plan = "Inpatient care"; }
    else { cls = "V"; mort = "10 – 24.5 %"; sev = Severity.severe; plan = "Inpatient ± ICU — monitor for haemodynamic deterioration"; }
    final bands = [
      band("Class I — Very low risk (30-d mortality 0 – 1.6 %)", "≤ 65", score <= 65, Severity.normal),
      band("Class II — Low risk (1.7 – 3.5 %)", "66 – 85", score >= 66 && score <= 85, Severity.mild),
      band("Class III — Moderate risk (3.2 – 7.1 %)", "86 – 105", score >= 86 && score <= 105, Severity.moderate),
      band("Class IV — High risk (4.0 – 11.4 %)", "106 – 125", score >= 106 && score <= 125, Severity.moderate),
      band("Class V — Very high risk (10 – 24.5 %)", "> 125", score > 125, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "PESI", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Risk class", 'value': "$cls — $mort"}, {'label': "Plan", 'value': plan}], interpretation: "PESI $score — Class $cls, 30-day mortality $mort. $plan.", details: hits.isEmpty ? [{'label': "No additional criteria", 'value': "0"}] : hits.map((h) => {'label': h, 'value': "+pts"}).toList(), formula: "Age + 10 if male + 9 clinical criteria (10–60 pts each) → 0– >125", bands: bands, notes: ["PESI predicts 30-day mortality in PE.", "Simplified PESI (sPESI) is alternative for quick triage."]);
  },
  'aagradient': (i){
    final age = numVal(i,'age');
    final pao2 = numVal(i,'pao2');
    final paco2 = numVal(i,'paco2');
    final fio2 = optNum(i,'fio2') ?? 21;
    final patm = optNum(i,'patm') ?? 760;
    final pAO2 = (fio2 / 100) * (patm - 47) - paco2 / 0.8;
    final aa = pAO2 - pao2;
    final expected = age / 4 + 4;
    final ratio = expected > 0 ? aa / expected : aa;
    final bands = [
      band("Normal for age", "≤ age-expected", aa <= expected, Severity.normal),
      band("Elevated", "1 – 2 × expected", aa > expected && ratio <= 2, Severity.mild),
      band("Markedly elevated", "> 2 × expected", ratio > 2, Severity.moderate),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (aa <= expected) {
      interp = "A–a gradient ${r1(aa)} mmHg is within the age-expected ${r1(expected)} mmHg — hypoxaemia is explained by hypoventilation or low inspired PO₂ (altitude), not intrinsic lung pathology. PaCO₂ is usually elevated.";
    } else if (ratio <= 2) {
      interp = "A–a gradient ${r1(aa)} mmHg exceeds the age-expected ${r1(expected)} mmHg — think V/Q mismatch (PE, pneumonia, COPD exacerbation), early shunt or diffusion limitation. Pursue imaging guided by pre-test probability.";
    } else {
      interp = "A–a gradient ${r1(aa)} mmHg is > 2 × the age-expected ${r1(expected)} mmHg — marked widening. Consider true shunt (ARDS, hepatopulmonary syndrome, right-to-left cardiac), extensive V/Q mismatch, or recalculating at a stable FiO₂.";
    }
    return CalcOutput(primary: {'label': "A–a gradient", 'value': r1(aa), 'unit': "mmHg", 'severity': active.severity}, secondary: [{'label': "Alveolar PAO₂", 'value': r1(pAO2), 'unit': "mmHg"}, {'label': "Expected for age", 'value': r1(expected), 'unit': "mmHg"}, {'label': "Observed ÷ expected", 'value': "${r1(ratio)} ×"}], interpretation: interp, details: [{'label': "FiO₂ used", 'value': "${r1(fio2)} %"}, {'label': "Barometric pressure", 'value': "${r1(patm)} mmHg"}], formula: "PAO₂ = FiO₂×(Patm−47) − PaCO₂/0.8; A–a = PAO₂ − PaO₂", bands: bands, notes: ["Expected A–a ≈ age/4 + 4 mmHg on room air at sea level.", "FiO₂ as % (21 % = room air)."]);
  },
  'pfratio': (i){
    final pao2 = numVal(i,'pao2');
    final fio2 = numVal(i,'fio2');
    final fio2Frac = fio2 > 1 ? fio2 / 100 : fio2;
    final ratio = pao2 / fio2Frac;
    final bands = [
      band("Normal", "> 300", ratio > 300, Severity.normal),
      band("Mild ARDS (Berlin: 200–300)", "200 – 300", ratio >= 200 && ratio <= 300, Severity.mild),
      band("Moderate ARDS (100–199)", "100 – 199", ratio >= 100 && ratio < 200, Severity.moderate),
      band("Severe ARDS (< 100)", "< 100", ratio < 100, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (ratio > 300) interp = "P/F ratio ${r1(ratio)} mmHg — normal gas exchange (requires PEEP ≥ 5 cmH₂O for Berlin criteria).";
    else if (ratio >= 200) interp = "P/F ${r1(ratio)} — mild ARDS by Berlin (27 % mortality). Confirm with PEEP ≥ 5 and bilateral opacities not fully explained by fluid overload.";
    else if (ratio >= 100) interp = "P/F ${r1(ratio)} — moderate ARDS (32 % mortality).";
    else interp = "P/F ${r1(ratio)} — severe ARDS (45 % mortality). Escalate to lung-protective ventilation and consider prone positioning.";
    return CalcOutput(primary: {'label': "P/F ratio", 'value': r1(ratio), 'unit': "mmHg", 'severity': active.severity}, secondary: [{'label': "PaO₂", 'value': r1(pao2), 'unit': "mmHg"}, {'label': "FiO₂", 'value': "${r1(fio2Frac*100)} %"}], interpretation: interp, details: [{'label': "Berlin ARDS", 'value': active.label}], formula: "P/F = PaO₂ / FiO₂ (FiO₂ as fraction)", bands: bands, notes: ["Berlin definition requires PEEP ≥ 5, acute onset < 7 days, bilateral opacities, non-cardiogenic oedema.", "P/F < 300 is ARDS threshold; < 100 is severe."]);
  },
  'psi': (i){
    final age = numVal(i,'age');
    final female = strVal(i,'sex') == 'F';
    int score = age.round() + (female ? -10 : 0);
    final items = [
      {'key': "nursing", 'pts': 10, 'label': "Nursing home resident"},
      {'key': "neoplastic", 'pts': 30, 'label': "Neoplastic disease"},
      {'key': "liver", 'pts': 20, 'label': "Liver disease"},
      {'key': "chf", 'pts': 10, 'label': "Congestive heart failure"},
      {'key': "cvd", 'pts': 10, 'label': "Cerebrovascular disease"},
      {'key': "renal", 'pts': 10, 'label': "Renal disease"},
      {'key': "ams", 'pts': 20, 'label': "Altered mental status"},
      {'key': "rr30", 'pts': 20, 'label': "RR ≥ 30"},
      {'key': "sbp90", 'pts': 20, 'label': "SBP < 90"},
      {'key': "temp", 'pts': 15, 'label': "Temp < 35 or ≥ 40"},
      {'key': "pulse125", 'pts': 10, 'label': "Pulse ≥ 125"},
      {'key': "ph", 'pts': 30, 'label': "Arterial pH < 7.35"},
      {'key': "bun", 'pts': 20, 'label': "BUN ≥ 30 mg/dL"},
      {'key': "na", 'pts': 20, 'label': "Na < 130"},
      {'key': "glucose", 'pts': 10, 'label': "Glucose ≥ 250"},
      {'key': "hct", 'pts': 10, 'label': "Hct < 30"},
      {'key': "hypoxia", 'pts': 10, 'label': "PaO₂ < 60 or O₂ sat < 90"},
      {'key': "effusion", 'pts': 10, 'label': "Pleural effusion"},
    ];
    List<String> hits = [];
    for (var it in items) {
      if (boolVal(i, it['key'] as String)) { score += it['pts'] as int; hits.add(it['label'] as String); }
    }
    String cls, mort, plan; Severity sev;
    // Class I is an algorithm step, not a points band: age ≤ 50 with no risk factor at all.
    final classI = age <= 50 && hits.isEmpty;
    if (classI) { cls = "I"; mort = "0.1 – 0.4 %"; sev = Severity.normal; plan = "Outpatient"; }
    else if (score <= 70) { cls = "II"; mort = "0.6 – 0.7 %"; sev = Severity.mild; plan = "Outpatient or brief inpatient"; }
    else if (score <= 90) { cls = "III"; mort = "0.9 – 2.8 %"; sev = Severity.moderate; plan = "Short inpatient"; }
    else if (score <= 130) { cls = "IV"; mort = "8.2 – 9.3 %"; sev = Severity.severe; plan = "Inpatient"; }
    else { cls = "V"; mort = "27 – 29.2 %"; sev = Severity.severe; plan = "Inpatient ± ICU"; }
    final bands = [
      band("Class I — Very low", "Age ≤ 50, no risk factors", classI, Severity.normal),
      band("Class II — Low", "≤ 70", !classI && score <= 70, Severity.mild),
      band("Class III — Low–moderate", "71 – 90", score >= 71 && score <= 90, Severity.moderate),
      band("Class IV — Moderate–high", "91 – 130", score >= 91 && score <= 130, Severity.severe),
      band("Class V — High", "> 130", score > 130, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "PSI/PORT", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Risk class", 'value': "$cls — $mort"}, {'label': "Site of care", 'value': plan}], interpretation: "PSI $score — Class $cls, mortality $mort. $plan recommended.", details: hits.isEmpty ? [{'label': "No additional points", 'value': "0"}] : hits.map((h) => {'label': h, 'value': "+pts"}).toList(), formula: "Age ±10 female + 18 clinical/laboratory/radiographic criteria → 5 classes", bands: bands, notes: ["Fine et al 1997 mortality by class.", "PSI guides site-of-care; clinical judgment remains."]);
  },
  'bode': (i){
    final bmi = numVal(i,'bmi');
    final fev = numVal(i,'fev1');
    final walk = numVal(i,'walk');
    final mmrc = strVal(i,'mmrc');
    int score = 0;
    if (bmi <= 21) score += 1;
    if (fev <= 35) score += 3; else if (fev < 50) score += 2; else if (fev < 65) score += 1;
    if (walk < 150) score += 3; else if (walk < 250) score += 2; else if (walk < 350) score += 1;
    if (mmrc == '3') score += 2; else if (mmrc == '2') score += 1; else if (mmrc == '4') score += 3;
    String quartile; String surv; Severity sev;
    if (score <= 2) { quartile = "Q1"; surv = "80 %"; sev = Severity.normal; }
    else if (score <= 4) { quartile = "Q2"; surv = "67 %"; sev = Severity.mild; }
    else if (score <= 6) { quartile = "Q3"; surv = "57 %"; sev = Severity.moderate; }
    else { quartile = "Q4"; surv = "18 %"; sev = Severity.severe; }
    final bands = [
      band("Q1 — 0–2", "0–2", score <= 2, Severity.normal),
      band("Q2 — 3–4", "3–4", score >= 3 && score <= 4, Severity.mild),
      band("Q3 — 5–6", "5–6", score >= 5 && score <= 6, Severity.moderate),
      band("Q4 — 7–10", "7–10", score >= 7, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "BODE", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Quartile", 'value': "$quartile — 4-yr survival $surv"}], interpretation: "BODE $score — $quartile, 4-year survival $surv (Celli 2004). Higher score predicts mortality, exacerbation and hospitalisation in COPD.", details: [{'label': "BMI", 'value': r1(bmi)}, {'label': "FEV₁ %", 'value': r1(fev)}, {'label': "6MWD", 'value': "${walk.round()} m"}, {'label': "mMRC", 'value': mmrc}], formula: "BMI + FEV₁% + 6-min walk distance + mMRC dyspnoea → 0–10", bands: bands, notes: ["BODE predicts mortality better than FEV₁ alone.", "Pulmonary rehabilitation improves BODE."]);
  },


  'childpugh': (i){
    final bili = int.parse(strVal(i,'bili'));
    final albumin = int.parse(strVal(i,'albumin'));
    final coag = int.parse(strVal(i,'coag'));
    final ascites = int.parse(strVal(i,'ascites'));
    final enceph = int.parse(strVal(i,'encephalopathy'));
    final score = bili + albumin + coag + ascites + enceph;
    String cls, one, two, periop; Severity sev;
    if (score <= 6) { cls = "A"; one = "100 %"; two = "85 %"; periop = "≈ 10 %"; sev = Severity.normal; }
    else if (score <= 9) { cls = "B"; one = "≈ 80 %"; two = "57 %"; periop = "≈ 30 %"; sev = Severity.moderate; }
    else { cls = "C"; one = "≈ 45 %"; two = "≈ 35 %"; periop = "75 – 82 %"; sev = Severity.severe; }
    final bands = [
      band("Class A — 1-yr 100 %, 2-yr 85 %", "5 – 6", score <= 6, Severity.normal),
      band("Class B — 1-yr ≈80 %, 2-yr 57 %", "7 – 9", score >= 7 && score <= 9, Severity.moderate),
      band("Class C — 1-yr ≈45 %, 2-yr ≈35 %", "10 – 15", score >= 10, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Child–Pugh", 'value': "$score (Class $cls)", 'severity': sev}, secondary: [{'label': "1-year survival", 'value': one}, {'label': "2-year survival", 'value': two}, {'label': "Perioperative mortality", 'value': periop}], interpretation: "Child–Pugh $score → class $cls. 1-year survival $one, 2-year $two; perioperative mortality for abdominal surgery $periop. ${cls == "A" ? "Compensated disease — elective surgery is generally tolerated." : cls == "B" ? "Decompensating — individualise surgery; optimise nutrition, coagulation and ascites control first." : "Decompensated — avoid elective surgery; expedite transplant assessment."}", details: [{'label': "Bilirubin", 'value': "$bili pts"}, {'label': "Albumin", 'value': "$albumin pts"}, {'label': "INR/PT", 'value': "$coag pts"}, {'label': "Ascites", 'value': "$ascites pts"}, {'label': "Encephalopathy", 'value': "$enceph pts"}], formula: "1 – 3 points each from bilirubin, albumin, INR/PT, ascites, encephalopathy → 5–15", bands: bands, notes: ["MELD and Lille outperform Child–Pugh for mortality prediction — calculate MELD-Na alongside.", "Class C: consider transplant referral."]);
  },
  'gbs': (i){
    final sex = strVal(i,'sex');
    final hb = numVal(i,'hb');
    final bun = numVal(i,'bun');
    final sbp = numVal(i,'sbp');
    int hbPts;
    if (sex == 'M') {
      if (hb >= 13) hbPts = 0; else if (hb >= 12) hbPts = 1; else if (hb >= 10) hbPts = 3; else hbPts = 6;
    } else {
      if (hb >= 12) hbPts = 0; else if (hb >= 10) hbPts = 1; else hbPts = 6;
    }
    int bunPts;
    if (bun < 18.2) bunPts = 0; else if (bun < 22.4) bunPts = 2; else if (bun < 28) bunPts = 3; else if (bun < 70) bunPts = 4; else bunPts = 6;
    int sbpPts;
    if (sbp >= 110) sbpPts = 0; else if (sbp >= 100) sbpPts = 1; else if (sbp >= 90) sbpPts = 2; else sbpPts = 3;
    int score = hbPts + bunPts + sbpPts;
    if (boolVal(i,'pulse')) score += 1;
    if (boolVal(i,'melaena')) score += 1;
    if (boolVal(i,'syncope')) score += 2;
    if (boolVal(i,'hepatic')) score += 2;
    if (boolVal(i,'cardiac')) score += 2;
    final bands = [
      band("Very low — outpatient pathway (intervention/death ≈ 0.1 %)", "0", score == 0, Severity.normal),
      band("Low — outpatient candidate (< 2 %)", "1", score == 1, Severity.normal),
      band("Intermediate — admission advised", "2 – 4", score >= 2 && score <= 4, Severity.mild),
      band("High — urgent endoscopy pathway", "≥ 5", score >= 5, Severity.moderate),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (score <= 1) interp = "GBS $score — very low risk of intervention or death. Consider outpatient management with early (outpatient) endoscopy, a 24 h review plan and clear return precautions.";
    else if (score <= 4) interp = "GBS $score — admission for endoscopy. Intermediate risk of intervention; the ≤ 1 outpatient threshold is not met.";
    else interp = "GBS $score — high risk of intervention (transfusion, endoscopic haemostasis, surgery) and death. Admit, two large-bore cannulae, crossmatch, PPI infusion, target endoscopy within 24 h (12 h if unstable).";
    return CalcOutput(primary: {'label': "GBS", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "Risk", 'value': score <= 1 ? "Very low" : score >= 5 ? "High" : "Intermediate"}], interpretation: interp, details: [{'label': "Hb points", 'value': "$hbPts"}, {'label': "BUN points", 'value': "$bunPts"}, {'label': "SBP points", 'value': "$sbpPts"}], formula: "Hb + BUN + SBP + pulse/melaena/syncope/hepatic/cardiac → 0–23", bands: bands, notes: ["GBS ≤ 1 can be managed as outpatient with 24 h follow-up.", "GBS ≥ 5 needs urgent endoscopy."]);
  },
  'rockall': (i){
    int age = int.parse(strVal(i,'age'));
    int shock = int.parse(strVal(i,'shock'));
    int comorb = int.parse(strVal(i,'comorb'));
    int diagnosis = int.parse(strVal(i,'diagnosis'));
    int stigmata = int.parse(strVal(i,'stigmata'));
    int admission = age + shock + comorb;
    int total = admission + diagnosis + stigmata;
    String mort;
    if (total <= 1) mort = "0 %"; else if (total == 2) mort = "0.2 %"; else if (total == 3) mort = "2.9 %"; else if (total == 4) mort = "5.3 %"; else if (total == 5) mort = "10.8 %"; else if (total == 6) mort = "17.3 %"; else if (total == 7) mort = "31 %"; else if (total == 8) mort = "46 %"; else mort = "≈ 60 %";
    final bands = [
      band("Low — early discharge possible (mortality 0 – 0.2 %)", "0 – 2", total <= 2, Severity.normal),
      band("Moderate — inpatient monitoring", "3 – 4", total >= 3 && total <= 4, Severity.mild),
      band("High — rebleeding risk", "5 – 6", total >= 5 && total <= 6, Severity.moderate),
      band("Very high — mortality 31 – 60 %", "≥ 7", total >= 7, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (total <= 2) interp = "Complete Rockall $total — mortality $mort, rebleeding < 5 %. Consider early discharge or outpatient endoscopy where a reliable pathway exists.";
    else if (total <= 6) interp = "Complete Rockall $total — mortality $mort. Admit; rebleeding risk rises steeply from score 3 upward. High-dose PPI for peptic ulcers and endoscopic therapy according to stigmata.";
    else interp = "Complete Rockall $total — mortality $mort. Very high risk: admit to HDU/ICU, arrange interventional-radiology embolisation if endoscopic haemostasis fails, and crossmatch blood.";
    return CalcOutput(primary: {'label': "Rockall", 'value': total.toString(), 'severity': active.severity}, secondary: [{'label': "Admission score (pre-endoscopy)", 'value': "$admission / 7"}, {'label': "Mortality (complete)", 'value': mort}], interpretation: interp, details: [{'label': "Age", 'value': "$age"}, {'label': "Shock", 'value': "$shock"}, {'label': "Comorbidity", 'value': "$comorb"}, {'label': "Diagnosis", 'value': "$diagnosis"}, {'label': "Stigmata", 'value': "$stigmata"}], formula: "Age + shock + comorbidity + diagnosis + stigmata → 0–11", bands: bands, notes: ["Admission Rockall 0–2 can be considered for outpatient care.", "Complete Rockall ≥ 7 has very high mortality."]);
  },
  'ranson': (i){
    int adm = 0, late = 0;
    if (boolVal(i,'rage')) adm++;
    if (boolVal(i,'rwbc')) adm++;
    if (boolVal(i,'rgluc')) adm++;
    if (boolVal(i,'rldh')) adm++;
    if (boolVal(i,'rast')) adm++;
    if (boolVal(i,'rhct')) late++;
    if (boolVal(i,'rbun')) late++;
    if (boolVal(i,'rca')) late++;
    if (boolVal(i,'rpao2')) late++;
    if (boolVal(i,'rbase')) late++;
    if (boolVal(i,'rfluid')) late++;
    int score = adm + late;
    final bands = [
      band("Mild — mortality ≈ 1 – 3 %", "0 – 2", score <= 2, Severity.normal),
      band("Mortality ≈ 15 %", "3 – 4", score >= 3 && score <= 4, Severity.mild),
      band("Severe — mortality ≈ 40 %", "5 – 6", score >= 5 && score <= 6, Severity.moderate),
      band("Critical — mortality approaches 100 %", "≥ 7", score >= 7, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp = "Ranson $score/11 ($adm at admission + $late at 48 h). ";
    if (score <= 2) interp += "Mild pancreatitis — ward-level care with crystalloid resuscitation and early enteral feeding is usually sufficient.";
    else if (score <= 4) interp += "Significant mortality risk — HDU monitoring, reassess organ failure at 48 h, CECT at 72 – 96 h if not improving.";
    else if (score <= 6) interp += "Severe pancreatitis — ICU-level care; expect local complications and organ failure; CECT at 72 – 96 h for necrosis.";
    else interp += "Very severe — mortality historically approaches 100 %. Full ICU support, early nutrition, repeated imaging to guide drainage / debridement.";
    return CalcOutput(primary: {'label': "Ranson", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "Criteria at admission", 'value': "$adm / 5"}, {'label': "Criteria at 48 h", 'value': "$late / 6"}], interpretation: interp, details: [{'label': "Admission", 'value': "$adm"}, {'label': "48 h", 'value': "$late"}], formula: "5 admission + 6 at 48 h criteria → 0–11", bands: bands, notes: ["All 11 criteria must be available — BISAP is alternative if data incomplete.", "Ranson predicts mortality in gallstone pancreatitis."]);
  },
  'bisap': (i){
    int score = 0;
    if (boolVal(i,'bun')) score++;
    if (boolVal(i,'mental')) score++;
    if (boolVal(i,'sirs')) score++;
    if (boolVal(i,'age60')) score++;
    if (boolVal(i,'effusion')) score++;
    String mort;
    if (score <= 1) mort = "0.1 – 0.7 %"; else if (score == 2) mort = "1.9 – 2.1 %"; else if (score == 3) mort = "5.3 – 8.3 %"; else if (score == 4) mort = "12.7 – 19.3 %"; else mort = "22.5 – 26.7 %";
    final bands = [
      band("Low — mortality < 1 %", "0 – 1", score <= 1, Severity.normal),
      band("Mortality ≈ 2 %", "2", score == 2, Severity.mild),
      band("Mortality 5 – 8 %", "3", score == 3, Severity.moderate),
      band("Mortality ≥ 13 %", "4 – 5", score >= 4, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp = "BISAP $score/5 — in-hospital mortality $mort. ";
    if (score >= 3) interp += "Score ≥ 3 also predicts severe pancreatitis, necrosis and organ failure — consider HDU/ICU and CECT at 72 – 96 h.";
    else interp += "Below 3, most patients follow a mild course — still ensure adequate fluid resuscitation and early enteral feeding.";
    return CalcOutput(primary: {'label': "BISAP", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "Mortality", 'value': mort}, {'label': "Severe-pancreatitis risk", 'value': score >= 3 ? "High" : "Low"}], interpretation: interp, details: [{'label': "BUN >25", 'value': boolVal(i,'bun') ? "+1" : "0"}, {'label': "Mental status", 'value': boolVal(i,'mental') ? "+1" : "0"}, {'label': "SIRS", 'value': boolVal(i,'sirs') ? "+1" : "0"}, {'label': "Age >60", 'value': boolVal(i,'age60') ? "+1" : "0"}, {'label': "Effusion", 'value': boolVal(i,'effusion') ? "+1" : "0"}], formula: "BUN · Impaired mental status · SIRS · Age > 60 · Pleural effusion — one point each", bands: bands, notes: ["All five variables are available within 24 h — BISAP is the practical bedside alternative to Ranson."]);
  },
  'fib4': (i){
    final age = numVal(i,'age');
    final ast = numVal(i,'ast');
    final alt = numVal(i,'alt');
    final plt = numVal(i,'plt');
    final fib4 = (age * ast) / (plt * math.sqrt(alt));
    final bands = [
      band("Low — advanced fibrosis excluded (NPV ≈ 90 %)", "< 1.45", fib4 < 1.45, Severity.normal),
      band("Indeterminate", "1.45 – 3.25", fib4 >= 1.45 && fib4 <= 3.25, Severity.borderline),
      band("High — advanced fibrosis likely (PPV ≈ 65 %)", "> 3.25", fib4 > 3.25, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (fib4 < 1.45) interp = "FIB-4 ${r2(fib4)} — low risk of advanced fibrosis (HCV/HIV populations; NPV ≈ 90 %). No biopsy needed unless other stigmata of cirrhosis exist.";
    else if (fib4 <= 3.25) interp = "FIB-4 ${r2(fib4)} — indeterminate zone. Combine with transient elastography (FibroScan), APR or specialist review before deciding on biopsy.";
    else interp = "FIB-4 ${r2(fib4)} — high risk of advanced fibrosis (PPV ≈ 65 %). In HCV, direct-acting antivirals are indicated regardless; in NAFLD refer for fibrosis assessment ± biopsy.";
    return CalcOutput(primary: {'label': "FIB-4", 'value': r2(fib4), 'severity': active.severity}, secondary: [{'label': "NAFLD cut-offs", 'value': fib4 < 1.3 ? "< 1.3 — low (NAFLD)" : fib4 > 2.67 ? "> 2.67 — high (NAFLD)" : "1.3 – 2.67 — indeterminate (NAFLD)"}, {'label': "Platelets", 'value': "${plt} ×10⁹/L"}], interpretation: interp, details: [{'label': "Age × AST", 'value': "${age} × $ast"}, {'label': "Platelets × √ALT", 'value': "$plt × √$alt"}], formula: "FIB-4 = (age × AST) ÷ (platelets × √ALT)", bands: bands, notes: ["Validated in HCV, HIV/HCV coinfection and NAFLD; cut-offs 1.45 / 3.25 (HCV) and 1.3 / 2.67 (NAFLD)."]);
  },
  'apri': (i){
    final ast = numVal(i,'ast');
    final uln = numVal(i,'uln');
    final plt = numVal(i,'plt');
    final apri = ((ast / uln) / plt) * 100;
    final bands = [
      band("Significant fibrosis unlikely (NPV ≈ 86 %)", "≤ 0.5", apri <= 0.5, Severity.normal),
      band("Indeterminate", "0.5 – 1.5", apri > 0.5 && apri <= 1.5, Severity.borderline),
      band("Significant fibrosis likely (PPV ≈ 88 %)", "> 1.5", apri > 1.5, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (apri <= 0.5) interp = "APRI ${r2(apri)} — significant fibrosis (≥ F2) unlikely in chronic HCV (NPV ≈ 86 %). Combine with FIB-4 for additional exclusion.";
    else if (apri <= 1.5) interp = "APRI ${r2(apri)} — indeterminate. Add FIB-4 and/or transient elastography; reserve biopsy for discordant results.";
    else interp = "APRI ${r2(apri)} — significant fibrosis likely (PPV ≈ 88 %). A value > 2.0 further raises cirrhosis probability; screen for varices and HCC accordingly.";
    return CalcOutput(primary: {'label': "APRI", 'value': r2(apri), 'severity': active.severity}, secondary: [{'label': "Cirrhosis screen", 'value': apri > 2 ? "> 2.0 — cirrhosis likely" : apri < 1 ? "< 1.0 — cirrhosis unlikely" : "1.0 – 2.0 — indeterminate"}, {'label': "AST ÷ ULN", 'value': "${r2(ast / uln)} ×"}], interpretation: interp, details: [{'label': "AST / ULN", 'value': "$ast / $uln"}, {'label': "Platelets", 'value': "$plt ×10⁹/L"}], formula: "APRI = [(AST ÷ ULN) ÷ platelets(×10⁹/L)] × 100", bands: bands, notes: ["Validated in chronic HCV only — not in NAFLD, HBV or post-transplant populations."]);
  },
  'maddrey': (i){
    final pt = numVal(i,'pt');
    final controlPt = numVal(i,'controlpt');
    final bili = numVal(i,'bili');
    final df = 4.6 * (pt - controlPt) + bili;
    final severe = df >= 32;
    final bands = [
      band("Mild – moderate alcoholic hepatitis", "< 32", !severe, Severity.info),
      band("Severe — corticosteroid candidate", "≥ 32", severe, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (severe) interp = "Maddrey DF ${r1(df)} ≥ 32 — severe alcoholic hepatitis with 28-day mortality up to 30 – 50 % untreated. Consider prednisolone 40 mg daily × 28 days after excluding active infection, GI bleeding and uncontrolled hyperglycaemia; reassess with the Lille score at day 7 — stop steroids if Lille > 0.45. Pentoxifylline if steroids are contraindicated (renal protection, weaker mortality evidence).";
    else interp = "Maddrey DF ${r1(df)} < 32 — non-severe hepatitis. Supportive care: alcohol cessation, thiamine and folate, high-protein nutrition (1.5 g/kg), and monitor — deterioration within 7 days should prompt re-scoring.";
    if (pt < controlPt) interp += " Note: patient PT is shorter than control PT — verify the control/reference value.";
    return CalcOutput(primary: {'label': "Maddrey DF", 'value': r1(df), 'severity': active.severity}, secondary: [{'label': "PT prolongation", 'value': "${r1(pt - controlPt)} s"}, {'label': "Bilirubin", 'value': "${r1(bili)} mg/dL"}], interpretation: interp, details: [{'label': "4.6 × (PT − control)", 'value': "4.6 × ${r1(pt - controlPt)} = ${r1(4.6 * (pt - controlPt))}"}, {'label': "+ bilirubin", 'value': r1(bili)}], formula: "DF = 4.6 × (PT − control PT, seconds) + bilirubin (mg/dL)", bands: bands, notes: ["MELD and the Lille/Glasgow scores outperform DF for mortality prediction — calculate MELD-Na alongside."]);
  },
  'nihss': (i){
    int score = 0;
    score += int.parse(strVal(i,'loc'));
    score += int.parse(strVal(i,'locq'));
    score += int.parse(strVal(i,'locc'));
    score += int.parse(strVal(i,'gaze'));
    score += int.parse(strVal(i,'visual'));
    score += int.parse(strVal(i,'facial'));
    score += int.parse(strVal(i,'larm'));
    score += int.parse(strVal(i,'rarm'));
    score += int.parse(strVal(i,'lleg'));
    score += int.parse(strVal(i,'rleg'));
    score += int.parse(strVal(i,'ataxia'));
    score += int.parse(strVal(i,'sensory'));
    score += int.parse(strVal(i,'language'));
    score += int.parse(strVal(i,'dysarthria'));
    score += int.parse(strVal(i,'extinction'));
    final bands = [
      band("No stroke symptoms", "0", score == 0, Severity.normal),
      band("Minor stroke", "1 – 4", score >= 1 && score <= 4, Severity.mild),
      band("Moderate stroke", "5 – 15", score >= 5 && score <= 15, Severity.moderate),
      band("Moderate–severe stroke", "16 – 20", score >= 16 && score <= 20, Severity.severe),
      band("Severe stroke", "21 – 42", score >= 21, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String interp;
    if (score == 0) interp = "NIHSS 0 — no stroke symptoms detected. If clinical suspicion remains, repeat exam and consider imaging.";
    else if (score <= 4) interp = "NIHSS $score — minor stroke. Consider thrombolysis if within window and no contraindications; monitor for deterioration.";
    else if (score <= 15) interp = "NIHSS $score — moderate stroke. Thrombolysis and thrombectomy evaluation per vessel occlusion.";
    else if (score <= 20) interp = "NIHSS $score — moderate–severe stroke. High risk of disability; urgent reperfusion assessment.";
    else interp = "NIHSS $score — severe stroke. ICU care, consider hemicraniectomy in malignant MCA syndrome.";
    return CalcOutput(primary: {'label': "NIHSS", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "Severity", 'value': active.label}], interpretation: interp, details: [{'label': "Total", 'value': "$score/42"}], formula: "15 items 0–2/0–3/0–4 → 0–42", bands: bands, notes: ["NIHSS >10 suggests large vessel occlusion — consider CTA and thrombectomy.", "Reassess after reperfusion therapy."]);
  },
  'abcd2': (i){
    int score = 0;
    if (boolVal(i,'age60')) score += 1;
    if (boolVal(i,'bp')) score += 1;
    String clinical = strVal(i,'clinical');
    if (clinical == '2') score += 2; else if (clinical == '1') score += 1;
    if (strVal(i,'duration') == '2') score += 2; else if (strVal(i,'duration') == '1') score += 1;
    if (boolVal(i,'dm')) score += 1;
    final bands = [
      band("Low — 2-day stroke 1.0 %, 7-day 1.2 %", "0 – 3", score <= 3, Severity.normal),
      band("Moderate — 2-day 4.1 %, 7-day 5.9 %", "4 – 5", score >= 4 && score <= 5, Severity.moderate),
      band("High — 2-day 8.1 %, 7-day 11.7 %", "6 – 7", score >= 6, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    String risk;
    if (score <= 3) risk = "Low"; else if (score <= 5) risk = "Moderate"; else risk = "High";
    return CalcOutput(primary: {'label': "ABCD²", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "Risk", 'value': risk}, {'label': "2-day stroke", 'value': score <= 3 ? "1.0 %" : score <= 5 ? "4.1 %" : "8.1 %"}, {'label': "7-day stroke", 'value': score <= 3 ? "1.2 %" : score <= 5 ? "5.9 %" : "11.7 %"}], interpretation: "ABCD² $score — $risk risk of stroke after TIA. ${score >= 4 ? "Urgent specialist assessment within 24 h." : "Routine TIA clinic within 7 days, but not delayed."}", details: [{'label': "Score", 'value': "$score/7"}], formula: "Age>60 + BP≥140 + clinical + duration + diabetes → 0–7", bands: bands, notes: ["ABCD² guides urgency of TIA referral.", "High score needs same-day assessment."]);
  },
  'ichscore': (i){
    int score = 0;
    score += int.parse(strVal(i,'gcs')); // option value is already the points (0, 1 or 2)
    final vol = numVal(i,'volume');
    if (vol >= 30) score += 1;
    if (boolVal(i,'ivh')) score += 1;
    if (boolVal(i,'infratent')) score += 1;
    if (boolVal(i,'age80')) score += 1;
    String mort;
    if (score == 0) mort = "0 %"; else if (score == 1) mort = "13 %"; else if (score == 2) mort = "26 %"; else if (score == 3) mort = "72 %"; else if (score == 4) mort = "97 %"; else mort = "100 %";
    final bands = [
      band("0 — 0 % 30-d mortality", "0", score == 0, Severity.normal),
      band("1 — 13 %", "1", score == 1, Severity.mild),
      band("2 — 26 %", "2", score == 2, Severity.moderate),
      band("3 — 72 %", "3", score == 3, Severity.severe),
      band("4 — 97 %", "4", score == 4, Severity.severe),
      band("5–6 — 100 %", "5–6", score >= 5, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    final age80 = boolVal(i,'age80');
    return CalcOutput(primary: {'label': "ICH Score", 'value': score.toString(), 'severity': active.severity}, secondary: [{'label': "30-day mortality", 'value': mort}], interpretation: "ICH Score $score — 30-day mortality $mort. Higher score predicts poor functional outcome; use for prognostication and family counseling.", details: [{'label': "GCS points", 'value': strVal(i,'gcs')}, {'label': "Volume", 'value': "${r1(vol)} mL"}, {'label': "IVH", 'value': boolVal(i,'ivh') ? "Yes" : "No"}, {'label': "Infratentorial", 'value': boolVal(i,'infratent') ? "Yes" : "No"}, {'label': "Age ≥80", 'value': age80 ? "Yes" : "No"}], formula: "GCS + volume≥30 + IVH + infratentorial + age≥80 → 0–6", bands: bands, notes: ["ICH score predicts 30-day mortality (Hemphill 2001)."]);
  },
  'hunthess': (i){
    final grade = strVal(i,'grade');
    final systemic = boolVal(i,'systemic');
    // Convert numeric grade (1-5) to Roman numerals (I-V)
    String g;
    switch (grade) {
      case '1': g = 'I'; break;
      case '2': g = 'II'; break;
      case '3': g = 'III'; break;
      case '4': g = 'IV'; break;
      case '5': g = 'V'; break;
      default: g = grade; // fallback
    }
    if (systemic && g != 'V') {
      // one grade upgrade for systemic disease
      if (g == 'I') g = 'II'; else if (g == 'II') g = 'III'; else if (g == 'III') g = 'IV'; else if (g == 'IV') g = 'V';
    }
    String mort;
    if (g == 'I') mort = "1–3 %"; else if (g == 'II') mort = "3–5 %"; else if (g == 'III') mort = "9–19 %"; else if (g == 'IV') mort = "23–42 %"; else mort = "70–77 %";
    final bands = [
      band("Grade I — asymptomatic or mild headache", "I", g == 'I', Severity.normal),
      band("Grade II — moderate headache, nuchal rigidity", "II", g == 'II', Severity.mild),
      band("Grade III — drowsy, confusion, mild focal deficit", "III", g == 'III', Severity.moderate),
      band("Grade IV — stupor, moderate–severe hemiparesis", "IV", g == 'IV', Severity.severe),
      band("Grade V — deep coma, decerebrate posturing", "V", g == 'V', Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active);
    return CalcOutput(primary: {'label': "Hunt & Hess", 'value': "Grade $g", 'severity': active.severity}, secondary: [{'label': "Mortality", 'value': mort}, {'label': "Original grade", 'value': grade}, {'label': "Systemic disease upgrade", 'value': systemic ? "Yes → $g" : "No"}], interpretation: "Hunt & Hess Grade $g — mortality $mort. Guides timing of aneurysm repair and prognostication in SAH.", details: [{'label': "Grade", 'value': g}], formula: "I–V by headache/neurological deficit + 1 grade if systemic disease (1974)", bands: bands, notes: ["WFNS scale is alternative with better inter-rater reliability (κ≈0.48)."]);
  },
  'fourscore': (i){
    int eye = int.parse(strVal(i,'eyes'));
    int motor = int.parse(strVal(i,'motor'));
    int brainstem = int.parse(strVal(i,'brainstem'));
    int respiration = int.parse(strVal(i,'respiration'));
    int total = eye + motor + brainstem + respiration;
    String interp;
    if (total == 0) interp = "FOUR Score 0 — brain death pathway: no eye, motor, brainstem or respiratory function. Confirm with apnea test and ancillary testing per local protocol.";
    else if (total <= 4) interp = "FOUR $total — severe coma. High mortality; investigate reversible causes and consider ICU.";
    else if (total <= 8) interp = "FOUR $total — moderate coma.";
    else if (total <= 12) interp = "FOUR $total — mild coma.";
    else interp = "FOUR $total — near-normal. FOUR 16 is intact.";
    final bands = [
      band("0 — brain death consideration", "0", total == 0, Severity.severe),
      band("1–4 — severe coma", "1–4", total >= 1 && total <= 4, Severity.severe),
      band("5–8 — moderate coma", "5–8", total >= 5 && total <= 8, Severity.moderate),
      band("9–12 — mild coma", "9–12", total >= 9 && total <= 12, Severity.mild),
      band("13–16 — near-normal", "13–16", total >= 13, Severity.normal),
    ];
    final active = bands.firstWhere((b) => b.active);
    return CalcOutput(primary: {'label': "FOUR Score", 'value': total.toString(), 'severity': active.severity}, secondary: [{'label': "Eye", 'value': "$eye/4"}, {'label': "Motor", 'value': "$motor/4"}, {'label': "Brainstem", 'value': "$brainstem/4"}, {'label': "Respiration", 'value': "$respiration/4"}], interpretation: interp, details: [{'label': "Total", 'value': "$total/16"}], formula: "Eye + Motor + Brainstem + Respiration (0–4 each) → 0–16", bands: bands, notes: ["FOUR is intubation-friendly (no verbal component) and tests brainstem reflexes.", "FOUR 0 requires brain-death workup."]);
  },
  'mrs': (i){
    final mrs = strVal(i,'score');
    String desc;
    if (mrs == '0') desc = "No symptoms";
    else if (mrs == '1') desc = "No significant disability — able to carry out all usual duties";
    else if (mrs == '2') desc = "Slight disability — unable to carry out all previous activities but able to look after own affairs";
    else if (mrs == '3') desc = "Moderate disability — requires some help but able to walk without assistance";
    else if (mrs == '4') desc = "Moderately severe disability — unable to walk without assistance and unable to attend to own bodily needs";
    else if (mrs == '5') desc = "Severe disability — bedridden, incontinent and requires constant nursing care";
    else desc = "Dead";
    Severity sev;
    if (mrs == '0' || mrs == '1' || mrs == '2') sev = Severity.normal;
    else if (mrs == '3') sev = Severity.mild;
    else if (mrs == '4') sev = Severity.moderate;
    else sev = Severity.severe;
    final bands = [
      band("0 — No symptoms", "0", mrs == '0', Severity.normal),
      band("1 — No significant disability", "1", mrs == '1', Severity.normal),
      band("2 — Slight disability", "2", mrs == '2', Severity.normal),
      band("3 — Moderate disability", "3", mrs == '3', Severity.mild),
      band("4 — Moderately severe disability", "4", mrs == '4', Severity.moderate),
      band("5 — Severe disability", "5", mrs == '5', Severity.severe),
      band("6 — Dead", "6", mrs == '6', Severity.severe),
    ];
    return CalcOutput(primary: {'label': "mRS", 'value': mrs, 'severity': sev}, secondary: [{'label': "Description", 'value': desc}, {'label': "Independence", 'value': (mrs == '0' || mrs == '1' || mrs == '2') ? "Independent (0–2)" : "Dependent (3–6)"}], interpretation: "mRS $mrs — $desc. Threshold for functional independence is ≤2.", details: [{'label': "Score", 'value': mrs}], formula: "Modified Rankin Scale 0 (no symptoms) – 6 (dead)", bands: bands, notes: ["mRS 0–2 is commonly defined as good outcome in stroke trials."]);
  },
  'barthel': (i){
    int score = 0;
    score += int.parse(strVal(i,'feeding'));
    score += int.parse(strVal(i,'bathing'));
    score += int.parse(strVal(i,'grooming'));
    score += int.parse(strVal(i,'dressing'));
    score += int.parse(strVal(i,'bowels'));
    score += int.parse(strVal(i,'bladder'));
    score += int.parse(strVal(i,'toilet'));
    score += int.parse(strVal(i,'transfers'));
    score += int.parse(strVal(i,'mobility'));
    score += int.parse(strVal(i,'stairs'));
    String cat; Severity sev;
    if (score == 100) { cat = "Independent"; sev = Severity.normal; }
    else if (score >= 61) { cat = "Mild disability"; sev = Severity.mild; }
    else if (score >= 41) { cat = "Moderate disability"; sev = Severity.moderate; }
    else if (score >= 21) { cat = "Severe disability"; sev = Severity.severe; }
    else { cat = "Very severe disability"; sev = Severity.severe; }
    final bands = [
      band("100 — Independent", "100", score == 100, Severity.normal),
      band("61–99 — Mild disability", "61–99", score >= 61 && score < 100, Severity.mild),
      band("41–60 — Moderate disability", "41–60", score >= 41 && score <= 60, Severity.moderate),
      band("21–40 — Severe disability", "21–40", score >= 21 && score <= 40, Severity.severe),
      band("0–20 — Very severe disability", "0–20", score <= 20, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Barthel Index", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Category", 'value': cat}], interpretation: "Barthel $score/100 — $cat. Lower score indicates greater dependence in ADL.", details: [{'label': "Total", 'value': "$score/100"}], formula: "10 ADL items 0–5/0–10/0–15 → 0–100", bands: bands, notes: ["Barthel measures ADL dependence, not stroke severity.", "100 is fully independent."]);
  },
  'rass': (i){
    final rass = strVal(i,'score');
    String desc;
    if (rass == '4') desc = "+4 Combative — overtly combative, violent";
    else if (rass == '3') desc = "+3 Very agitated — pulls tubes";
    else if (rass == '2') desc = "+2 Agitated — frequent non-purposeful movement";
    else if (rass == '1') desc = "+1 Restless — anxious, apprehensive";
    else if (rass == '0') desc = "0 Alert and calm";
    else if (rass == '-1') desc = "−1 Drowsy — sustained awakening >10 s with eye contact";
    else if (rass == '-2') desc = "−2 Light sedation — briefly awakens with eye contact <10 s";
    else if (rass == '-3') desc = "−3 Moderate sedation — movement but no eye contact";
    else if (rass == '-4') desc = "−4 Deep sedation — no response to voice, movement to physical stimulation";
    else desc = "−5 Unrousable — no response to voice or physical stimulation";
    Severity sev;
    if (rass == '0' || rass == '-1' || rass == '-2') sev = Severity.normal;
    else if (rass == '-3' || rass == '1') sev = Severity.mild;
    else if (rass == '-4' || rass == '2') sev = Severity.moderate;
    else sev = Severity.severe;
    final bands = [
      band("+4 — Combative", "+4", rass == '4', Severity.severe),
      band("+3 — Very agitated", "+3", rass == '3', Severity.severe),
      band("+2 — Agitated", "+2", rass == '2', Severity.moderate),
      band("+1 — Restless", "+1", rass == '1', Severity.mild),
      band("0 — Alert and calm", "0", rass == '0', Severity.normal),
      band("−1 — Drowsy", "−1", rass == '-1', Severity.normal),
      band("−2 — Light sedation", "−2", rass == '-2', Severity.normal),
      band("−3 — Moderate sedation", "−3", rass == '-3', Severity.mild),
      band("−4 — Deep sedation", "−4", rass == '-4', Severity.moderate),
      band("−5 — Unrousable", "−5", rass == '-5', Severity.severe),
    ];
    return CalcOutput(primary: {'label': "RASS", 'value': rass, 'severity': sev}, secondary: [{'label': "Description", 'value': desc}, {'label': "Target", 'value': "−2 to 0 for most ICU patients (SAT/SBT paired)"}], interpretation: "RASS $rass — $desc. Target RASS −2 to 0 for light sedation with daily SAT/SBT.", details: [{'label': "Score", 'value': rass}], formula: "Richmond Agitation-Sedation Scale +4 (combative) to −5 (unrousable)", bands: bands, notes: ["RASS −2 to 0 is target for most ICU patients with SAT/SBT.", "RASS −4 to −5 indicates deep sedation."]);
  },
  'ciwa': (i){
    int score = 0;
    score += numVal(i,'nausea').round();
    score += numVal(i,'tremor').round();
    score += numVal(i,'sweats').round();
    score += numVal(i,'anxiety').round();
    score += numVal(i,'agitation').round();
    score += numVal(i,'tactile').round();
    score += numVal(i,'auditory').round();
    score += numVal(i,'visual').round();
    score += numVal(i,'headache').round();
    score += numVal(i,'orientation').round();
    String cat; Severity sev;
    if (score < 8) { cat = "Minimal"; sev = Severity.normal; }
    else if (score <= 15) { cat = "Moderate"; sev = Severity.moderate; }
    else { cat = "Severe"; sev = Severity.severe; }
    final bands = [
      band("Minimal — < 8", "< 8", score < 8, Severity.normal),
      band("Moderate — 8–15", "8–15", score >= 8 && score <= 15, Severity.moderate),
      band("Severe — ≥ 16", "≥ 16", score >= 16, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "CIWA-Ar", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Withdrawal", 'value': cat}], interpretation: "CIWA-Ar $score — $cat withdrawal. ${score < 8 ? "Minimal — monitor, no medication." : score <= 15 ? "Moderate — symptom-triggered benzodiazepine per protocol, thiamine before glucose." : "Severe — high risk of seizures/DTs; ICU, symptom-triggered dosing, thiamine."}", details: [{'label': "Total", 'value': "$score/67"}], formula: "10 symptoms 0–7 → 0–67", bands: bands, notes: ["CIWA-Ar guides symptom-triggered benzodiazepine dosing.", "Give thiamine before glucose to prevent Wernicke's."]);
  },
  'phq9': (i){
    int score = 0;
    for (int q = 1; q <= 9; q++) { score += int.parse(strVal(i,'q$q')); }
    bool flag = strVal(i,'q9') != '0';
    String cat; Severity sev;
    if (score <= 4) { cat = "Minimal"; sev = Severity.normal; }
    else if (score <= 9) { cat = "Mild"; sev = Severity.mild; }
    else if (score <= 14) { cat = "Moderate"; sev = Severity.moderate; }
    else if (score <= 19) { cat = "Moderately severe"; sev = Severity.severe; }
    else { cat = "Severe"; sev = Severity.severe; }
    final bands = [
      band("Minimal — 0–4", "0–4", score <= 4, Severity.normal),
      band("Mild — 5–9", "5–9", score >= 5 && score <= 9, Severity.mild),
      band("Moderate — 10–14", "10–14", score >= 10 && score <= 14, Severity.moderate),
      band("Moderately severe — 15–19", "15–19", score >= 15 && score <= 19, Severity.severe),
      band("Severe — 20–27", "20–27", score >= 20, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "PHQ-9", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Depression", 'value': cat}, {'label': "Suicide risk (Q9)", 'value': flag ? "Flagged — assess immediately" : "Not flagged"}], interpretation: "PHQ-9 $score — $cat depression. ${flag ? "Q9 flagged: thoughts of self-harm — urgent safety assessment required. " : ""}${score >= 10 ? "Score ≥10 has 88% sensitivity/specificity for major depression — consider treatment and follow-up." : "Monitor and re-screen."}", details: [{'label': "Total", 'value': "$score/27"}, {'label': "Q9", 'value': flag ? "Positive" : "Negative"}], formula: "9 items 0–3 → 0–27", bands: bands, notes: ["PHQ-9 ≥10 suggests major depression.", "Q9 positive requires immediate suicide risk assessment."]);
  },
  'pedgcs': (i){
    final ageBand = strVal(i,'ageband');
    final eye = int.parse(strVal(i,'eyes'));
    final verbal = int.parse(strVal(i,'verbal'));
    final motor = int.parse(strVal(i,'motor'));
    final total = eye + verbal + motor;
    Severity sev;
    if (total >= 13) sev = Severity.normal; else if (total >= 9) sev = Severity.moderate; else sev = Severity.severe;
    final bands = [
      band("Mild — 13–15", "13–15", total >= 13, Severity.normal),
      band("Moderate — 9–12", "9–12", total >= 9 && total <= 12, Severity.moderate),
      band("Severe — 3–8", "3–8", total <= 8, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Paediatric GCS", 'value': total.toString(), 'severity': sev}, secondary: [{'label': "Eye", 'value': "$eye/4"}, {'label': "Verbal", 'value': "$verbal/5"}, {'label': "Motor", 'value': "$motor/6"}, {'label': "Age band", 'value': ageBand}], interpretation: "Paediatric GCS $total (E$eye V$verbal M$motor) — ${total >= 13 ? "mild" : total >= 9 ? "moderate" : "severe"} impairment. Paediatric verbal anchors are age-adapted.", details: [{'label': "Components", 'value': "E$eye + V$verbal + M$motor"}], formula: "Eye (1–4) + Verbal (1–5 age-adapted) + Motor (1–6) → 3–15", bands: bands, notes: ["Use paediatric verbal scale for <5 y.", "GCS ≤8 indicates coma — secure airway."]);
  },
  'westley': (i){
    int score = 0;
    score += int.parse(strVal(i,'stridor'));
    score += int.parse(strVal(i,'retractions'));
    score += int.parse(strVal(i,'airentry'));
    score += int.parse(strVal(i,'cyanosis'));
    score += int.parse(strVal(i,'loc'));
    String cat; Severity sev;
    if (score <= 2) { cat = "Mild (0–2)"; sev = Severity.normal; }
    else if (score <= 5) { cat = "Moderate (3–5)"; sev = Severity.moderate; }
    else if (score <= 11) { cat = "Severe (6–11)"; sev = Severity.severe; }
    else { cat = "Impending respiratory failure (≥12)"; sev = Severity.severe; }
    final bands = [
      band("Mild — 0–2", "0–2", score <= 2, Severity.normal),
      band("Moderate — 3–5", "3–5", score >= 3 && score <= 5, Severity.moderate),
      band("Severe — 6–11", "6–11", score >= 6 && score <= 11, Severity.severe),
      band("Impending failure — ≥12", "≥12", score >= 12, Severity.severe),
    ];
    String plan;
    if (score <= 2) plan = "Mild croup — single-dose dexamethasone 0.6 mg/kg (max 10 mg) PO/IM, home if well.";
    else if (score <= 5) plan = "Moderate — dexamethasone 0.6 mg/kg + observe 4 h; nebulised adrenaline 0.5 mL/kg (max 5 mL) of 1:1000 if stridor at rest.";
    else if (score <= 11) plan = "Severe — adrenaline + dexamethasone + oxygen, admit; prepare for intubation if not improving.";
    else plan = "Impending failure — ICU, adrenaline, dexamethasone, consider intubation.";
    return CalcOutput(primary: {'label': "Westley Croup Score", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Severity", 'value': cat}], interpretation: "Westley $score — $cat. $plan", details: [{'label': "Total", 'value': "$score/17"}], formula: "Stridor + retractions + air entry + cyanosis + consciousness → 0–17", bands: bands, notes: ["Dexamethasone 0.6 mg/kg (max 10 mg) is standard for croup.", "Adrenaline nebulisation: 0.5 mL/kg 1:1000 (max 5 mL)."]);
  },
  'pram': (i){
    int score = 0;
    score += int.parse(strVal(i,'suprasternal'));
    score += int.parse(strVal(i,'scalene'));
    score += int.parse(strVal(i,'wheeze'));
    score += int.parse(strVal(i,'airentry'));
    score += int.parse(strVal(i,'spo2'));
    String cat; Severity sev;
    if (score <= 3) { cat = "Mild"; sev = Severity.normal; }
    else if (score <= 7) { cat = "Moderate"; sev = Severity.moderate; }
    else { cat = "Severe"; sev = Severity.severe; }
    final bands = [
      band("Mild — 0–3", "0–3", score <= 3, Severity.normal),
      band("Moderate — 4–7", "4–7", score >= 4 && score <= 7, Severity.moderate),
      band("Severe — 8–12", "8–12", score >= 8, Severity.severe),
    ];
    String plan;
    if (score <= 3) plan = "Mild — inhaled salbutamol via spacer ± oral steroids if needed.";
    else if (score <= 7) plan = "Moderate — salbutamol + ipratropium + systemic steroids; reassess hourly.";
    else plan = "Severe — salbutamol + ipratropium + systemic steroids + consider IV MgSO₄ 40 mg/kg (max 2 g) and ICU.";
    return CalcOutput(primary: {'label': "PRAM", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Severity", 'value': cat}], interpretation: "PRAM $score — $cat asthma. $plan", details: [{'label': "Total", 'value': "$score/12"}], formula: "Suprasternal + scalene + wheeze + air entry + SpO₂ → 0–12", bands: bands, notes: ["PRAM predicts admission and ICU need in paediatric asthma.", "IV MgSO₄ 40 mg/kg (max 2 g) for severe."]);
  },
  'cds': (i){
    int score = 0;
    score += int.parse(strVal(i,'appearance'));
    score += int.parse(strVal(i,'eyes'));
    score += int.parse(strVal(i,'mucous'));
    score += int.parse(strVal(i,'tears'));
    String cat; Severity sev;
    if (score == 0) { cat = "No dehydration"; sev = Severity.normal; }
    else if (score <= 4) { cat = "Some dehydration (1–4)"; sev = Severity.mild; }
    else { cat = "Moderate–severe dehydration (5–8)"; sev = Severity.severe; }
    final bands = [
      band("No dehydration — 0", "0", score == 0, Severity.normal),
      band("Some dehydration — 1–4", "1–4", score >= 1 && score <= 4, Severity.mild),
      band("Moderate–severe — 5–8", "5–8", score >= 5, Severity.severe),
    ];
    String plan;
    if (score == 0) plan = "No dehydration — routine care, oral fluids.";
    else if (score <= 4) plan = "Some dehydration — ORS 50–100 mL/kg over 4 h, reassess.";
    else plan = "Moderate–severe — 20 mL/kg isotonic bolus, then ORS, admit if not improving.";
    return CalcOutput(primary: {'label': "Clinical Dehydration Scale", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Category", 'value': cat}], interpretation: "CDS $score — $cat. $plan", details: [{'label': "Total", 'value': "$score/8"}], formula: "General appearance + eyes + mucous membranes + tears (0–2 each) → 0–8", bands: bands, notes: ["CDS ≥5 predicts ≥5% weight loss (Freedman 2012).", "ORS is first-line for some dehydration."]);
  },
  'fluiddeficit': (i){
    final weight = numVal(i,'weight');
    final pct = numVal(i,'percent');
    final deficit = weight * pct * 10;
    final maintenance = weight <= 10 ? weight * 100 : weight <= 20 ? 1000 + (weight - 10) * 50 : 1500 + (weight - 20) * 20;
    final total24 = deficit + maintenance;
    final half8 = deficit / 2;
    final bands = [
      band("Mild — 3–5 %", "3–5 %", pct >= 3 && pct <= 5, Severity.mild),
      band("Moderate — 6–10 %", "6–10 %", pct > 5 && pct <= 10, Severity.moderate),
      band("Severe — > 10 %", ">10 %", pct > 10, Severity.severe),
    ];
    final active = bands.firstWhere((b) => b.active, orElse: () => bands[0]);
    return CalcOutput(primary: {'label': "Fluid deficit", 'value': r1(deficit), 'unit': "mL", 'severity': active.severity}, secondary: [{'label': "Deficit", 'value': "${r1(deficit)} mL"}, {'label': "Maintenance /24 h", 'value': "${maintenance.round()} mL"}, {'label': "Total 24 h", 'value': "${total24.round()} mL"}, {'label': "Half deficit in 8 h", 'value': "${r1(half8)} mL"}], interpretation: "For ${r1(weight)} kg at ${r1(pct)}% dehydration, deficit is ${r1(deficit)} mL (weight×%×10) + maintenance ${maintenance.round()} mL/24 h = ${total24.round()} mL total. Give half the deficit in the first 8 h. Correct hypernatraemia slowly (≤12 mEq/L/24 h) to avoid osmotic demyelination.", details: [{'label': "Weight", 'value': "${r1(weight)} kg"}, {'label': "Dehydration", 'value': "${r1(pct)} %"}], formula: "Deficit = weight(kg) × % dehydration × 10; + Holliday–Segar maintenance", bands: bands, notes: ["Hyponatraemic dehydration: use isotonic fluid; hypernatraemic: staged correction.", "Reassess after each bolus."]);
  },
  'bilirubin': (i){
    final ga = numVal(i,'ga'); final hours = numVal(i,'hours'); final tsb = numVal(i,'tsb'); final risk = boolVal(i,'risk');
    // The AAP hour- and gestation-specific tables are not embedded: thresholds are entered, never estimated.
    final photo = numVal(i,'photo'); final exchange = numVal(i,'exchange');
    if (exchange <= photo) throw CalculationError("The exchange threshold must be higher than the phototherapy threshold.");
    final esc = exchange - 2; final below = photo - tsb;
    String status; Severity sev;
    if (tsb >= exchange) { status = "At or above exchange threshold — emergency"; sev = Severity.severe; }
    else if (tsb >= esc) { status = "Escalation of care — within 2 mg/dL of exchange"; sev = Severity.severe; }
    else if (tsb >= photo) { status = "Phototherapy indicated"; sev = Severity.moderate; }
    else if (below < 2) { status = "Just below phototherapy threshold"; sev = Severity.mild; }
    else { status = "Below phototherapy threshold"; sev = Severity.normal; }
    final plan = tsb >= exchange ? "Urgent exchange transfusion assessment, intensive phototherapy and NICU transfer."
      : tsb >= esc ? "Intensive phototherapy, IV hydration, urgent bloods and NICU discussion; repeat TSB at least every 2 h."
      : tsb >= photo ? "Start intensive phototherapy and look for a cause."
      : "TSB is ${r1(below)} mg/dL below the phototherapy threshold; time the repeat test from the AAP 2022 follow-up table.";
    final early = hours < 24;
    final chart = "${risk ? "WITH" : "NO"} neurotoxicity risk factors, ${ga.floor()} weeks, ${hours.round()} h";
    final bands = [
      band("Below phototherapy", "< ${r1(photo)}", tsb < photo, below < 2 ? Severity.mild : Severity.normal),
      band("Phototherapy", "${r1(photo)} – ${r1(esc)}", tsb >= photo && tsb < esc, Severity.moderate),
      band("Escalation of care", "${r1(esc)} – ${r1(exchange)}", tsb >= esc && tsb < exchange, Severity.severe),
      band("Exchange", "≥ ${r1(exchange)}", tsb >= exchange, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Bilirubin status", 'value': status, 'severity': early && sev == Severity.normal ? Severity.moderate : sev}, secondary: [{'label': "TSB", 'value': "${r1(tsb)} mg/dL"}, {'label': "Chart you should have used", 'value': chart}, {'label': "Escalation-of-care level", 'value': "${r1(esc)} mg/dL"}], interpretation: "$status. $plan${early ? " Jaundice in the first 24 h is pathological until proven otherwise: investigate for haemolysis." : ""} Check that the thresholds you entered came from the AAP 2022 chart for: $chart.", details: [], formula: "TSB compared with the phototherapy and exchange thresholds you entered; escalation of care = exchange − 2 mg/dL", bands: bands, notes: ["CliniKit does not calculate the thresholds. Read them from the AAP 2022 charts or BiliTool.", "Risk factors: isoimmune haemolysis, G6PD deficiency or other haemolysis, sepsis, clinical instability in the last 24 h, albumin < 3 g/dL.", "Use total bilirubin; do not subtract the direct fraction."]);
  },
  'pedvitals': (i){
    final years = numVal(i,'years');
    final months = optNum(i,'months') ?? 0;
    final ageMonths = years * 12 + months;
    double ageY = ageMonths / 12;
    String hrRange, rrRange, sbpRange;
    if (ageMonths < 1) { hrRange = "110–160"; rrRange = "30–60"; sbpRange = "60–75"; }
    else if (ageMonths < 12) { hrRange = "100–150"; rrRange = "25–50"; sbpRange = "70–95"; }
    else if (ageY < 2) { hrRange = "90–140"; rrRange = "20–40"; sbpRange = "80–110"; }
    else if (ageY < 5) { hrRange = "80–120"; rrRange = "20–30"; sbpRange = "80–110"; }
    else if (ageY < 12) { hrRange = "70–110"; rrRange = "15–25"; sbpRange = "90–120"; }
    else { hrRange = "60–100"; rrRange = "12–20"; sbpRange = "90–120"; }
    String sbpVal;
    if (ageMonths < 12) sbpVal = ageMonths < 1 ? "<60" : "<70";
    else if (ageY < 10) sbpVal = "<${(70 + 2 * ageY).round()}";
    else sbpVal = "<90";
    return CalcOutput(primary: {'label': "Paediatric vitals", 'value': "HR $hrRange, RR $rrRange, SBP $sbpRange", 'severity': Severity.info}, secondary: [{'label': "HR", 'value': hrRange}, {'label': "RR", 'value': rrRange}, {'label': "SBP", 'value': sbpRange}, {'label': "Hypotension threshold", 'value': sbpVal}], interpretation: "For ${r1(ageMonths)} months (${r1(ageY)} y): HR $hrRange bpm, RR $rrRange/min, SBP $sbpRange mmHg. Hypotension threshold: $sbpVal mmHg (PALS: neonate <60, infant <70, 1–10 y <70+2×age, ≥10 y <90).", details: [{'label': "Age", 'value': "${r1(ageMonths)} mo"}], formula: "PALS vital-sign ranges + hypotension <70+2×age (1–10 y)", bands: null, notes: ["Tachycardia is earliest sign of shock in children.", "Hypotension is late — intervene before it occurs."]);
  },
  'edd': (i){
    final lmp = realDate(numVal(i,'lmpYear'), numVal(i,'lmpMonth'), numVal(i,'lmpDay'), "LMP");
    final cycle = (optNum(i,'cycle') ?? 28).round();
    final now = DateTime.now(); final today = DateTime.utc(now.year, now.month, now.day);
    if (lmp.isAfter(today)) throw CalculationError("LMP is in the future - check the date.");
    // A longer cycle means later ovulation, so both the EDD and today's gestation shift.
    final dated = lmp.add(Duration(days: cycle - 28));
    final edd = dated.add(const Duration(days: 280));
    final gaDays = math.max(today.difference(dated).inDays, 0);
    final past = gaDays > 301;
    final ga = "${gaDays ~/ 7}w ${gaDays % 7}d";
    return CalcOutput(primary: {'label': "EDD (Naegele)", 'value': dmy(edd), 'severity': Severity.info}, secondary: [{'label': "LMP", 'value': dmy(lmp)}, {'label': "GA today", 'value': past ? "Past 43 weeks" : ga}, {'label': "Cycle length used", 'value': "$cycle days"}], interpretation: "EDD ${dmy(edd)} from LMP ${dmy(lmp)} (280 days, adjusted for a $cycle-day cycle). ${past ? "This LMP is more than 43 weeks ago - check the date, or the pregnancy has ended." : "Gestation today is $ga."} Confirm with first-trimester CRL if available (more accurate).", details: [], formula: "EDD = LMP + 280 days + (cycle − 28)", bands: null, notes: ["Naegele assumes ovulation 14 days before the next period.", "First-trimester CRL is the most accurate dating method."]);
  },
  'crl': (i){
    final crl = numVal(i,'crl'); // mm
    final gaDays = (8.052 * math.sqrt(crl * 1.037) + 23.73).round();
    final y = optNum(i,'scanYear'), m = optNum(i,'scanMonth'), d = optNum(i,'scanDay');
    final given = [y,m,d].where((v) => v != null).length;
    if (given > 0 && given < 3) throw CalculationError("Enter the full scan date (year, month and day) or leave all three blank.");
    final now = DateTime.now(); final today = DateTime.utc(now.year, now.month, now.day);
    final scan = given == 3 ? realDate(y!, m!, d!, "scan") : today;
    if (scan.isAfter(today)) throw CalculationError("Scan date is in the future - check the date.");
    final edd = scan.add(Duration(days: 280 - gaDays));
    final nowGa = gaDays + today.difference(scan).inDays;
    String wd(int n) => "${n ~/ 7}w ${n % 7}d";
    return CalcOutput(primary: {'label': "GA at scan (CRL)", 'value': wd(gaDays), 'severity': Severity.info}, secondary: [{'label': "EDD", 'value': dmy(edd)}, {'label': "Scan date", 'value': given == 3 ? dmy(scan) : "Today (${dmy(scan)})"}, {'label': "GA today", 'value': nowGa > 301 ? "Past 43 weeks" : wd(nowGa)}], interpretation: "CRL ${r1(crl)} mm → ${wd(gaDays)} at the scan by Robinson–Fleming. EDD ${dmy(edd)}.${given == 3 ? "" : " Assumes the scan was done today; enter the scan date if not."}", details: [{'label': "CRL", 'value': "${r1(crl)} mm"}], formula: "GA (days) = 8.052 × √(1.037 × CRL) + 23.73", bands: null, notes: ["Most accurate from 7 to 13 weeks; above 84 mm use head circumference."]);
  },
  'bishop': (i){
    int score = 0;
    score += int.parse(strVal(i,'dilation'));
    score += int.parse(strVal(i,'effacement'));
    score += int.parse(strVal(i,'station'));
    score += int.parse(strVal(i,'consistency'));
    score += int.parse(strVal(i,'position'));
    String fav; Severity sev;
    if (score >= 8) { fav = "Favourable — high likelihood of vaginal delivery with induction"; sev = Severity.normal; }
    else if (score >= 6) { fav = "Intermediate — induction possible, higher failure risk"; sev = Severity.mild; }
    else { fav = "Unfavourable — consider cervical ripening (prostaglandin/balloon)"; sev = Severity.moderate; }
    final bands = [
      band("Unfavourable — 0–5", "0–5", score <= 5, Severity.moderate),
      band("Intermediate — 6–7", "6–7", score >= 6 && score <= 7, Severity.mild),
      band("Favourable — 8–13", "8–13", score >= 8, Severity.normal),
    ];
    return CalcOutput(primary: {'label': "Bishop Score", 'value': score.toString(), 'severity': sev}, secondary: [{'label': " favourability", 'value': fav}], interpretation: "Bishop $score/13 — $fav. Bishop ≥8 predicts successful induction; ≤5 suggests ripening.", details: [{'label': "Total", 'value': "$score/13"}], formula: "Dilation + effacement + station + consistency + position → 0–13", bands: bands, notes: ["Bishop ≥8 is favourable for induction.", "≤5 consider prostaglandin or Foley balloon."]);
  },
  'iomgain': (i){
    final w = numVal(i,'weight');
    final h = numVal(i,'height')/100;
    final bmi = w/(h*h);
    String rec; Severity sev;
    if (bmi < 18.5) { rec = "12.5–18 kg (28–40 lb)"; sev = Severity.info; }
    else if (bmi < 25) { rec = "11.5–16 kg (25–35 lb)"; sev = Severity.info; }
    else if (bmi < 30) { rec = "7–11.5 kg (15–25 lb)"; sev = Severity.info; }
    else { rec = "5–9 kg (11–20 lb)"; sev = Severity.info; }
    final bands = [
      band("Underweight — 12.5–18 kg", "<18.5", bmi < 18.5, Severity.info),
      band("Normal — 11.5–16 kg", "18.5–24.9", bmi >= 18.5 && bmi < 25, Severity.info),
      band("Overweight — 7–11.5 kg", "25–29.9", bmi >= 25 && bmi < 30, Severity.moderate),
      band("Obese — 5–9 kg", "≥30", bmi >= 30, Severity.moderate),
    ];
    // On-track check: first-trimester allowance then the IOM weekly rate range.
    final cw = optNum(i,'currentWeight'), wk = optNum(i,'currentWeeks');
    if ((cw == null) != (wk == null)) throw CalculationError("Enter both current weight and gestation for the on-track check, or leave both blank.");
    String? track; double? gain;
    if (cw != null && wk != null) {
      final rate = bmi < 18.5 ? [0.44,0.58] : bmi < 25 ? [0.35,0.50] : bmi < 30 ? [0.23,0.33] : [0.17,0.27];
      final late = math.max(wk - 13, 0);
      final lo = (wk < 13 ? 0.0 : 0.5) + rate[0]*late, hi = 2.0 + rate[1]*late;
      gain = cw - w;
      track = "${gain < lo ? "Below" : gain > hi ? "Above" : "Within"} expected range (${r1(lo)}–${r1(hi)} kg at ${r1(wk)} weeks)";
      sev = gain < lo || gain > hi ? Severity.moderate : Severity.normal;
    }
    return CalcOutput(primary: {'label': "IOM Weight Gain", 'value': rec, 'severity': sev}, secondary: [{'label': "BMI", 'value': r1(bmi)}, if (track != null) {'label': "Gain so far", 'value': "${r1(gain!)} kg"}, if (track != null) {'label': "On track", 'value': track}], interpretation: "${track != null ? "Gain so far ${r1(gain!)} kg: $track. " : ""}For BMI ${r1(bmi)}, IOM recommends total gain $rec during pregnancy. Rate ≈ 0.4–0.5 kg/wk in 2nd/3rd trimester for normal BMI.", details: [{'label': "BMI", 'value': r1(bmi)}], formula: "IOM 2009: underweight 12.5–18, normal 11.5–16, overweight 7–11.5, obese 5–9 kg", bands: bands, notes: ["IOM 2009 gestational weight gain guidelines.", "Excess gain predicts macrosomia and caesarean."]);
  },
  'fgscore': (i){
    int total = 0;
    for (var k in ['lip','chin','chest','upabd','lowabd','uparm','thigh','upback','lowback']) {
      total += int.parse(strVal(i,k));
    }
    String cat; Severity sev;
    if (total < 8) { cat = "Normal (<8)"; sev = Severity.normal; }
    else if (total <= 15) { cat = "Mild hirsutism (8–15)"; sev = Severity.mild; }
    else { cat = "Moderate–severe hirsutism (>15)"; sev = Severity.severe; }
    final bands = [
      band("Normal — <8", "<8", total < 8, Severity.normal),
      band("Mild — 8–15", "8–15", total >= 8 && total <= 15, Severity.mild),
      band("Moderate–severe — >15", ">15", total > 15, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Ferriman–Gallwey", 'value': total.toString(), 'severity': sev}, secondary: [{'label': "Category", 'value': cat}], interpretation: "Ferriman–Gallwey $total/36 — $cat. Score ≥8 indicates hirsutism; evaluate for PCOS, androgen excess.", details: [{'label': "Total", 'value': "$total/36"}], formula: "9 areas 0–4 each → 0–36", bands: bands, notes: ["Modified Ferriman–Gallwey 9-area score.", "≥8 is hirsutism threshold."]);
  },
  'rmi': (i){
    final ca125 = numVal(i,'ca125');
    final menopause = strVal(i,'menopause') == '3' ? 3 : 1;
    // Calculate ultrasound score from checkboxes: 0 features=0, 1 feature=1, 2+ features=3
    int uFeatures = 0;
    if (boolVal(i,'uMultilocular')) uFeatures++;
    if (boolVal(i,'uSolid')) uFeatures++;
    if (boolVal(i,'uBilateral')) uFeatures++;
    if (boolVal(i,'uAscites')) uFeatures++;
    if (boolVal(i,'uMets')) uFeatures++;
    final ultrasound = uFeatures == 0 ? 0 : uFeatures == 1 ? 1 : 3;
    final rmi = ca125 * menopause * ultrasound;
    String risk; Severity sev;
    if (rmi < 25) { risk = "Low (<25)"; sev = Severity.normal; }
    else if (rmi < 200) { risk = "Intermediate (25–200)"; sev = Severity.moderate; }
    else { risk = "High (≥200)"; sev = Severity.severe; }
    final bands = [
      band("Low — <25", "<25", rmi < 25, Severity.normal),
      band("Intermediate — 25–200", "25–200", rmi >= 25 && rmi < 200, Severity.moderate),
      band("High — ≥200", "≥200", rmi >= 200, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "RMI", 'value': r1(rmi), 'severity': sev}, secondary: [{'label': "Risk", 'value': risk}, {'label': "CA125", 'value': r1(ca125)}, {'label': "Menopause", 'value': menopause == 3 ? "Post (×3)" : "Pre (×1)"}, {'label': "Ultrasound score", 'value': ultrasound.toString()}], interpretation: "RMI ${r1(rmi)} — $risk risk of ovarian malignancy. RMI ≥200 has high sensitivity for malignancy; refer to gynae-oncology.", details: [{'label': "RMI", 'value': r1(rmi)}], formula: "RMI = CA125 × menopause (1/3) × ultrasound (0–5)", bands: bands, notes: ["RMI ≥200: refer to gynae-oncology.", "RMI <25: low risk, manage in general gynaecology."]);
  },
  'gdm': (i){
    final test = strVal(i,'test');
    final vals = <String,double?>{'Fasting': optNum(i,'fasting'), '1-h': optNum(i,'g1h'), '2-h': optNum(i,'g2h'), '3-h': optNum(i,'g3h')};
    if (test == '50') {
      final g = vals['1-h']; if (g == null) throw CalculationError("Enter the 1-hour glucose for the 50 g screen.");
      final positive = g >= 140;
      return CalcOutput(primary: {'label': "50 g GCT screen", 'value': positive ? "Positive screen" : "Negative screen", 'severity': positive ? Severity.moderate : Severity.normal}, secondary: [{'label': "1-h", 'value': "${r1(g)} mg/dL (≥140 = +)"}], interpretation: positive ? "1-hour glucose ${r1(g)} mg/dL — positive screen, not a diagnosis. Proceed to the 100 g 3-hour OGTT." : "1-hour glucose ${r1(g)} mg/dL is below 140 mg/dL — screen negative. ${g >= 130 ? "Note: some centres use a 130 or 135 mg/dL cut-off, which this result meets or approaches." : ""}", details: [], formula: "50 g screen: 1-h ≥ 140 mg/dL (130–135 in some centres)", bands: [band("Negative", "< 140", !positive, Severity.normal), band("Positive — needs OGTT", "≥ 140", positive, Severity.moderate)], notes: ["The 50 g test screens only; diagnosis needs an OGTT."]);
    }
    final hundred = test == '100';
    final cut = hundred ? <String,double>{'Fasting':95,'1-h':180,'2-h':155,'3-h':140} : <String,double>{'Fasting':92,'1-h':180,'2-h':153};
    final need = hundred ? 2 : 1;
    final entered = cut.keys.where((k) => vals[k] != null).toList();
    if (entered.isEmpty) throw CalculationError("Enter at least one glucose value.");
    final high = entered.where((k) => vals[k]! >= cut[k]!).length;
    final missing = cut.length - entered.length;
    final gdm = high >= need;
    final incomplete = !gdm && high + missing >= need;
    final value = gdm ? "GDM — $high threshold${high == 1 ? '' : 's'} met" : incomplete ? "Incomplete — cannot exclude GDM" : "Normal";
    final sev = gdm ? Severity.moderate : incomplete ? Severity.borderline : Severity.normal;
    final name = hundred ? "100 g OGTT (Carpenter–Coustan, 2 or more values)" : "75 g OGTT (IADPSG, 1 or more values)";
    return CalcOutput(primary: {'label': "GDM", 'value': value, 'severity': sev}, secondary: [for (final k in entered) {'label': k, 'value': "${r1(vals[k]!)} mg/dL (≥${r1(cut[k]!)} = +)"}], interpretation: gdm ? "Gestational diabetes by $name. Start diet and glucose monitoring; add insulin if targets are not met." : incomplete ? "No diagnosis yet by $name, but $missing value(s) are missing, so GDM is not excluded." : "GDM not diagnosed by $name.", details: [], formula: hundred ? "Fasting ≥95, 1-h ≥180, 2-h ≥155, 3-h ≥140 mg/dL (2+ = GDM)" : "Fasting ≥92, 1-h ≥180, 2-h ≥153 mg/dL (1+ = GDM)", bands: [band("Normal", "< $need above threshold", !gdm && !incomplete, Severity.normal), band("Incomplete", "values missing", incomplete, Severity.borderline), band("GDM", "≥ $need above threshold", gdm, Severity.moderate)], notes: ["Fasting ≥126 mg/dL or 2-h ≥200 mg/dL suggests overt diabetes — confirm."]);
  },
  'vbac': (i){
    int score = 0;
    for (final k in ['age','vaghist','reason','effacement','dilation']) { score += int.parse(strVal(i,k)); }
    if (boolVal(i,'contra')) {
      return CalcOutput(primary: {'label': "VBAC", 'value': "Contraindicated", 'severity': Severity.severe}, secondary: [{'label': "Score", 'value': "Not applicable"}], interpretation: "An absolute contraindication is present, so a trial of labour is not advised and no success estimate is given. Plan caesarean birth.", details: [], formula: "Flamm–Geiger score does not apply when VBAC is contraindicated", bands: null, notes: ["Classical or T incision and prior uterine rupture carry a high rupture risk."]);
    }
    // Observed success by score, Flamm & Geiger 1997.
    final pct = score <= 2 ? 49 : score == 3 ? 60 : score == 4 ? 67 : score == 5 ? 77 : score == 6 ? 89 : score == 7 ? 93 : 95;
    final cat = pct >= 70 ? "High chance" : pct >= 50 ? "Moderate chance" : "Low chance";
    final bands = [
      band("0–2 — 49 %", "0–2", score <= 2, Severity.moderate),
      band("3–4 — 60–67 %", "3–4", score >= 3 && score <= 4, Severity.mild),
      band("5–7 — 77–93 %", "5–7", score >= 5 && score <= 7, Severity.normal),
      band("8–10 — 95 %", "8–10", score >= 8, Severity.normal),
    ];
    return CalcOutput(primary: {'label': "VBAC success", 'value': "$pct %", 'severity': bands.firstWhere((b) => b.active).severity}, secondary: [{'label': "Category", 'value': cat}, {'label': "Score", 'value': "$score/10"}], interpretation: "Flamm–Geiger $score/10 — about $pct % of women with this score delivered vaginally. Counsel on risks: uterine rupture 0.5–1 %, transfusion, emergency CS.", details: [{'label': "Score", 'value': "$score"}], formula: "Age + prior vaginal birth + indication + effacement + dilation → 0–10", bands: bands, notes: ["Assessed on admission in labour.", "Prior vaginal delivery is the strongest predictor."]);
  },
  'epds': (i){
    int total = 0;
    for (int q = 1; q <= 10; q++) { total += int.parse(strVal(i,'q$q')); }
    String cat; Severity sev;
    if (total < 10) { cat = "Low score"; sev = Severity.normal; }
    else if (total <= 12) { cat = "Possible depression"; sev = Severity.mild; }
    else { cat = "Probable depression (≥13)"; sev = Severity.severe; }
    final selfHarm = int.parse(strVal(i,'q10')) > 0;
    if (selfHarm) sev = Severity.severe;
    final bands = [
      band("Low — 0–9", "0–9", total < 10, Severity.normal),
      band("Possible — 10–12", "10–12", total >= 10 && total <= 12, Severity.mild),
      band("Probable — ≥13", "≥13", total >= 13, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "EPDS", 'value': total.toString(), 'severity': sev}, secondary: [{'label': "Self-harm (Q10)", 'value': selfHarm ? "POSITIVE — urgent safety assessment now" : "Negative"}, {'label': "Category", 'value': cat}], interpretation: "${selfHarm ? "Self-harm answer is positive: urgent same-day safety assessment is needed whatever the total. " : ""}EPDS $total/30 — $cat. EPDS ≥13 suggests probable postpartum depression; 10–12 possible. This is a screen, not a diagnosis.", details: [{'label': "Total", 'value': "$total/30"}], formula: "10 items 0–3 → 0–30", bands: bands, notes: ["EPDS ≥13: probable depression, needs clinical interview.", "Q10 self-harm item requires immediate assessment."]);
  },
  'asa': (i){
    final asa = strVal(i,'cls'); final e = boolVal(i,'emergency') && asa != '6';
    final shown = "${const {'1':'I','2':'II','3':'III','4':'IV','5':'V','6':'VI'}[asa] ?? asa}${e ? 'E' : ''}";
    String desc;
    if (asa == '1') desc = "Healthy patient";
    else if (asa == '2') desc = "Mild systemic disease";
    else if (asa == '3') desc = "Severe systemic disease";
    else if (asa == '4') desc = "Severe disease that is life-threatening";
    else if (asa == '5') desc = "Moribund — not expected to survive without operation";
    else desc = "Brain-dead donor";
    Severity sev;
    if (asa == '1' || asa == '2') sev = Severity.normal;
    else if (asa == '3') sev = Severity.moderate;
    else sev = Severity.severe;
    final bands = [
      band("ASA I — Healthy", "I", asa == '1', Severity.normal),
      band("ASA II — Mild systemic", "II", asa == '2', Severity.normal),
      band("ASA III — Severe systemic", "III", asa == '3', Severity.moderate),
      band("ASA IV — Life-threatening", "IV", asa == '4', Severity.severe),
      band("ASA V — Moribund", "V", asa == '5', Severity.severe),
      band("ASA VI — Brain-dead", "VI", asa == '6', Severity.severe),
    ];
    return CalcOutput(primary: {'label': "ASA Physical Status", 'value': "ASA $shown", 'severity': sev}, secondary: [{'label': "Description", 'value': desc}, {'label': "Emergency", 'value': e ? "Yes (E)" : "No"}], interpretation: "ASA $shown — $desc. ASA predicts perioperative mortality and guides anaesthetic planning.", details: [{'label': "ASA", 'value': asa}], formula: "ASA I–VI by systemic disease severity", bands: bands, notes: ["ASA I–II low mortality; III–V higher.", "ASA must be documented pre-op."]);
  },
  'charlson': (i){
    int score = 0;
    for (final k in ['mi','chf','pvd','cvd','dementia','copd','ctd','pud']) { if (boolVal(i,k)) score += 1; }
    for (final k in ['hemiplegia','ckd']) { if (boolVal(i,k)) score += 2; }
    // Graded conditions count once, at the more severe grade.
    if (boolVal(i,'dmcomp')) score += 2; else if (boolVal(i,'dm')) score += 1;
    if (boolVal(i,'liversev')) score += 3; else if (boolVal(i,'livermild')) score += 1;
    if (boolVal(i,'mets')) score += 6; else if (boolVal(i,'tumour')) score += 2;
    if (boolVal(i,'aids')) score += 6;
    final agePts = int.parse(strVal(i,'age'));
    final comorbid = score;
    score += agePts;
    final survival = 100 * math.pow(0.983, math.exp(0.9 * score)).toDouble();
    final surv = survival < 1 ? "< 1 %" : "~${survival.round()} %";
    final bands = [
      band("0 — no comorbidity burden", "0", score == 0, Severity.normal),
      band("1–2 — mild", "1–2", score >= 1 && score <= 2, Severity.mild),
      band("3–4 — moderate", "3–4", score >= 3 && score <= 4, Severity.moderate),
      band("≥5 — severe", "≥5", score >= 5, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Charlson Comorbidity Index", 'value': score.toString(), 'severity': bands.firstWhere((b) => b.active).severity}, secondary: [{'label': "Estimated 10-yr survival", 'value': surv}, {'label': "Comorbidity points", 'value': "$comorbid"}, {'label': "Age points", 'value': "$agePts"}], interpretation: "Age-adjusted Charlson $score — estimated 10-year survival $surv. Informs perioperative risk and goals of care.", details: [{'label': "Score", 'value': "$score"}], formula: "Comorbidities + age points; 10-yr survival = 0.983^(e^(0.9 × score))", bands: bands, notes: ["The survival equation comes from a 1980s cohort and is likely pessimistic today, e.g. for AIDS.", "Diabetes, liver disease and tumour count once, at the worse grade."]);
  },
  'rcri': (i){
    int score = 0;
    if (boolVal(i,'ihd')) score++;
    if (boolVal(i,'chf')) score++;
    if (boolVal(i,'cvd')) score++;
    if (boolVal(i,'dm')) score++;
    if (boolVal(i,'cr')) score++;
    if (boolVal(i,'highsurg')) score++;
    String risk;
    if (score == 0) risk = "0.4 %"; else if (score == 1) risk = "0.9 %"; else if (score == 2) risk = "6.6 %"; else risk = "11 %";
    final bands = [
      band("0 — 0.4 % major cardiac event", "0", score == 0, Severity.normal),
      band("1 — 0.9 %", "1", score == 1, Severity.mild),
      band("2 — 6.6 %", "2", score == 2, Severity.moderate),
      band("≥3 — 11 %", "≥3", score >= 3, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "RCRI", 'value': score.toString(), 'severity': score >= 2 ? Severity.severe : score == 1 ? Severity.moderate : Severity.normal}, secondary: [{'label': "Major cardiac event", 'value': risk}], interpretation: "RCRI $score — major cardiac event risk $risk (MI, cardiac arrest, death) after non-cardiac surgery. RCRI ≥2 is high risk; consider BNP and optimisation.", details: [{'label': "Score", 'value': "$score/6"}], formula: "IHD + CHF + CVD + insulin-DM + Cr≥2 + high-risk surgery → 0–6", bands: bands, notes: ["RCRI predicts 30-day major cardiac events.", "High-risk surgery: intrathoracic, intraperitoneal, suprainguinal vascular."]);
  },
  'surgapgar': (i){
    int ebl = numVal(i,'ebl').round();
    int mapLow = numVal(i,'lowmap').round();
    int hrLow = numVal(i,'lowhr').round();
    int eblPts, mapPts, hrPts;
    if (ebl <= 100) eblPts = 3; else if (ebl <= 600) eblPts = 2; else if (ebl <= 1000) eblPts = 1; else eblPts = 0;
    if (mapLow >= 70) mapPts = 3; else if (mapLow >= 55) mapPts = 2; else if (mapLow >= 40) mapPts = 1; else mapPts = 0;
    final brady = boolVal(i,'brady');
    if (brady) hrPts = 0; else if (hrLow <= 55) hrPts = 4; else if (hrLow <= 65) hrPts = 3; else if (hrLow <= 75) hrPts = 2; else if (hrLow <= 85) hrPts = 1; else hrPts = 0;
    int score = eblPts + mapPts + hrPts;
    String risk;
    if (score >= 8) risk = "Low — major complication <5 %"; else if (score >= 5) risk = "Intermediate — 5–15 %"; else risk = "High — >15 %";
    final bands = [
      band("8–10 — Low", "8–10", score >= 8, Severity.normal),
      band("5–7 — Intermediate", "5–7", score >= 5 && score <= 7, Severity.moderate),
      band("0–4 — High", "0–4", score <= 4, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Surgical Apgar", 'value': score.toString(), 'severity': score >= 8 ? Severity.normal : score >= 5 ? Severity.moderate : Severity.severe}, secondary: [{'label': "Risk", 'value': risk}, {'label': "EBL", 'value': "$ebl mL ($eblPts pts)"}, {'label': "Lowest MAP", 'value': "$mapLow mmHg ($mapPts pts)"}, {'label': "Lowest HR", 'value': "$hrLow bpm ($hrPts pts${brady ? ', pathologic bradyarrhythmia' : ''})"}], interpretation: "Surgical Apgar $score/10 — $risk of major complications (Gawande 2007). Score from EBL, lowest MAP and lowest HR intra-op.", details: [{'label': "Total", 'value': "$score/10"}], formula: "EBL (0–3) + lowest MAP (0–3) + lowest HR (0–4) → 0–10", bands: bands, notes: ["Surgical Apgar predicts 30-day major complications and death."]);
  },
  'stopbang': (i){
    int score = 0;
    if (boolVal(i,'snore')) score++;
    if (boolVal(i,'tired')) score++;
    if (boolVal(i,'observed')) score++;
    if (boolVal(i,'pressure')) score++;
    if (boolVal(i,'bmi')) score++;
    if (boolVal(i,'age')) score++;
    if (boolVal(i,'neck')) score++;
    if (boolVal(i,'gender')) score++;
    String risk; Severity sev;
    if (score <= 2) { risk = "Low — 0–2"; sev = Severity.normal; }
    else if (score <= 4) { risk = "Intermediate — 3–4"; sev = Severity.moderate; }
    else { risk = "High — 5–8"; sev = Severity.severe; }
    final bands = [
      band("Low — 0–2", "0–2", score <= 2, Severity.normal),
      band("Intermediate — 3–4", "3–4", score >= 3 && score <= 4, Severity.moderate),
      band("High — 5–8", "5–8", score >= 5, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "STOP-Bang", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "OSA risk", 'value': risk}], interpretation: "STOP-Bang $score/8 — $risk risk of obstructive sleep apnoea. High score predicts difficult airway and postoperative respiratory complications; consider sleep study and CPAP.", details: [{'label': "Score", 'value': "$score/8"}], formula: "Snoring, Tired, Observed apnoea, Pressure, BMI>35, Age>50, Neck>40 cm, Gender male → 0–8", bands: bands, notes: ["STOP-Bang ≥3 is intermediate risk; ≥5 high risk for OSA.", "High score: counsel on postoperative monitoring."]);
  },
  'cfs': (i){
    final cfs = strVal(i,'cfs');
    String desc;
    if (cfs == '1') desc = "Very fit — robust, active, energetic";
    else if (cfs == '2') desc = "Well — no active disease";
    else if (cfs == '3') desc = "Managing well — medical problems controlled";
    else if (cfs == '4') desc = "Vulnerable — not dependent but slowed";
    else if (cfs == '5') desc = "Mildly frail — needs help with IADL";
    else if (cfs == '6') desc = "Moderately frail — needs help with ADL";
    else if (cfs == '7') desc = "Severely frail — completely dependent";
    else if (cfs == '8') desc = "Very severely frail — completely dependent, end-of-life";
    else desc = "Terminally ill — life expectancy <6 mo";
    Severity sev;
    if (cfs == '1' || cfs == '2' || cfs == '3') sev = Severity.normal;
    else if (cfs == '4' || cfs == '5') sev = Severity.mild;
    else if (cfs == '6') sev = Severity.moderate;
    else sev = Severity.severe;
    final bands = [
      band("1–3 — Fit to managing well", "1–3", cfs == '1' || cfs == '2' || cfs == '3', Severity.normal),
      band("4–5 — Vulnerable to mildly frail", "4–5", cfs == '4' || cfs == '5', Severity.mild),
      band("6 — Moderately frail", "6", cfs == '6', Severity.moderate),
      band("7–9 — Severely frail to terminally ill", "7–9", cfs == '7' || cfs == '8' || cfs == '9', Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Clinical Frailty Scale", 'value': "CFS $cfs", 'severity': sev}, secondary: [{'label': "Description", 'value': desc}], interpretation: "CFS $cfs — $desc. Frailty predicts mortality, complications and length of stay; inform shared decision-making and pre-habilitation.", details: [{'label': "CFS", 'value': cfs}], formula: "Rockwood CFS 1 (very fit) – 9 (terminally ill)", bands: bands, notes: ["CFS ≥5 is frail; ≥6 is frail with ADL dependence.", "Frailty is independent of age."]);
  },
  'ariscat': (i){
    int score = 0;
    final age = strVal(i,'age');
    if (age == '16') score += 16; else if (age == '3') score += 3;
    final spo2 = strVal(i,'spo2');
    if (spo2 == '24') score += 24; else if (spo2 == '8') score += 8;
    if (strVal(i,'anemia') == '11') score += 11;
    if (strVal(i,'infection') == '17') score += 17; else if (strVal(i,'infection') == '10') score += 10;
    final site = strVal(i,'site');
    if (site == '15') score += 15; else if (site == '24') score += 24;
    final duration = strVal(i,'duration');
    if (duration == '23') score += 23; else if (duration == '16') score += 16;
    if (strVal(i,'emergency') == '8') score += 8;
    String risk; Severity sev;
    if (score < 26) { risk = "Low — 1.6 %"; sev = Severity.normal; }
    else if (score <= 44) { risk = "Intermediate — 13.3 %"; sev = Severity.moderate; }
    else { risk = "High — 42.1 %"; sev = Severity.severe; }
    final bands = [
      band("Low — 1.6 % PPC", "<26", score < 26, Severity.normal),
      band("Intermediate — 13.3 %", "26–44", score >= 26 && score <= 44, Severity.moderate),
      band("High — 42.1 %", "≥45", score >= 45, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "ARISCAT", 'value': score.toString(), 'severity': sev}, secondary: [{'label': "Postop pulmonary complications", 'value': risk}], interpretation: "ARISCAT $score — $risk. ARISCAT predicts postoperative pulmonary complications (respiratory infection, effusion, atelectasis, pneumothorax, bronchospasm, aspiration).", details: [{'label': "Score", 'value': "$score"}], formula: "Age + SpO₂ + anaemia + respiratory + incision + duration + emergency → 0–123", bands: bands, notes: ["ARISCAT 26–44 intermediate, ≥45 high risk for PPC.", "High score: consider lung-protective ventilation and physiotherapy."]);
  },
  'apache2': (i){
    // Knaus 1985 point tables. Each band list is [lower bound, points], highest first.
    int pts(double v, List<List<num>> table, int below) { for (final t in table) { if (v >= t[0]) return t[1].toInt(); } return below; }
    final pao2 = optNum(i,'pao2'); final aado2 = optNum(i,'aado2'); final ph = optNum(i,'ph'); final hco3 = optNum(i,'hco3');
    if (pao2 == null && aado2 == null) throw CalculationError("Enter PaO₂ (FiO₂ < 0.5) or the A–a gradient (FiO₂ ≥ 0.5).");
    if (pao2 != null && aado2 != null) throw CalculationError("Enter either PaO₂ or the A–a gradient, not both.");
    if (ph == null && hco3 == null) throw CalculationError("Enter arterial pH, or serum bicarbonate if no blood gas is available.");
    final gcs = numVal(i,'gcs').round();
    final arf = boolVal(i,'arf');
    final crPts = pts(numVal(i,'cr'), [[3.5,4],[2,3],[1.5,2],[0.6,0]], 2);
    final items = <String,int>{
      'Temperature': pts(numVal(i,'temp'), [[41,4],[39,3],[38.5,1],[36,0],[34,1],[32,2],[30,3]], 4),
      'MAP': pts(numVal(i,'map'), [[160,4],[130,3],[110,2],[70,0],[50,2]], 4),
      'Heart rate': pts(numVal(i,'hr'), [[180,4],[140,3],[110,2],[70,0],[55,2],[40,3]], 4),
      'Respiratory rate': pts(numVal(i,'rr'), [[50,4],[35,3],[25,1],[12,0],[10,1],[6,2]], 4),
      'Oxygenation': aado2 != null
        ? pts(aado2, [[500,4],[350,3],[200,2]], 0)
        : (pao2! > 70 ? 0 : pao2 > 60 ? 1 : pao2 >= 55 ? 3 : 4),
      if (ph != null) 'Arterial pH': pts(ph, [[7.7,4],[7.6,3],[7.5,1],[7.33,0],[7.25,2],[7.15,3]], 4)
      else 'Bicarbonate': pts(hco3!, [[52,4],[41,3],[32,1],[22,0],[18,2],[15,3]], 4),
      'Sodium': pts(numVal(i,'na'), [[180,4],[160,3],[155,2],[150,1],[130,0],[120,2],[111,3]], 4),
      'Potassium': pts(numVal(i,'k'), [[7,4],[6,3],[5.5,1],[3.5,0],[3,1],[2.5,2]], 4),
      'Creatinine': arf ? crPts * 2 : crPts,
      'Haematocrit': pts(numVal(i,'hct'), [[60,4],[50,2],[46,1],[30,0],[20,2]], 4),
      'White cells': pts(numVal(i,'wbc'), [[40,4],[20,2],[15,1],[3,0],[1,2]], 4),
      'GCS (15 − GCS)': 15 - gcs,
    };
    final aps = items.values.fold<int>(0, (a,b) => a + b);
    final age = numVal(i,'age');
    final agePts = age >= 75 ? 6 : age >= 65 ? 5 : age >= 55 ? 3 : age >= 45 ? 2 : 0;
    final chronic = int.parse(strVal(i,'chronic'));
    final total = aps + agePts + chronic;
    final mort = total <= 4 ? 4 : total <= 9 ? 8 : total <= 14 ? 15 : total <= 19 ? 25 : total <= 24 ? 40 : total <= 29 ? 55 : total <= 34 ? 75 : 85;
    final cat = total <= 9 ? "Low" : total <= 19 ? "Moderate" : total <= 29 ? "High" : "Very high";
    final bands = [
      band("0–9 — Low (4–8 %)", "0–9", total <= 9, Severity.normal),
      band("10–19 — Moderate (15–25 %)", "10–19", total >= 10 && total <= 19, Severity.moderate),
      band("20–29 — High (40–55 %)", "20–29", total >= 20 && total <= 29, Severity.severe),
      band("≥30 — Very high (75–85 %)", "≥30", total >= 30, Severity.severe),
    ];
    return CalcOutput(primary: {'label': "APACHE II", 'value': total.toString(), 'severity': total >= 20 ? Severity.severe : total >= 10 ? Severity.moderate : Severity.normal}, secondary: [{'label': "Mortality", 'value': "~$mort %"}, {'label': "Acute physiology", 'value': "$aps"}, {'label': "Age points", 'value': "$agePts"}, {'label': "Chronic health", 'value': "$chronic"}], interpretation: "APACHE II $total — $cat risk, approximate non-operative hospital mortality ~$mort %. Severity benchmark for groups of ICU patients, not a prognosis for an individual.", details: items.entries.map((e) => {'label': e.key, 'value': "${e.value}"}).toList(), formula: "Acute Physiology (12 variables) + age (0–6) + chronic health (0–5) → 0–71", bands: bands, notes: ["Use the worst values from the first 24 h of ICU admission.", "Creatinine points are doubled in acute renal failure."]);
  },
  'hinchey': (i){
    final hinchey = strVal(i,'stage');
    String desc, plan; Severity sev;
    if (hinchey == '1') { desc = "I — Pericolic abscess / confined inflammation"; plan = "Antibiotics ± percutaneous drainage if >3 cm"; sev = Severity.mild; }
    else if (hinchey == '2') { desc = "II — Pelvic, distant intra-abdominal or retroperitoneal abscess"; plan = "CT-guided drainage + antibiotics; surgery if fails"; sev = Severity.moderate; }
    else if (hinchey == '3') { desc = "III — Generalised purulent peritonitis"; plan = "Emergency surgery — Hartmann's or primary anastomosis with washout"; sev = Severity.severe; }
    else { desc = "IV — Faecal peritonitis"; plan = "Emergency surgery — resection + stoma, ICU"; sev = Severity.severe; }
    final bands = [
      band("I — Pericolic abscess", "1", hinchey == '1', Severity.mild),
      band("II — Distant abscess", "2", hinchey == '2', Severity.moderate),
      band("III — Purulent peritonitis", "3", hinchey == '3', Severity.severe),
      band("IV — Faecal peritonitis", "4", hinchey == '4', Severity.severe),
    ];
    return CalcOutput(primary: {'label': "Hinchey", 'value': "Stage $hinchey", 'severity': sev}, secondary: [{'label': "Description", 'value': desc}, {'label': "Management", 'value': plan}], interpretation: "Hinchey Stage $hinchey — $desc. $plan", details: [{'label': "Stage", 'value': hinchey}], formula: "Hinchey I–IV by CT/surgical findings in diverticulitis", bands: bands, notes: ["Hinchey guides diverticulitis management: I–II antibiotics/drainage, III–IV surgery."]);
  },


};

CalculatorMeta? getCalculator(String id){ for(final c in calculators) if(c.id==id) return c; return null; }
void validateAgainstFields(Map<String,dynamic> inputs, String calcId){
  final calc=getCalculator(calcId); if(calc==null) throw CalculationError('Unknown calculator: $calcId');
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
