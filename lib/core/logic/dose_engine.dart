import '../models/types.dart';
import '../data/drugs.dart';
import 'engine.dart' show apls, ettForAge;
import 'dart:math' as math;

double _roundTo(double v, double step) => step<=0 ? v : (v/step).round()*step;
double _floorTo(double v, double step) => step<=0 ? v : (v/step + 1e-9).floor()*step;
String _ageDisplay(int? months){
  if(months==null) return '';
  final y = months~/12, m = months%12;
  if(y<=0) return '$months mo';
  return m>0 ? '$y y $m mo' : '$y y';
}
double _expectedWeight(int months)=> apls(months);
/// Removes floating-point noise (0.6000000000000001) from values shown on screen.
double _clean(double v)=> double.parse(v.toStringAsFixed(4));
String _fmtMg(double mg){
  if(mg>=100) return mg.round().toString();
  if(mg>=10) return ( (mg*10).round()/10).toString();
  return ( (mg*100).round()/100).toString();
}
String _fmtMl(double ml){
  if(ml>=10) return ( (ml*10).round()/10).toString();
  return ( (ml*100).round()/100).toString();
}
String _r1perKg(double n)=> ((n*100).round()/100).toString();

DoseResult computeDose({required String drugId, required String formulationId, required String regimenId, required double weightKg, int? ageMonths, double? mgPerKg}){
  final drug=getDrug(drugId);
  if(drug==null) return _err('Unknown drug: $drugId');
  final form=getFormulation(drug, formulationId);
  if(form==null) return _err('Unknown formulation for ${drug.genericName}');
  final regimen = drug.dosing.regimens.firstWhere((r)=>r.id==regimenId, orElse:()=>DoseRegimen(id:'',label:'',mgPerKg:0,perDay:0));
  if(regimen.id=='') return _err('Unknown regimen for ${drug.genericName}');
  if(!regimenAllowsRoute(regimen, form.route)) return _err('"${regimen.label}" is for ${regimen.routes!.join('/').toUpperCase()} use — it cannot be given as ${form.label} (${form.route})');
  if(weightKg<=0 || weightKg<0.5 || weightKg>120) return _err('Weight must be between 0.5 and 120 kg');
  final safeguards=<DoseSafeguard>[]; final warnings=<String>[];
  if(drug.dosing.minAgeMonths!=null && ageMonths!=null && ageMonths<drug.dosing.minAgeMonths!){
    warnings.add('${drug.genericName} not routinely recommended below ${drug.dosing.minAgeMonths} months');
    safeguards.add(DoseSafeguard('danger','Below recommended age','Age ${_ageDisplay(ageMonths)} vs min ${drug.dosing.minAgeMonths}'));
  }
  if(ageMonths!=null && ageMonths<1) warnings.add('Neonate: use neonatal formulary');
  if(form.minAgeMonths!=null && ageMonths!=null && ageMonths<form.minAgeMonths!){
    warnings.add('${form.label} intended for ≥ ${form.minAgeMonths} months');
    safeguards.add(DoseSafeguard('warn','Formulation age mismatch','${form.label} from ${form.minAgeMonths} mo'));
  }
  if(ageMonths!=null && ageMonths<216){
    final exp=_expectedWeight(ageMonths);
    if(weightKg<exp*0.5 || weightKg>exp*1.8){
      warnings.add('Weight $weightKg kg unusual for age ${_ageDisplay(ageMonths)} (typical ~${exp.round()} kg)');
      safeguards.add(DoseSafeguard('warn','Weight–age mismatch','Verify weight'));
    } else safeguards.add(DoseSafeguard('ok','Weight plausible','Typical ~${exp.round()} kg'));
  }
  final maxSingle = regimen.maxSingleMg ?? drug.dosing.maxSingleMg, minSingle = regimen.minSingleMg ?? drug.dosing.minSingleMg;
  final bool isFixed = regimen.fixedMg!=null;
  double std=regimen.mgPerKg; double mpk = mgPerKg??std;
  bool clamped=false;
  if(isFixed){
    safeguards.add(DoseSafeguard('ok','Fixed dose','${_fmtMg(regimen.fixedMg!)} mg — not weight-scaled; verify age/weight band'));
  } else {
    if(mpk>drug.dosing.maxMgPerKgDose){ mpk=drug.dosing.maxMgPerKgDose; clamped=true; }
    else if(mpk<drug.dosing.minMgPerKgDose){ mpk=drug.dosing.minMgPerKgDose; clamped=true; }
    if(clamped) warnings.add('Requested dose outside ${drug.dosing.minMgPerKgDose}-${drug.dosing.maxMgPerKgDose} mg/kg — clamped to $mpk');
    safeguards.add(DoseSafeguard('ok','Recommended range','${drug.dosing.minMgPerKgDose}-${drug.dosing.maxMgPerKgDose} mg/kg (selected $mpk)'));
  }
  final raw=isFixed? regimen.fixedMg! : mpk*weightKg; bool cappedSingle=false; bool raisedToMinimum=false; double doseMg=raw;
  if(maxSingle!=null && raw>maxSingle){ doseMg=maxSingle; cappedSingle=true; warnings.add('Weight-based ${_fmtMg(raw)} mg exceeds max single — capped ${_fmtMg(doseMg)} mg'); safeguards.add(DoseSafeguard('warn','Capped at maximum single','${_fmtMg(doseMg)} mg ceiling'));} else safeguards.add(DoseSafeguard('ok','Within max single','≤ ${maxSingle??'—'} mg'));
  if(minSingle!=null && doseMg<minSingle && (maxSingle==null || minSingle<=maxSingle)){
    warnings.add('Weight-based ${_fmtMg(raw)} mg below minimum effective ${ _fmtMg(minSingle)} mg — raised to floor');
    safeguards.add(DoseSafeguard('warn','Raised to minimum effective dose','${_fmtMg(raw)} → ${_fmtMg(minSingle)} mg'));
    doseMg=minSingle; raisedToMinimum=true;
  }
  final maxDaily=[drug.dosing.maxDailyMg??double.infinity, drug.dosing.maxDailyMgPerKg!=null?drug.dosing.maxDailyMgPerKg!*weightKg:double.infinity].reduce(math.min);
  bool dailyExceeds=false, cappedDaily=false;
  if(!isFixed && doseMg*regimen.perDay>maxDaily*1.0001 && (minSingle==null || maxDaily/regimen.perDay>=minSingle)){
    doseMg=maxDaily/regimen.perDay; cappedDaily=true;
    warnings.add('Reduced to ${_fmtMg(doseMg)} mg per dose to stay within the ${_fmtMg(maxDaily)} mg daily maximum');
    safeguards.add(DoseSafeguard('warn','Capped at daily maximum','${_fmtMg(maxDaily)} mg / 24 h'));
  }
  double? volumeMl; double? tablets; String display='';
  String advice=''; String advisedDevice=form.device;
  if(form.kind==FormulationKind.solid){
    final rawUnits=doseMg/form.strengthMg; final step=form.stepMl>0?form.stepMl:0.5; final double units=_floorTo(rawUnits,step);
    // Never round a dose up to the smallest tablet fraction: that overdoses small children.
    if(units<=0) return _err('${form.label} is too strong for this dose (${_fmtMg(doseMg)} mg needed). Use a liquid or a lower strength.');
    if(units*form.strengthMg<doseMg*0.8){ warnings.add('Whole ${form.perUnit} fractions deliver only ${_fmtMg(units*form.strengthMg)} mg of the ${_fmtMg(doseMg)} mg intended — a liquid is more accurate'); safeguards.add(DoseSafeguard('warn','Under-dose from rounding','${(units*form.strengthMg/doseMg*100).round()}% of intended')); }
    if(units<1) safeguards.add(DoseSafeguard('warn','Fractional tablet','${units} ${form.perUnit}')) ; else safeguards.add(DoseSafeguard('ok','Tablet measurable','${units} x ${form.strengthMg}'));
    tablets=units; doseMg=units*form.strengthMg; display='${units} ${form.perUnit}${units>1?'s':''}'; advice='Give ${units} × ${form.strengthMg} mg';
  } else {
    final conc=form.concentrationMgPerMl; double vol=doseMg/conc; double volR=_roundTo(vol, form.stepMl); if(volR*conc>doseMg+1e-9) volR=_floorTo(vol, form.stepMl); if(volR<form.stepMl-1e-9) return _err('${form.label}: ${_fmtMg(doseMg)} mg is less than the smallest measurable volume (${form.stepMl} mL). Dilute or use a weaker preparation.'); if(volR*conc<doseMg*0.8){ warnings.add('Rounding to ${form.stepMl} mL steps delivers only ${_fmtMg(volR*conc)} mg of the ${_fmtMg(doseMg)} mg intended — dilute or use a weaker preparation'); safeguards.add(DoseSafeguard('warn','Under-dose from rounding','${(volR*conc/doseMg*100).round()}% of intended')); } volumeMl=volR; doseMg=volR*conc; display='${_fmtMl(volR)} mL';
    String dev=form.route=='oral' ? (volR>10?'cup or 20 mL oral syringe': volR>5?'10 mL oral syringe': volR>1?'5 mL oral syringe':'1 mL oral syringe') : form.device;
    advisedDevice=dev; advice='Draw ${_fmtMl(volR)} mL using $dev';
     if(volR<=0.2){ warnings.add('Volume only ${_fmtMl(volR)} mL — error prone, use 1 mL syringe & double-check'); safeguards.add(DoseSafeguard('warn','Very small volume','≤0.2 mL')); } else safeguards.add(DoseSafeguard('ok','Measurable volume','${_fmtMl(volR)} mL'));
     if(volR>=15 && form.route=='oral'){ warnings.add('Large volume ${_fmtMl(volR)} mL — consider concentrated form or split dose'); safeguards.add(DoseSafeguard('warn','Large volume','${_fmtMl(volR)} mL')); }
  }
  final perDay=regimen.perDay; final daily=doseMg*perDay; final dailyPerKg=daily/weightKg;
  if(daily>maxDaily*1.0001){ dailyExceeds=true; warnings.add('24h total ${_fmtMg(daily)} mg exceeds max ${_fmtMg(maxDaily)} mg — review frequency/max single'); safeguards.add(DoseSafeguard('danger','Daily maximum exceeded','${_fmtMg(daily)} > ${_fmtMg(maxDaily)}')); } else safeguards.add(DoseSafeguard('ok','Within daily max','${_fmtMg(daily)} vs ${maxDaily.isFinite? _fmtMg(maxDaily):'—'}'));
  return DoseResult(ok:true, drug:{'id':drug.id,'genericName':drug.genericName,'drugClass':drug.drugClass,'indications':drug.indications,'cautions':drug.cautions}, formulation:{'id':form.id,'label':form.label,'kind':form.kind,'route':form.route,'device':advisedDevice,'stepMl':form.stepMl}, regimen:{'id':regimen.id,'label':regimen.label,'perDay':regimen.perDay,'prn':regimen.prn}, computed:{'weightKg':weightKg,'ageMonths':ageMonths,'ageDisplay':_ageDisplay(ageMonths),'mgPerKgRequested':mgPerKg??std,'mgPerKgStandard':std,'rawMg':_clean(raw),'doseMg':_clean(doseMg),'doseMgPerKgActual':doseMg/weightKg,'volumeMl':volumeMl,'tablets':tablets,'displayAmount':display,'frequencyDisplay':regimen.label,'perDay':perDay,'dailyMg':_clean(daily),'dailyMgPerKg':dailyPerKg,'maxDailyMg':maxDaily.isFinite?maxDaily:0,'cappedAtSingle':cappedSingle,'cappedAtDaily':cappedDaily,'raisedToMinimum':raisedToMinimum,'dailyExceeds':dailyExceeds,'outsideMgPerKgRange':clamped}, safeguards:safeguards, warnings:warnings, measuringAdvice:advice);
}
DoseResult _err(String m)=> DoseResult(ok:false, error:m, drug:{'id':'','genericName':'','drugClass':'','indications':[],'cautions':[]}, formulation:{'id':'','label':'','kind':FormulationKind.liquid,'route':'oral','device':'','stepMl':0.1}, regimen:{'id':'','label':'','perDay':0,'prn':false}, computed:{'weightKg':0,'mgPerKgRequested':0,'mgPerKgStandard':0,'rawMg':0,'doseMg':0,'doseMgPerKgActual':0,'displayAmount':'','frequencyDisplay':'','perDay':0,'dailyMg':0,'dailyMgPerKg':0,'maxDailyMg':0,'cappedAtSingle':false,'cappedAtDaily':false,'raisedToMinimum':false,'dailyExceeds':false,'outsideMgPerKgRange':false}, safeguards:[], warnings:[], measuringAdvice:'');

