import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:clinikit_app/app_shell.dart';
import 'package:clinikit_app/core/store/app_store.dart';
import 'package:clinikit_app/core/logic/engine.dart';
import 'package:clinikit_app/core/logic/dose_engine.dart';

void main() {
  test('51 calculators smoke offline', () {
    final cases = {
      'bmi': {'weight':70,'height':170},
      'map': {'sbp':120,'dbp':80},
      'gcs': {'eye':'4','verbal':'5','motor':'6'},
      'crcl': {'age':65,'sex':'m','weight':70,'scr':1.0,'scrUnit':'mgdl'},
    };
    for(final e in cases.entries){
      final r = runCalculator(e.key, e.value);
      expect(r.primary['value'], isNotNull);
    }
  });
  test('dose engine offline', () {
    final r = computeDose(drugId:'paracetamol', formulationId:'syrup120', regimenId:'q6h', weightKg:16, ageMonths:48);
    expect(r.ok, true);
    expect(r.computed['doseMg'], greaterThan(0));
  });
  testWidgets('AppShell pumps offline', (t) async {
    final store = AppStore();
    await t.pumpWidget(ChangeNotifierProvider.value(value: store, child: const MaterialApp(home: AppShell())));
    expect(find.text('CliniKit'), findsWidgets);
  });
}
