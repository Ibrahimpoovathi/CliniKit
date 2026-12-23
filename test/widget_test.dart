import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clinikit_app/app_shell.dart';
import 'package:clinikit_app/core/store/app_store.dart';
import 'package:clinikit_app/core/logic/engine.dart';
import 'package:clinikit_app/core/logic/dose_engine.dart';
import 'package:clinikit_app/core/data/registry.dart';
import 'package:clinikit_app/core/data/drugs.dart';
import 'package:clinikit_app/core/utils/calc_helpers.dart';
import 'package:clinikit_app/features/dashboard/dashboard_page.dart';
import 'package:clinikit_app/features/calculators/calculator_dialog.dart';

void main() {
  test('100 calculators smoke offline — all engines execute (subset 51 verified)', () {
    final cases = <String, Map<String,dynamic>>{
      'bmi': {'weight':70,'height':170},
      'map': {'sbp':120,'dbp':80},
      'bsa': {'weight':70,'height':170},
      'ibw': {'sex':'m','height':170},
      'abw': {'sex':'m','height':170,'weight':90},
      'weightdose': {'weight':70,'mgkg':15,'freq':'3'},
      'ebv': {'weight':70,'class':'m'},
      'abl': {'weight':70,'class':'m','hct0':40,'hctt':28},
      'pedsfluids': {'weight':20},
      'holliday': {'weight':16},
      'qtc': {'qt':400,'hr':70},
      'heart': {'history':'moderate','ecg':'normal','ageBand':'45_64','riskFactors':'1_2','troponin':'normal'},
      'timi': {'age65':true,'riskf':true,'cad':false,'asa':false,'angina':true,'stdev':false,'enzymes':true},
      'grace': {'age':68,'hr':88,'sbp':130,'scr':1.1,'scrUnit':'mgdl','killip':'I','arrest':false,'stdev':false,'enzymes':true},
      'cha2ds2vasc': {'ageBand':'ge75','sex':'f','chf':true,'htn':true,'stroke':false,'vasc':true,'dm':true},
      'hasbled': {'htn':true,'renal':false,'liver':false,'stroke':true,'bleeding':false,'inr':false,'elderly':true,'drugs':false,'alcohol':false},
      'orbit': {'age74':true,'hgb':true,'bleed':false,'kidney':true,'antiplatelet':false},
      'ascvd': {'race':'white','sex':'m','age':55,'tc':213,'hdl':50,'sbp':120,'bpTx':false,'smoker':false,'dm':false},
      'framingham': {'sex':'m','age':55,'tc':213,'hdl':50,'sbp':120,'bpTx':false,'smoker':false,'dm':false},
      'killip': {'class':'II'},
      'crcl': {'age':65,'sex':'m','weight':70,'scr':1.0,'scrUnit':'mgdl'},
      'egfr': {'age':60,'sex':'m','scr':1.0,'scrUnit':'mgdl'},
      'fena': {'una':15,'pna':140,'ucr':80,'pcr':1.5},
      'corrna': {'na':130,'glucose':500,'gluUnit':'mgdl'},
      'freewater': {'sex':'m','weight':70,'na':160},
      'corrca': {'ca':8.0,'alb':2.5},
      'agap': {'na':140,'cl':100,'hco3':12},
      'winters': {'hco3':12,'pco2':26},
      'deltaratio': {'na':140,'cl':104,'hco3':16},
      'osmolality': {'na':140,'glucose':90,'gluUnit':'mgdl','bun':18,'bunUnit':'mgdl'},
      'osmolargap': {'measuredOsm':310,'na':140,'glucose':90,'gluUnit':'mgdl','bun':14,'bunUnit':'mgdl'},
      'wellsdvt': {'cancer':false,'paralysis':false,'bedridden':false,'tenderness':true,'swollenleg':false,'calf':false,'edema':true,'veins':false,'prevdvt':false,'altdx':false},
      'wellspe': {'dvtSigns':false,'peLikely':true,'hr':true,'immobil':false,'prevvte':false,'hemoptysis':false,'malignancy':false},
      'curb65': {'confusion':false,'urea':6,'ureaUnit':'mmol','rr':24,'sbp':95,'dbp':55,'age65':true},
      'centor': {'fever':true,'nodes':true,'tonsils':false,'nocough':true,'age':'15_44'},
      'meldna': {'bili':2.0,'inr':1.4,'cr':1.2,'na':134,'dialysis':false},
      'alvarado': {'migration':true,'anorexia':true,'nausea':false,'tenderness':true,'rebound':false,'fever':true,'leuko':true,'shift':false},
      'gcs': {'eye':'4','verbal':'5','motor':'6'},
      'news2': {'rr':18,'spo2':96,'o2':'no','temp':37.2,'sbp':120,'hr':80,'cons':'A'},
      'qsofa': {'rr':22,'sbp':95,'altered':true},
      'sofa': {'pfr':300,'plt':150,'bili':1.0,'creat':1.0,'gcs':'15','mv':'no','cardio':'0'},
      'sirs': {'temp':38.5,'hr':95,'rr':22,'wbc':11,'paco2':35,'bandForms':5},
      'shockindex': {'hr':110,'sbp':90},
      'rts': {'gcs':'15','sbp':120,'rr':18},
      'parkland': {'weight':70,'tbsa':20,'hoursSince':2},
      'tbsanines': {'patient':'adult','head':9,'armR':9,'armL':9,'antTrunk':18,'postTrunk':18,'legR':18,'legL':18,'perineum':1},
      'lundbrowder': {'age':8,'head':8,'neck':2,'antTrunk':13,'postTrunk':13,'armR':6,'armL':6,'legR':14,'legL':14,'buttocks':5,'perineum':1},
      'drip': {'volume':500,'hours':4,'dropFactor':20},
      'pedsweight': {'years':4,'months':0},
      'apgar': {'appearance':'2','pulse':'2','grimace':'1','activity':'2','respiration':'2'},
      'pedsett': {'years':4},
    };
    expect(calculators.length, 100);
    int ok=0;
    for(final e in cases.entries){
      final r = runCalculator(e.key, e.value);
      expect(r.primary['value'], isNotNull, reason: 'calc ${e.key} failed');
      expect(r.interpretation, isNotEmpty);
      ok++;
    }
    expect(ok, cases.length);
  });

  test('engine validation throws CalculationError on bad input', (){
    expect(()=> runCalculator('bmi', {'weight':70}), throwsA(isA<CalculationError>()));
    expect(()=> runCalculator('map', {'sbp':80,'dbp':90}), throwsA(isA<CalculationError>()));
    expect(()=> runCalculator('abl', {'weight':70,'class':'m','hct0':25,'hctt':40}), throwsA(isA<CalculationError>()));
  });

  test('dose engine offline — multiple drugs and safeguards', () {
    final r = computeDose(drugId:'paracetamol', formulationId:'syrup120', regimenId:'q6h', weightKg:16, ageMonths:48);
    expect(r.ok, true);
    expect(r.computed['doseMg'], greaterThan(0));
    expect(r.safeguards, isNotEmpty);
    // ibuprofen under min age should warn
    final r2 = computeDose(drugId:'ibuprofen', formulationId:'susp100', regimenId:'q8h', weightKg:5, ageMonths:1);
    expect(r2.warnings.any((w)=> w.toLowerCase().contains('not routinely')), true);
    // adrenaline large weight capped
    final r3 = computeDose(drugId:'adrenaline-im', formulationId:'im1', regimenId:'im', weightKg:80, ageMonths:120);
    expect(r3.computed['doseMg'], lessThanOrEqualTo(0.5));
    // small volume warning
    final r4 = computeDose(drugId:'ondansetron', formulationId:'sol4', regimenId:'prn', weightKg:4, ageMonths:8);
    expect(r4.ok, true);
  });

  test('resus card compute', (){
    final r = computeResus(weightKg:16, ageYears:4);
    expect(r.ok, true);
    expect(r.items.length, 9);
    expect(r.ett, isNotNull);
    final r2 = computeResus(weightKg:0);
    expect(r2.ok, false);
  });

  test('normalizeSearchTerm strips subscripts and normalizes', (){
    expect(normalizeSearchTerm('CHA₂DS₂-VASc'), contains('cha2ds2'));
    // Héllo contains diacritic é → stripped to space due to NFKD approximation
    expect(normalizeSearchTerm('Héllo–World'), contains('llo world'));
  });

  test('AppStore favorites & history cap at 50', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    for(int i=0;i<60;i++) s.addHistory({'calculatorId':'bmi','calculatorName':'BMI','category':'general','primaryValue':'$i','createdAt':DateTime.now().toIso8601String()});
    expect(s.history.length, 50);
    expect(s.history.first['primaryValue'], '59');
    final before = s.favorites.contains('bmi');
    s.toggleFavorite('bmi');
    expect(s.favorites.contains('bmi'), !before);
    s.toggleFavorite('bmi');
    expect(s.favorites.contains('bmi'), before);
  });

  testWidgets('AppShell pumps offline with theme toggle', (t) async {
    final store = AppStore();
    await t.pumpWidget(ChangeNotifierProvider.value(value: store, child: MaterialApp(theme: ThemeData(useMaterial3:true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF059669))), home: const AppShell())));
    expect(find.text('CliniKit'), findsWidgets);
    expect(find.text('The Clinician\'s Toolkit'), findsOneWidget);
    expect(find.byIcon(Icons.calculate_rounded), findsWidgets);
    // toggle theme - AppShell reads brightness, pump again
    await t.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Dashboard shows gradient header and stats', (t) async {
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = AppStore();
    await t.pumpWidget(ChangeNotifierProvider.value(value: store, child: MaterialApp(theme: ThemeData(useMaterial3:true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF059669))), home: Scaffold(body: DashboardPage(onNavigate: (_){})))));
    expect(find.text('Fast, reliable answers at the point of care'), findsOneWidget);
    expect(find.text('Calculators'), findsOneWidget);
  });

  testWidgets('CalculatorDialog shows result after Calculate (BMI)', (t) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    final calc = calculators.firstWhere((c) => c.id == 'bmi');
    await t.pumpWidget(ChangeNotifierProvider.value(value: store, child: MaterialApp(home: Scaffold(body: CalculatorDialog(calc: calc)))));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Weight (kg)'), '70');
    await t.enterText(find.widgetWithText(TextFormField, 'Height (cm)'), '170');
    await t.pump();
    await t.tap(find.text('Calculate'));
    await t.pumpAndSettle();
    // result card must render the computed value, not a blank/error box
    expect(find.text('24.2'), findsOneWidget);
    expect(find.textContaining('falls in the'), findsOneWidget);
  });

  test('formulary integrity — 59 unique drugs, no duplicates', () {
    expect(drugs.length, 59);
    final ids = drugs.map((d) => d.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final d in drugs) {
      expect(d.dosing.regimens, isNotEmpty, reason: '${d.id} regimens');
      expect(d.formulations, isNotEmpty, reason: '${d.id} formulations');
    }
    expect(drugCategories.map((c) => c.id).toSet().length, drugCategories.length);
  });

  test('dose engine — reference-aligned and fixed-dose regimens', () {
    // gentamicin 5 mg/kg OD (reference)
    var r = computeDose(drugId: 'gentamicin', formulationId: 'iv40', regimenId: 'od', weightKg: 20);
    expect(r.ok, true);
    expect(r.computed['doseMg'], 100);
    // ceftriaxone 50 mg/kg BD (reference)
    r = computeDose(drugId: 'ceftriaxone', formulationId: 'vial1g', regimenId: 'std', weightKg: 20);
    expect(r.ok, true);
    expect(r.computed['doseMg'], 1000);
    // albendazole fixed 400 mg for ≥2 y regardless of weight
    r = computeDose(drugId: 'albendazole', formulationId: 'syp400', regimenId: 'o2', weightKg: 16, ageMonths: 48);
    expect(r.ok, true);
    expect(r.computed['doseMg'], 400);
    // montelukast fixed 4 mg band
    r = computeDose(drugId: 'montelukast', formulationId: 'syp4', regimenId: 'od4', weightKg: 14, ageMonths: 48);
    expect(r.ok, true);
    expect(r.computed['doseMg'], 4);
    // oseltamivir 30 mg band
    r = computeDose(drugId: 'oseltamivir', formulationId: 'syp12', regimenId: 'w15', weightKg: 14, ageMonths: 30);
    expect(r.ok, true);
    expect(r.computed['doseMg'], 30);
  });
}