bool regimenAllowsRoute(DoseRegimen r, String route)=> r.routes==null || r.routes!.contains(route);

ResusResult computeResus({required double weightKg, double? ageYears}){
  if(weightKg<=0||weightKg<0.5||weightKg>120) return ResusResult(ok:false, error: weightKg<=0?'Enter weight':'Weight 0.5-120 kg', weightKg: weightKg, weightWarnings: [], items: []);
  final w=weightKg; final warnings=<String>[]; if(w<3) warnings.add('Neonatal code'); if(w>50) warnings.add('Weight >50 kg: adult doses');
  String fmt(double v){ if(v>=100) return v.round().toString(); if(v>=10) return ((v*10).round()/10).toString(); return ((v*100).round()/100).toString(); }
  final epiArrest=0.01*w; final epiCapped=epiArrest>1; final epiIM=0.01*w; final epiIMCapped=epiIM>0.5;
  final atropine= math.max(0.1, math.min(0.02*w,0.5)); final amio=5*w; final amioC=amio>300; final def2=math.min((2*w).ceil(),200); final def4=math.min((4*w).ceil(),360); final fluid=math.min(20*w,1000.0); final d10=math.min(5*w,250.0); final lora=0.1*w; final loraC=lora>4; final lido=1*w;
  final items=[
    ResusItem('Adrenaline IV/IO — arrest','0.01 mg/kg q3–5 min', epiCapped?'1 mg':'${fmt(epiArrest)} mg', epiCapped?'(max)':'= ${fmt(epiArrest/0.1)} mL 1:10 000', capped:epiCapped),
    ResusItem('Adrenaline IM — anaphylaxis','0.01 mg/kg IM', epiIMCapped?'0.5 mg':'${fmt(epiIM)} mg', epiIMCapped?'(max)':'= ${fmt(epiIM)} mL 1:1000', capped:epiIMCapped),
    ResusItem('Defibrillation','2 J/kg → 4 J/kg, max 200 → 360 J','${def2} J','then ${def4} J', capped:2*w>200||4*w>360),
    ResusItem('Fluid bolus','20 mL/kg max 1000 mL; reassess after each 10 mL/kg','${fluid.round()} mL','bolus', capped:20*w>1000),
    ResusItem('Amiodarone','5 mg/kg max 300 mg', amioC?'300 mg':'${fmt(amio)} mg', amioC?'(max)':'slow', capped:amioC),
    ResusItem('Lidocaine','1 mg/kg max 100 mg', lido>100?'100 mg':'${fmt(lido)} mg', lido>100?'(max)':'IV/IO', capped:lido>100),
    ResusItem('Atropine','0.02 mg/kg min 0.1 max 0.5','${atropine.toStringAsFixed(2)} mg','= ${fmt(atropine/0.1)} mL 0.1mg/mL', capped:0.02*w>0.5),
    ResusItem('Dextrose 10%','5 mL/kg max 250 mL','${d10.round()} mL','10% dextrose', capped:5*w>250),
    ResusItem('Lorazepam','0.1 mg/kg max 4 mg', loraC?'4 mg':'${fmt(lora)} mg', loraC?'(max)':'over 2 min', capped:loraC),
  ];
  Map<String,String>? ett;
  // Tube size follows age; without an age none is shown rather than assuming a newborn.
  if(ageYears!=null && ageYears<1 && w<3){
    ett={'cuffed':'not < 3 kg','uncuffed':'${w<1?'2.5':w<=2?'3.0':'3.5'} mm','oralDepthCm':'${(w+6).toStringAsFixed(1)} cm','suctionFr':'5 – 6 Fr'};
  } else if(ageYears!=null && ageYears<=18){
    final e=ettForAge(ageYears);
    ett={'cuffed':'${e.cuffed.toStringAsFixed(1)} mm','uncuffed':'${e.uncuffed.toStringAsFixed(1)} mm','oralDepthCm':'${e.depth.round()} cm','suctionFr':ageYears<2?'5 – 6 Fr':'${(2*e.cuffed-2).round()} Fr'};
  }
  return ResusResult(ok:true, weightKg:w, weightWarnings:warnings, items:items, ett:ett);
}
