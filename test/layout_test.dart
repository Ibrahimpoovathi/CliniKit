// Opens every screen, calculator result and drug on phone-sized displays using
// the real Roboto font, and fails if any text is cut off or overlaps.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clinikit_app/app_shell.dart';
import 'package:clinikit_app/core/data/drugs.dart';
import 'package:clinikit_app/core/data/registry.dart';
import 'package:clinikit_app/core/store/app_store.dart';
import 'package:clinikit_app/core/theme.dart';
import 'package:clinikit_app/features/calculators/calculator_dialog.dart';
import 'package:clinikit_app/features/history/history_page.dart';
import 'package:clinikit_app/features/paeds/paeds_page.dart';
import 'clinical_reference_test.dart' show cases;

ThemeData roboto(ThemeData t) {
  ButtonStyle font(ButtonStyle? s) => (s ?? const ButtonStyle()).copyWith(textStyle: WidgetStatePropertyAll((s?.textStyle?.resolve({}) ?? const TextStyle()).copyWith(fontFamily: 'Roboto')));
  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamily: 'Roboto'),
    chipTheme: t.chipTheme.copyWith(labelStyle: t.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto')),
    appBarTheme: t.appBarTheme.copyWith(titleTextStyle: t.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto')),
    filledButtonTheme: FilledButtonThemeData(style: font(t.filledButtonTheme.style)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: font(t.outlinedButtonTheme.style)),
    textButtonTheme: TextButtonThemeData(style: font(t.textButtonTheme.style)),
  );
}

Future<void> loadFonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(File f) async => ByteData.view(f.readAsBytesSync().buffer);
  final text = FontLoader('Roboto');
  for (final f in Directory(dir).listSync().whereType<File>().where((f) => f.path.split('/').last.toLowerCase().startsWith('roboto-'))) { text.addFont(read(f)); }
  await text.load();
  await (FontLoader('MaterialIcons')..addFont(read(File('$dir/MaterialIcons-Regular.otf')))).load();
}

Future<AppStore> open(WidgetTester t, Widget w, {Size size = const Size(360, 740), double scale = 1, bool dark = false, AppStore? store}) async {
  SharedPreferences.setMockInitialValues({});
  final s = store ?? (AppStore()..patient = {'onboarded': true});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ChangeNotifierProvider.value(
      value: s,
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: roboto(dark ? darkTheme : lightTheme),
          builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
          home: w)));
  await t.pumpAndSettle();
  return s;
}

AppStore usedStore() => AppStore()
  ..patient = {'onboarded': true}
  ..history = [{'calculatorId': 'cha2ds2vasc', 'calculatorName': 'CHA₂DS₂-VASc Score', 'category': 'CalculatorCategoryId.cardiology', 'primaryValue': '4', 'primaryUnit': 'points', 'createdAt': '2026-01-02T03:04:00'}]
  ..doseLog = [{'drugId': 'paracetamol', 'drugName': 'Paracetamol (Acetaminophen)', 'formulation': 'Syrup 120 mg/5 mL', 'weightKg': 16.0, 'doseMg': 240.0, 'volumeMl': 10.0, 'createdAt': '2026-01-02T03:04:00'}];

