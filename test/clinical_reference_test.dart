// Clinical reference tests.
//
// Every calculator is driven through its real form fields: an input id that the
// form does not have, or a select value it does not offer, fails the test. The
// expected values are worked by hand from the published scoring rules, not
// copied from the app's output.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clinikit_app/core/data/drugs.dart';
import 'package:clinikit_app/core/data/registry.dart';
import 'package:clinikit_app/core/logic/dose_engine.dart';
import 'package:clinikit_app/core/logic/engine.dart';
import 'package:clinikit_app/core/logic/interactions.dart';
import 'package:clinikit_app/core/models/types.dart';
import 'package:clinikit_app/core/utils/calc_helpers.dart';
import 'package:clinikit_app/features/calculators/calculator_dialog.dart';
import 'package:clinikit_app/features/paeds/paeds_page.dart';
import 'package:clinikit_app/core/store/app_store.dart';

List<Map> fieldsOf(String id) => getCalculator(id)!.fields.cast<Map>();
List<String> optionsOf(Map f) => (f['options'] as List).map((o) => (o as Map)['value'].toString()).toList();

/// Same starting state as the dialog: first option selected, boxes unticked.
Map<String, dynamic> formInputs(String id, Map<String, dynamic> given) {
  final fields = {for (final f in fieldsOf(id)) f['id'] as String: f};
  for (final e in given.entries) {
    final f = fields[e.key];
    if (f == null) fail('$id: the form has no field "${e.key}"');
    if (f['kind'] == 'select' && !optionsOf(f).contains(e.value)) fail('$id: "${e.value}" is not an option of ${e.key}');
    if (f['kind'] == 'checkbox' && e.value is! bool) fail('$id: ${e.key} is a checkbox');
    if (f['kind'] == 'number' && e.value is! num) fail('$id: ${e.key} is a number');
  }
  return {
    for (final f in fields.values)
      if (f['kind'] == 'select') f['id'] as String: optionsOf(f).first
      else if (f['kind'] == 'checkbox') f['id'] as String: false,
    ...given,
  };
}

CalcOutput calc(String id, Map<String, dynamic> given) {
  final inputs = formInputs(id, given);
  validateAgainstFields(inputs, id);
  return runCalculator(id, inputs);
}

String value(String id, Map<String, dynamic> given) => calc(id, given).primary['value'].toString();
String sec(CalcOutput r, String label) => (r.secondary.firstWhere((s) => (s as Map)['label'] == label) as Map)['value'].toString();
Map<String, dynamic> all(String id) => {for (final f in fieldsOf(id)) if (f['kind'] == 'checkbox') f['id'] as String: true};
Map<String, dynamic> ticks(List<String> ids) => {for (final k in ids) k: true};

const healthyApache = {'age': 30, 'temp': 37, 'map': 90, 'hr': 80, 'rr': 16, 'pao2': 95, 'ph': 7.4, 'na': 140, 'k': 4.0, 'cr': 1.0, 'hct': 42, 'wbc': 8, 'gcs': 15, 'chronic': '0'};
const normalNews = {'rr': 16, 'spo2': 97, 'temp': 37, 'sbp': 120, 'hr': 75};
const lab75 = {'test': '75'};