void main() {
  setUpAll(loadFonts);

  group('nothing overflows', () {
    // Any overflow raises a FlutterError, which fails the test by itself.
    for (final (size, scale) in [(const Size(360, 3200), 1.0), (const Size(360, 3200), 1.3), (const Size(412, 3200), 1.0), (const Size(1280, 3200), 1.0)]) {
      testWidgets('all tabs at ${size.width.round()} px, text ×$scale', (t) async {
        await open(t, const AppShell(), size: size, scale: scale, store: usedStore());
        for (var i = 0; i < 3; i++) {
          await t.tap(find.byType(NavigationDestination).at(i));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: 'tab $i');
        }
        await t.tap(find.byTooltip('History'));
        await t.pumpAndSettle();
        expect(find.byType(HistoryPage), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'History');
      });
    }
    for (final scale in [1.0, 1.3]) {
      testWidgets('every calculator result at 360 px, text ×$scale', (t) async {
        for (final c in calculators) {
          final given = cases.firstWhere((k) => k.$1 == c.id).$2;
          await open(t, Scaffold(body: CalculatorDialog(key: ValueKey(c.id), calc: c)), size: const Size(360, 7000), scale: scale);
          var n = 0;
          for (final f in c.fields.cast<Map>().where((f) => f['kind'] == 'number')) {
            if (given[f['id']] != null) await t.enterText(find.byType(TextFormField).at(n), '${given[f['id']]}');
            n++;
          }
          await t.tap(find.text('Calculate'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: c.id);
        }
      });
      testWidgets('emergency card, tape and every drug at 360 px, text ×$scale', (t) async {
        for (final d in drugs) {
          await open(t, Scaffold(body: PaedsPage(key: ValueKey(d.id), request: PaedsRequest(drugId: d.id, emergency: d == drugs.first))), size: const Size(360, 9000), scale: scale);
          await t.enterText(find.byType(TextFormField).at(0), '100');
          await t.enterText(find.byType(TextFormField).at(1), '48');
          await t.pumpAndSettle();
          await t.tap(find.text('Calculate dose'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: d.id);
        }
      });
    }
  });

  group('behaviour', () {
    testWidgets('a favourite opens its calculator', (t) async {
      await open(t, const AppShell());
      await t.tap(find.text('CrCl'));
      await t.pumpAndSettle();
      expect(t.widget<CalculatorDialog>(find.byType(CalculatorDialog)).calc.id, 'crcl');
    });
    testWidgets('a recent calculation opens its calculator', (t) async {
      await open(t, const AppShell(), size: const Size(360, 3200), store: usedStore());
      await t.tap(find.text('CHA₂DS₂-VASc Score'));
      await t.pumpAndSettle();
      expect(t.widget<CalculatorDialog>(find.byType(CalculatorDialog)).calc.id, 'cha2ds2vasc');
    });
    testWidgets('emergency doses are one tap from launch and wait for a weight', (t) async {
      await open(t, const AppShell());
      await t.tap(find.text('Paediatric emergency doses'));
      await t.pumpAndSettle();
      expect(find.textContaining('Enter weight to see resuscitation doses'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).at(0), '10');
      await t.pumpAndSettle();
      expect(find.text('Resuscitation — 10 kg'), findsOneWidget);
    });
    testWidgets('phone search opens a drug on the dosing page', (t) async {
      await open(t, const AppShell());
      await t.tap(find.byTooltip('Search calculators and drugs'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'gentamicin');
      await t.pumpAndSettle();
      await t.tap(find.text('Gentamicin'));
      await t.pumpAndSettle();
      expect(find.byType(PaedsPage), findsOneWidget);
      // The interaction checker further down lists the same name.
      expect(find.descendant(of: find.byType(InputDecorator), matching: find.text('Gentamicin')), findsOneWidget);
    });
    testWidgets('the drug shown is always the drug calculated, even after filtering', (t) async {
      final store = await open(t, const Scaffold(body: PaedsPage()), size: const Size(360, 5000));
      await t.enterText(find.byType(TextFormField).at(0), '16');
      await t.tap(find.text('Drug — tap to search'), warnIfMissed: false);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'Antibiotic').hitTestable());
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'amikacin');
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ListTile, 'Amikacin'));
      await t.pumpAndSettle();
      await t.tap(find.text('Calculate dose'));
      await t.pumpAndSettle();
      expect(store.doseLog.first['drugId'], 'amikacin');
    });
    // Real phone heights: the button is far below the patient fields.
    for (final size in [const Size(360, 740), const Size(412, 915)]) {
      Future<AppStore> openPaeds(WidgetTester t) async {
        final store = await open(t, const AppShell(), size: size);
        await t.tap(find.byType(NavigationDestination).at(2));
        await t.pumpAndSettle();
        return store;
      }
      Future<void> scrollToAndCalculate(WidgetTester t) async {
        final button = find.text('Calculate dose').hitTestable();
        for (var i = 0; i < 60 && button.evaluate().isEmpty; i++) {
          await t.dragFrom(const Offset(8, 400), const Offset(0, -80));
          await t.pumpAndSettle();
        }
        await t.tap(button);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
      final dose = find.textContaining('mg/kg actual').hitTestable();
      final width = size.width.round();
      testWidgets('Calculate dose shows the dose after a preset weight at $width px', (t) async {
        final store = await openPaeds(t);
        await t.tap(find.text('15kg'));
        await t.pumpAndSettle();
        await scrollToAndCalculate(t);
        expect(dose, findsOneWidget);
        expect(store.doseLog, hasLength(1));
      });
      for (final keepFocus in [true, false]) {
        testWidgets('Calculate dose shows the dose after a typed weight at $width px, field ${keepFocus ? 'focused' : 'left'}', (t) async {
          final store = await openPaeds(t);
          await t.enterText(find.byType(TextFormField).at(0), '16');
          if (!keepFocus) FocusManager.instance.primaryFocus?.unfocus();
          await t.pumpAndSettle();
          await scrollToAndCalculate(t);
          expect(dose, findsOneWidget);
          expect(store.doseLog.single['weightKg'], 16);
        });
      }
      for (final (weight, age, message) in [('', '', 'Enter the weight'), ('200', '', 'Weight must be between'), ('16', '300', 'Age must be')]) {
        testWidgets('Calculate dose explains weight "$weight", age "$age" beside the button at $width px', (t) async {
          final store = await openPaeds(t);
          await t.enterText(find.byType(TextFormField).at(0), weight);
          await t.enterText(find.byType(TextFormField).at(1), age);
          await t.pumpAndSettle();
          await scrollToAndCalculate(t);
          expect(find.textContaining(message).hitTestable(), findsOneWidget);
          expect(find.text('Calculate dose').hitTestable(), findsOneWidget);
          expect(store.doseLog, isEmpty);
        });
      }
    }
    testWidgets('clearing history asks first', (t) async {
      final store = await open(t, const AppShell(), size: const Size(360, 3200), store: usedStore());
      await t.tap(find.text('Clear history'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(store.history, isNotEmpty);
      await t.tap(find.text('Clear history'));
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Clear')));
      await t.pumpAndSettle();
      expect(store.history, isEmpty);
    });
    testWidgets('History is only in the top bar, and its number counts what is new since it was opened', (t) async {
      final entry = usedStore().history.first, dose = usedStore().doseLog.first;
      final store = await open(t, const AppShell());
      final top = find.byTooltip('History');
      Finder badge(String n) => find.descendant(of: find.byType(Badge), matching: find.text(n));
      bool badgeShown() => t.widget<Badge>(find.byType(Badge)).isLabelVisible;
      expect(find.byType(NavigationDestination), findsNWidgets(3));
      expect(find.widgetWithText(NavigationDestination, 'History'), findsNothing);
      expect(badgeShown(), isFalse);

      store..addHistory({...entry})..addDoseLog({...dose});
      await t.pumpAndSettle();
      expect(badge('2'), findsOneWidget);
      await t.tap(top);
      await t.pumpAndSettle();
      expect(find.byType(HistoryPage), findsOneWidget);
      expect(badgeShown(), isFalse);
      // Added while History is open, so already seen.
      store.addHistory({...entry});
      await t.pumpAndSettle();
      // The bottom bar still leads back to the dashboard.
      await t.tap(find.byType(NavigationDestination).first);
      await t.pumpAndSettle();
      expect(find.byType(HistoryPage), findsNothing);
      expect(badgeShown(), isFalse);
      expect(store.history, hasLength(2));
      expect(store.doseLog, hasLength(1));

      store.addHistory({...entry});
      await t.pumpAndSettle();
      expect(badge('1'), findsOneWidget);
    });
    test('the number of new entries survives a restart and never exceeds what is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final entry = usedStore().history.first;
      final a = AppStore();
      for (var i = 0; i < 60; i++) { a.addHistory({...entry}); }
      expect(a.newEntries, 50);
      a..markHistorySeen()..addHistory({...entry});
      await pumpEventQueue();
      final b = AppStore();
      await b.load();
      expect(b.newEntries, 1);
      expect(b.history, hasLength(50));
      b.clearHistory();
      expect(b.newEntries, 0);
    });
    test('entries saved by an earlier version do not count as new', () async {
      SharedPreferences.setMockInitialValues({'history': jsonEncode(usedStore().history)});
      final s = AppStore();
      await s.load();
      expect(s.history, hasLength(1));
      expect(s.newEntries, 0);
    });
    test('history copies as readable text', () {
      final s = usedStore().historySummary();
      expect(s, contains('02/01/2026 03:04  CHA₂DS₂-VASc Score: 4 points'));
      expect(s, contains('Paracetamol (Acetaminophen) (Syrup 120 mg/5 mL): 240.0 mg = 10.0 mL, 16.0 kg'));
    });
  });
}