final cases = <(String, Map<String, dynamic>, String)>[
  ('bmi', {'weight': 70, 'height': 170}, '24.2'),
  ('map', {'sbp': 120, 'dbp': 80}, '93.3'),
  ('bsa', {'weight': 70, 'height': 170}, '1.82'),
  ('ibw', {'sex': 'm', 'height': 170}, '65.9'),
  ('abw', {'sex': 'm', 'height': 170, 'weight': 90}, '75.6'),
  ('abw', {'sex': 'm', 'height': 170, 'weight': 45}, '45'), // underweight: actual weight, not ideal
  ('weightdose', {'weight': 70, 'mgkg': 15, 'freq': '3'}, '1050'),
  ('weightdose', {'weight': 70, 'mgkg': 15, 'freq': '3', 'maxSingle': 1000}, '1000'),
  ('ebv', {'weight': 70, 'class': 'm'}, '4900'),
  ('abl', {'weight': 70, 'class': 'm', 'hct0': 40, 'hctt': 28}, '1470'),
  ('pedsfluids', {'weight': 25}, '65'),
  ('holliday', {'weight': 16}, '1300'),
  ('qtc', {'qt': 400, 'hr': 75}, '447'),
  ('heart', {'history': 'moderate', 'ecg': 'normal', 'ageBand': '45_64', 'riskFactors': '1_2', 'troponin': 'gt3'}, '5'),
  ('timi', ticks(['age65', 'riskf', 'angina', 'enzymes']), '4'),
  ('grace', {'age': 68, 'hr': 88, 'sbp': 130, 'scr': 1.1, 'scrUnit': 'mgdl', 'killip': 'I', 'enzymes': true}, '122'),
  ('cha2ds2vasc', {'ageBand': 'ge75', 'sex': 'f', 'chf': true, 'htn': true, 'vasc': true, 'dm': true}, '7'),
  ('hasbled', ticks(['htn', 'stroke', 'elderly']), '3'),
  ('orbit', ticks(['age74', 'hgb', 'kidney']), '4'),
  // Goff 2013 worked examples (55 y, TC 213, HDL 50, SBP 120 untreated): within 0.1 of print.
  ('ascvd', {'race': 'white', 'sex': 'm', 'age': 55, 'tc': 213, 'hdl': 50, 'sbp': 120}, '5.4'),
  ('ascvd', {'race': 'white', 'sex': 'f', 'age': 55, 'tc': 213, 'hdl': 50, 'sbp': 120}, '2.1'),
  ('ascvd', {'race': 'aa', 'sex': 'm', 'age': 55, 'tc': 213, 'hdl': 50, 'sbp': 120}, '6.1'),
  ('ascvd', {'race': 'aa', 'sex': 'f', 'age': 55, 'tc': 213, 'hdl': 50, 'sbp': 120}, '3'),
  // D'Agostino 2008 worked examples: 10.48 % and 15.62 %.
  ('framingham', {'sex': 'f', 'age': 61, 'tc': 180, 'hdl': 47, 'sbp': 124, 'smoker': true}, '10.5'),
  ('framingham', {'sex': 'm', 'age': 53, 'tc': 161, 'hdl': 55, 'sbp': 125, 'bpTx': true, 'dm': true}, '15.6'),
  ('killip', {'class': 'II'}, 'II'),
  ('crcl', {'age': 65, 'sex': 'm', 'weight': 70, 'scr': 1.0, 'scrUnit': 'mgdl'}, '72.9'),
  ('egfr', {'age': 60, 'sex': 'm', 'scr': 1.0, 'scrUnit': 'mgdl'}, '86.2'),
  ('fena', {'una': 15, 'pna': 140, 'ucr': 80, 'pcr': 1.5}, '0.2'),
  ('corrna', {'na': 130, 'glucose': 500, 'gluUnit': 'mgdl'}, '136.4'),
  ('freewater', {'sex': 'm', 'weight': 70, 'na': 160}, '6'),
  ('corrca', {'ca': 8.0, 'alb': 2.5}, '9.2'),
  ('agap', {'na': 140, 'cl': 100, 'hco3': 12}, '28'),
  ('agap', {'na': 140, 'cl': 106, 'hco3': 24, 'albumin': 2}, '15'),
  ('winters', {'hco3': 12, 'pco2': 26}, '26'),
  ('deltaratio', {'na': 140, 'cl': 104, 'hco3': 16}, '1'),
  ('deltaratio', {'na': 140, 'cl': 110, 'hco3': 20}, 'Not applicable'),
  ('deltaratio', {'na': 145, 'cl': 95, 'hco3': 28}, 'Not calculable'),
  ('osmolality', {'na': 140, 'glucose': 90, 'gluUnit': 'mgdl', 'bun': 18, 'bunUnit': 'mgdl'}, '291.4'),
  ('osmolargap', {'measuredOsm': 310, 'na': 140, 'glucose': 90, 'gluUnit': 'mgdl', 'bun': 14, 'bunUnit': 'mgdl'}, '20'),
  ('wellsdvt', ticks(['tenderness', 'edema']), '2'),
  ('wellsdvt', ticks(['tenderness', 'altdx']), '-1'),
  ('wellspe', ticks(['peLikely', 'hr']), '4.5'),
  ('curb65', {'urea': 6, 'ureaUnit': 'mmol', 'rr': 24, 'sbp': 95, 'dbp': 55, 'age65': true}, '2'),
  ('curb65', {'urea': 6, 'ureaUnit': 'mmol', 'rr': 24, 'sbp': 85, 'dbp': 70}, '1'),
  ('centor', {'fever': true, 'nodes': true, 'nocough': true, 'age': '3_14'}, '4'),
  ('meldna', {'bili': 2.0, 'inr': 1.4, 'cr': 1.2, 'na': 134}, '17'),
  ('meldna', {'bili': 40, 'inr': 5, 'cr': 4, 'na': 125}, '40'), // capped
  ('meldna', {'bili': 1, 'inr': 1, 'cr': 1, 'na': 125}, '6'), // no sodium term at MELD <= 11
  ('alvarado', ticks(['migration', 'anorexia', 'tenderness', 'fever', 'leuko']), '7'),
  ('gcs', {'eye': '3', 'verbal': '4', 'motor': '5'}, '12'),
  ('news2', normalNews, '0'),
  ('news2', {...normalNews, 'temp': 38.0}, '0'),
  ('news2', {...normalNews, 'temp': 38.5}, '1'),
  ('news2', {...normalNews, 'temp': 39.5}, '2'),
  ('news2', {'rr': 25, 'spo2': 91, 'o2': 'yes', 'temp': 35, 'sbp': 90, 'hr': 131, 'cons': 'C'}, '20'),
  ('qsofa', {'rr': 22, 'sbp': 100, 'altered': true}, '3'),
  ('sofa', {'pfr': 150, 'mv': true, 'plt': 90, 'bili': 2.5, 'cardio': '3', 'gcs': 12, 'creat': 2.2}, '14'),
  ('sofa', {'pfr': 90, 'mv': false, 'plt': 200, 'bili': 1, 'cardio': '0', 'gcs': 15, 'creat': 1}, '2'), // 3-4 need ventilation
  ('sofa', {'pfr': 90, 'mv': true, 'plt': 10, 'bili': 15, 'cardio': '4', 'gcs': 3, 'creat': 6}, '24'),
  ('sirs', {'temp': 38.5, 'hr': 95, 'rr': 16, 'bandForms': true}, '3'),
  ('sirs', {'temp': 37, 'hr': 80, 'rr': 16, 'wbc': 14}, '1'),
  ('shockindex', {'hr': 110, 'sbp': 90}, '1.22'),
  ('rts', {'gcs': 15, 'sbp': 120, 'rr': 18}, '7.84'),
  ('parkland', {'weight': 70, 'tbsa': 20, 'hoursSince': 4}, '5600'),
  ('tbsanines', {'patient': 'adult', ...{for (final k in ['head', 'legR']) k: true}}, '27'),
  ('tbsanines', {'patient': 'child', 'head': true, 'legR': true}, '31.5'),
  ('lundbrowder', {'age': 0, 'head': true}, '19'),
  ('lundbrowder', {'age': 30, 'head': true, 'legL': true}, '27'),
  ('drip', {'volume': 500, 'hours': 4, 'dropFactor': '20'}, '42'),
  ('pedsweight', {'years': 0, 'months': 6}, '7'),
  ('pedsweight', {'years': 4}, '16'),
  ('pedsweight', {'years': 12}, '43'),
  ('apgar', {'appearance': '2', 'pulse': '2', 'grimace': '1', 'activity': '2', 'respiration': '2'}, '9'),
  ('pedsett', {'years': 0}, '3.0'),
  ('pedsett', {'years': 1}, '3.5'),
  ('pedsett', {'years': 4}, '4.5'),
  ('perc', {}, 'Negative'),
  ('perc', {'hr100': true}, 'Positive'),
  ('pesi', {'age': 70, 'sex': 'M', 'cancer': true}, '110'),
  ('aagradient', {'age': 40, 'pao2': 90, 'paco2': 40}, '9.7'),
  ('pfratio', {'pao2': 100, 'fio2': 50}, '200'),
  ('psi', {'age': 50, 'sex': 'M', ...{for (final k in ['neoplastic', 'temp', 'pulse125', 'ph', 'bun', 'na', 'glucose', 'hct', 'hypoxia']) k: true}}, '205'),
  ('bode', {'bmi': 20, 'fev1': 45, 'walk': 200, 'mmrc': '2'}, '6'),
  ('childpugh', {'bili': '2', 'albumin': '2', 'coag': '1', 'ascites': '2', 'encephalopathy': '1'}, '8 (Class B)'),
  ('gbs', {'sex': 'M', 'hb': 11.5, 'bun': 15, 'sbp': 120}, '3'),
  ('gbs', {'sex': 'M', 'hb': 9.5, 'bun': 15, 'sbp': 120}, '6'),
  ('gbs', {'sex': 'F', 'hb': 11.5, 'bun': 15, 'sbp': 120}, '1'),
  ('gbs', {'sex': 'M', 'hb': 8, 'bun': 80, 'sbp': 80, 'pulse': true, 'melaena': true, 'syncope': true, 'hepatic': true, 'cardiac': true}, '23'),
  ('rockall', {'age': '1', 'shock': '1', 'comorb': '2', 'diagnosis': '1', 'stigmata': '2'}, '7'),
  ('ranson', ticks(['rage', 'rwbc', 'rca']), '3'),
  ('bisap', ticks(['bun', 'sirs']), '2'),
  ('fib4', {'age': 60, 'ast': 80, 'alt': 40, 'plt': 150}, '5.06'),
  ('apri', {'ast': 80, 'uln': 40, 'plt': 150}, '1.33'),
  ('maddrey', {'pt': 20, 'controlpt': 12, 'bili': 10}, '46.8'),
  ('nihss', {'loc': '1', 'gaze': '1', 'facial': '2', 'larm': '4', 'lleg': '3', 'language': '2', 'dysarthria': '1'}, '14'),
  ('abcd2', {'age60': true, 'bp': true, 'clinical': '2', 'duration': '2'}, '6'),
  ('ichscore', {'gcs': '0', 'volume': 10}, '0'),
  ('ichscore', {'gcs': '1', 'volume': 10, 'infratent': true}, '2'),
  ('ichscore', {'gcs': '2', 'volume': 40, 'ivh': true, 'infratent': true, 'age80': true}, '6'),
  ('hunthess', {'grade': '2', 'systemic': true}, 'Grade III'),
  ('fourscore', {'eyes': '3', 'motor': '2', 'brainstem': '4', 'respiration': '1'}, '10'),
  ('mrs', {'score': '3'}, '3'),
  ('barthel', {'feeding': '5', 'bathing': '0', 'grooming': '5', 'dressing': '5', 'bowels': '10', 'bladder': '10', 'toilet': '5', 'transfers': '10', 'mobility': '10', 'stairs': '5'}, '65'),
  ('rass', {'score': '-2'}, '-2'),
  ('ciwa', {'nausea': 2, 'tremor': 4, 'sweats': 3, 'anxiety': 4, 'agitation': 2, 'tactile': 0, 'auditory': 0, 'visual': 0, 'headache': 1, 'orientation': 1}, '17'),
  ('phq9', {'q1': '2', 'q2': '2', 'q3': '1', 'q4': '3', 'q5': '1', 'q6': '1', 'q7': '0', 'q8': '0', 'q9': '1'}, '11'),
  ('pedgcs', {'ageband': '0', 'eyes': '3', 'verbal': '4', 'motor': '5'}, '12'),
  ('westley', {'stridor': '2', 'retractions': '2', 'airentry': '1', 'cyanosis': '0', 'loc': '0'}, '5'),
  ('pram', {'suprasternal': '2', 'scalene': '2', 'wheeze': '2', 'airentry': '1', 'spo2': '1'}, '8'),
  ('cds', {'appearance': '1', 'eyes': '1', 'mucous': '2', 'tears': '1'}, '5'),
  ('fluiddeficit', {'weight': 10, 'percent': '10'}, '1000'),
  ('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 10, 'photo': 17, 'exchange': 24}, 'Below phototherapy threshold'),
  ('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 16, 'photo': 17, 'exchange': 24}, 'Just below phototherapy threshold'),
  ('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 17, 'photo': 17, 'exchange': 24}, 'Phototherapy indicated'),
  ('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 22, 'photo': 17, 'exchange': 24}, 'Escalation of care — within 2 mg/dL of exchange'),
  ('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 24, 'photo': 17, 'exchange': 24}, 'At or above exchange threshold — emergency'),
  ('pedvitals', {'years': 4}, 'HR 80–120, RR 20–30, SBP 80–110'),
  ('edd', {'lmpYear': 2025, 'lmpMonth': 6, 'lmpDay': 15}, '22/03/2026'),
  ('edd', {'lmpYear': 2025, 'lmpMonth': 6, 'lmpDay': 15, 'cycle': 35}, '29/03/2026'),
  ('crl', {'crl': 60, 'scanYear': 2025, 'scanMonth': 3, 'scanDay': 1}, '12w 3d'),
  ('bishop', {'dilation': '2', 'effacement': '2', 'station': '1', 'consistency': '2', 'position': '1'}, '8'),
  ('iomgain', {'weight': 62, 'height': 165}, '11.5–16 kg (25–35 lb)'),
  ('fgscore', {'lip': '4', 'chin': '4', 'chest': '4', 'upabd': '4', 'lowabd': '4', 'uparm': '4', 'thigh': '4', 'upback': '4', 'lowback': '4'}, '36'),
  ('rmi', {'uSolid': true, 'uAscites': true, 'menopause': '3', 'ca125': 100}, '900'),
  ('rmi', {'uMultilocular': true, 'menopause': '1', 'ca125': 100}, '100'),
  ('gdm', {...lab75, 'fasting': 85, 'g1h': 170, 'g2h': 140}, 'Normal'),
  ('gdm', {...lab75, 'fasting': 85, 'g1h': 170, 'g2h': 153}, 'GDM — 1 threshold met'),
  ('gdm', {...lab75, 'fasting': 85}, 'Incomplete — cannot exclude GDM'),
  ('gdm', {'test': '100', 'fasting': 90, 'g1h': 185, 'g2h': 150, 'g3h': 130}, 'Normal'),
  ('gdm', {'test': '100', 'fasting': 90, 'g1h': 185, 'g2h': 160, 'g3h': 130}, 'GDM — 2 thresholds met'),
  ('gdm', {'test': '50', 'g1h': 150}, 'Positive screen'),
  ('gdm', {'test': '50', 'g1h': 120}, 'Negative screen'),
  ('vbac', {'age': '2', 'vaghist': '4', 'reason': '1', 'effacement': '2', 'dilation': '1'}, '95 %'),
  ('vbac', {'age': '2', 'vaghist': '0', 'reason': '0', 'effacement': '0', 'dilation': '0'}, '49 %'),
  ('vbac', {'age': '2', 'vaghist': '4', 'reason': '1', 'effacement': '2', 'dilation': '1', 'contra': true}, 'Contraindicated'),
  ('epds', {for (var q = 1; q <= 10; q++) 'q$q': '1'}, '10'),
  ('asa', {'cls': '3'}, 'ASA III'),
  ('asa', {'cls': '3', 'emergency': true}, 'ASA IIIE'),
  ('charlson', {'age': '0'}, '0'),
  ('charlson', {'age': '2', 'mi': true, 'cvd': true, 'ctd': true, 'livermild': true, 'dmcomp': true, 'hemiplegia': true, 'ckd': true}, '12'),
  ('charlson', {'age': '0', 'dm': true, 'dmcomp': true, 'tumour': true, 'mets': true}, '8'), // graded pairs count once
  ('rcri', ticks(['ihd', 'cr']), '2'),
  ('surgapgar', {'ebl': 200, 'lowhr': 60, 'lowmap': 80}, '8'),
  ('surgapgar', {'ebl': 200, 'lowhr': 40, 'lowmap': 80, 'brady': true}, '5'),
  ('stopbang', ticks(['snore', 'tired', 'pressure', 'bmi', 'gender']), '5'),
  ('cfs', {'cfs': '4'}, 'CFS 4'),
  ('ariscat', {'age': '16', 'spo2': '24', 'infection': '17', 'anemia': '11', 'site': '24', 'duration': '23', 'emergency': '8'}, '123'),
  ('apache2', healthyApache, '0'),
  ('apache2', {'age': 30, 'temp': 37, 'map': 90, 'hr': 80, 'rr': 16, 'pao2': 95, 'hco3': 20, 'na': 140, 'k': 4.0, 'cr': 1.0, 'hct': 42, 'wbc': 8, 'gcs': 15, 'chronic': '0'}, '2'), // no ABG pH: bicarbonate scores
  // 1+2+2+1+0+2+1+1+(3x2)+2+2+5 = 25 physiology, +3 age, +5 chronic
  ('apache2', {'age': 60, 'temp': 38.6, 'map': 115, 'hr': 120, 'rr': 28, 'pao2': 80, 'ph': 7.32, 'na': 152, 'k': 5.6, 'cr': 2.1, 'arf': true, 'hct': 50, 'wbc': 21, 'gcs': 10, 'chronic': '5'}, '33'),
  ('hinchey', {'stage': '2'}, 'Stage 2'),
];

void main() {
  group('calculators match hand-worked reference values', () {
    for (final c in cases) {
      test('${c.$1} ${c.$2} → ${c.$3}', () => expect(value(c.$1, c.$2), c.$3));
    }
    test('every one of the 100 calculators has a reference case', () {
      expect(calculators.length, 100);
      expect(calculators.map((c) => c.id).toSet().difference(cases.map((c) => c.$1).toSet()), isEmpty);
    });
  });

  group('form wiring', () {
    String shown(String id, Map<String, dynamic> inputs) {
      try {
        final r = runCalculator(id, inputs);
        return '${r.primary}|${r.secondary}|${r.interpretation}|${r.details}';
      } on CalculationError catch (e) {
        return 'error: ${e.message}';
      }
    }

    test('changing any single input changes the output', () {
      final ignored = <String>[];
      for (final c in calculators) {
        final bases = [for (final k in cases) if (k.$1 == c.id) formInputs(c.id, k.$2)];
        for (final f in fieldsOf(c.id)) {
          final id = f['id'] as String;
          final alternatives = switch (f['kind']) {
            'checkbox' => [true, false],
            'select' => optionsOf(f),
            _ => [f['min'], f['max'], ((f['min'] as num) + (f['max'] as num)) / 2],
          };
          final used = bases.any((b) => alternatives.map((v) => shown(c.id, {...b, id: v})).followedBy([shown(c.id, b)]).toSet().length > 1);
          if (!used) ignored.add('${c.id}.$id');
        }
      }
      expect(ignored, isEmpty, reason: 'inputs shown on a form but ignored by its calculator');
    });

    test('leaving optional fields blank never gives an internal error', () {
      for (final c in cases) {
        final optional = fieldsOf(c.$1).where((f) => f['required'] == false).map((f) => f['id']).toSet();
        final inputs = formInputs(c.$1, c.$2)..removeWhere((k, _) => optional.contains(k));
        final out = shown(c.$1, inputs);
        expect(out, isNot(contains('Missing required')), reason: c.$1);
      }
    });
  });

  group('advice that depends on the result', () {
    test('NEWS2: a single 3 triggers urgent review', () {
      final r = calc('news2', {...normalNews, 'rr': 25});
      expect(r.primary['value'], '3');
      expect(sec(r, 'Action'), contains('Urgent'));
      expect(r.primary['severity'], Severity.moderate);
    });
    test('Parkland rate counts from the time of the burn', () {
      expect(sec(calc('parkland', {'weight': 70, 'tbsa': 20, 'hoursSince': 4}), 'Rate for the next 4 h'), '700');
      expect(sec(calc('parkland', {'weight': 70, 'tbsa': 20}), 'Rate for the next 8 h'), '350');
      expect(sec(calc('parkland', {'weight': 70, 'tbsa': 20, 'hoursSince': 8}), 'Rate now'), contains('specialist'));
    });
    test('burn charts add up to 100 % at every age', () {
      for (final p in ['adult', 'child']) { expect(value('tbsanines', {'patient': p, ...all('tbsanines')}), '100'); }
      for (final a in [0, 1, 3, 5, 10, 15, 40]) { expect(value('lundbrowder', {'age': a, ...all('lundbrowder')}), '100', reason: 'age $a'); }
    });
    test('PSI class I needs age ≤ 50 and no risk factors', () {
      expect(sec(calc('psi', {'age': 50, 'sex': 'M'}), 'Risk class'), startsWith('I '));
      expect(sec(calc('psi', {'age': 30, 'sex': 'M', 'chf': true}), 'Risk class'), startsWith('II '));
      expect(sec(calc('psi', {'age': 55, 'sex': 'F'}), 'Risk class'), startsWith('II '));
    });
    test('EPDS flags self-harm whatever the total', () {
      final r = calc('epds', {'q3': '0', 'q5': '0', 'q6': '0', 'q7': '0', 'q8': '0', 'q9': '0', 'q10': '1'});
      expect(r.primary['value'], '1');
      expect(r.primary['severity'], Severity.severe);
      expect(sec(r, 'Self-harm (Q10)'), contains('urgent'));
    });
    test('CHA2DS2-VASc: female sex alone is not an indication', () {
      expect(sec(calc('cha2ds2vasc', {'ageBand': 'lt65', 'sex': 'f'}), 'Anticoagulation'), 'Not indicated');
      expect(sec(calc('cha2ds2vasc', {'ageBand': 'lt65', 'sex': 'f', 'htn': true}), 'Anticoagulation'), 'Consider');
      expect(sec(calc('cha2ds2vasc', {'ageBand': 'lt65', 'sex': 'f', 'stroke': true}), 'Anticoagulation'), 'Recommended');
    });
    test('mortality and survival figures', () {
      expect(sec(calc('meldna', {'bili': 40, 'inr': 5, 'cr': 4, 'na': 125}), '3-month mortality'), '~71 %');
      expect(sec(calc('charlson', {'age': '0'}), 'Estimated 10-yr survival'), '~98 %');
      expect(sec(calc('charlson', {'age': '3'}), 'Estimated 10-yr survival'), '~77 %');
      expect(sec(calc('bode', {'bmi': 20, 'fev1': 45, 'walk': 200, 'mmrc': '2'}), 'Quartile'), contains('57 %'));
    });
    test('albumin-corrected anion gap drives severity', () {
      expect(calc('agap', {'na': 140, 'cl': 106, 'hco3': 24, 'albumin': 2}).primary['severity'], Severity.moderate);
      expect(calc('agap', {'na': 140, 'cl': 106, 'hco3': 24}).primary['severity'], Severity.normal);
    });
    test('newborn tube depth is 10 cm, not the 12 cm the age formula gives', () => expect(sec(calc('pedsett', {'years': 0}), 'Oral depth'), '10'));
    test('PRAM bands: 0–3 mild, 4–7 moderate, 8–12 severe', () {
      expect(calc('pram', {'suprasternal': '2', 'scalene': '2'}).primary['severity'], Severity.moderate);
      expect(calc('pram', {'suprasternal': '2', 'scalene': '2', 'wheeze': '3', 'airentry': '1'}).primary['severity'], Severity.severe);
    });
    test('IOM on-track check', () {
      final base = {'weight': 62, 'height': 165, 'currentWeeks': 28}; // expected 5.8–9.5 kg
      expect(sec(calc('iomgain', {...base, 'currentWeight': 70}), 'On track'), startsWith('Within'));
      expect(sec(calc('iomgain', {...base, 'currentWeight': 78}), 'On track'), startsWith('Above'));
      expect(sec(calc('iomgain', {...base, 'currentWeight': 63}), 'On track'), startsWith('Below'));
    });
    test('first-day jaundice is never shown as normal', () => expect(calc('bilirubin', {'ga': 38, 'hours': 12, 'tsb': 5, 'photo': 11, 'exchange': 19}).primary['severity'], Severity.moderate));
    test('impossible inputs are refused', () {
      void refused(String id, Map<String, dynamic> i) => expect(() => calc(id, i), throwsA(isA<CalculationError>()), reason: '$id $i');
      refused('edd', {'lmpYear': 2025, 'lmpMonth': 2, 'lmpDay': 31});
      refused('edd', {'lmpYear': 2035, 'lmpMonth': 1, 'lmpDay': 1});
      refused('crl', {'crl': 60, 'scanYear': 2025});
      refused('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 17});
      refused('bilirubin', {'ga': 38, 'hours': 60, 'tsb': 17, 'photo': 24, 'exchange': 17});
      refused('apache2', {...healthyApache}..remove('pao2'));
      refused('gdm', lab75);
    });
  });

  group('paediatric dosing', () {
    test('no dose is ever rounded up above the intended amount', () {
      for (final d in drugs) {
        for (final r in d.dosing.regimens) {
          for (final f in d.formulations) {
            for (final w in [1.0, 3.0, 5.0, 8.0, 10.0, 16.0, 25.0, 40.0, 70.0]) {
              final x = computeDose(drugId: d.id, formulationId: f.id, regimenId: r.id, weightKg: w);
              final where = '${d.id}/${r.id}/${f.id} at $w kg';
              if (!x.ok) { expect(x.error, isNotEmpty, reason: where); continue; }
              expect(regimenAllowsRoute(r, f.route), isTrue, reason: where);
              final floor = r.minSingleMg ?? d.dosing.minSingleMg ?? 0;
              final target = r.fixedMg ?? r.mgPerKg.clamp(d.dosing.minMgPerKgDose, d.dosing.maxMgPerKgDose) * w;
              final intended = target > floor ? target : floor;
              expect(x.computed['doseMg'], lessThanOrEqualTo(intended * 1.0001), reason: where);
              final cap = r.maxSingleMg ?? d.dosing.maxSingleMg;
              if (cap != null) expect(x.computed['doseMg'], lessThanOrEqualTo(cap * 1.0001), reason: where);
              if (r.fixedMg == null && floor == 0) expect(x.computed['dailyExceeds'], isFalse, reason: 'a listed regimen breaks its own daily limit: $where');
              if (f.kind == FormulationKind.solid) expect((x.computed['tablets'] as double) % f.stepMl, 0, reason: where);
            }
          }
        }
      }
    });
    test('every regimen has at least one usable formulation', () {
      for (final d in drugs) { for (final r in d.dosing.regimens) { expect(d.formulations.where((f) => regimenAllowsRoute(r, f.route)), isNotEmpty, reason: '${d.id}/${r.id}'); } }
    });
    test('500 mg tablet refused for a 5 kg infant', () {
      final r = computeDose(drugId: 'paracetamol', formulationId: 'tab500', regimenId: 'q6h', weightKg: 5);
      expect(r.ok, isFalse); expect(r.error, contains('too strong'));
    });
    test('shown doses have no floating-point noise', () {
      for (final d in drugs) { for (final r in d.dosing.regimens) { for (final f in d.formulations) { for (final w in [3.0, 7.3, 12.0, 21.7]) {
        final x = computeDose(drugId: d.id, formulationId: f.id, regimenId: r.id, weightKg: w);
        if (x.ok) expect('${x.computed['doseMg']}'.split('.').last.length, lessThanOrEqualTo(4), reason: '${d.id} $w kg');
      } } } }
    });
    test('IV regimen refused for an oral tablet', () => expect(computeDose(drugId: 'ranitidine', formulationId: 'tab150', regimenId: 'iv', weightKg: 50).error, contains('IV')));
    test('limits written in regimen labels are applied', () {
      expect(computeDose(drugId: 'furosemide', formulationId: 'iv10', regimenId: 'iv', weightKg: 60).computed['doseMg'], 20);
      expect(computeDose(drugId: 'prednisolone', formulationId: 'tab5', regimenId: 'asthma', weightKg: 60).computed['doseMg'], 40);
    });
  });

  group('resuscitation', () {
    String item(ResusResult r, String label) => r.items.firstWhere((i) => i.label.startsWith(label)).value;
    test('16 kg, 4 years', () {
      final r = computeResus(weightKg: 16, ageYears: 4);
      expect(item(r, 'Adrenaline IV'), '0.16 mg'); expect(item(r, 'Defib'), '32 J'); expect(item(r, 'Fluid'), '320 mL');
      expect(item(r, 'Dextrose'), '80 mL'); expect(r.ett!['cuffed'], '4.5 mm');
    });
    test('adult maxima at 120 kg', () {
      final r = computeResus(weightKg: 120);
      expect(item(r, 'Defib'), '200 J'); expect(r.items[2].unit, 'then 360 J');
      expect(item(r, 'Fluid'), '1000 mL'); expect(item(r, 'Dextrose'), '250 mL'); expect(item(r, 'Adrenaline IV'), '1 mg');
    });
    test('no tube size without an age', () => expect(computeResus(weightKg: 30).ett, isNull));
  });

  group('interactions', () {
    void found(String a, String b, InteractionSeverity s) => test('$a + $b', () => expect(checkInteractions([a, b]).findings.map((f) => f.severity), contains(s)));
    found('amikacin', 'furosemide', InteractionSeverity.severe);
    found('gentamicin', 'vancomycin', InteractionSeverity.severe);
    found('gentamicin', 'amikacin', InteractionSeverity.severe);
    found('ceftriaxone', 'calcium', InteractionSeverity.severe);
    found('diclofenac', 'ibuprofen', InteractionSeverity.severe);
    found('domperidone', 'clarithromycin', InteractionSeverity.severe);
    found('levofloxacin', 'ondansetron', InteractionSeverity.moderate);
    found('linezolid', 'ondansetron', InteractionSeverity.moderate);
    found('morphine-iv', 'hydroxyzine', InteractionSeverity.moderate);
    found('iron', 'doxycycline', InteractionSeverity.moderate);
    test('rule count matches the README', () => expect(interactionRuleCount, 41));
    test('every rule names real drugs', () {
      final ids = drugs.map((d) => d.id).toSet();
      for (final r in pairRules) { expect(ids.containsAll([...r.a, ...r.b]), isTrue, reason: r.id); }
      for (final r in classRules) { expect(ids.containsAll(r['members'] as List<String>), isTrue, reason: '${r['id']}'); }
      for (final r in comboRules) { for (final s in r['requiredSets'] as List) { expect(ids.containsAll(s as List), isTrue, reason: '${r['id']}'); } }
    });
  });

  group('screens', () {
    Future<void> show(WidgetTester t, Widget w) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(1200, 9000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ChangeNotifierProvider(create: (_) => AppStore(), child: MaterialApp(
        // The test font is far wider than the real one; scale it so rows fit as they do on a device.
        builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(0.5)), child: child!),
        home: Scaffold(body: w))));
      await t.pumpAndSettle();
    }

    testWidgets('a calculator with blank optional fields works, and editing clears the old result', (t) async {
      await show(t, CalculatorDialog(calc: getCalculator('parkland')!));
      await t.enterText(find.byType(TextFormField).at(0), '70');
      await t.enterText(find.byType(TextFormField).at(1), '20');
      await t.tap(find.text('Calculate'));
      await t.pumpAndSettle();
      expect(find.text('5600'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).at(0), '10');
      await t.pumpAndSettle();
      expect(find.text('5600'), findsNothing);
    });

    testWidgets('choosing a tape colour clears the previous age, so no wrong tube size is shown', (t) async {
      await show(t, PaedsPage(request: PaedsRequest(emergency: true)));
      await t.enterText(find.byType(TextFormField).at(0), '16');
      await t.enterText(find.byType(TextFormField).at(1), '48');
      await t.pumpAndSettle();
      expect(find.text('Enter age to see the tube size.'), findsNothing);
      await t.tap(find.text('Grey'));
      await t.pumpAndSettle();
      expect(find.text('Enter age to see the tube size.'), findsOneWidget);
    });
  });
}
