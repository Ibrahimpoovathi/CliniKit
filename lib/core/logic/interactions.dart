import '../data/drugs.dart';
import '../models/types.dart';

// Drug groups, so every member of a class is covered and not just one named drug.
const _aminoglycosides = ["gentamicin", "amikacin"];
const _nsaids = ["ibuprofen", "diclofenac", "mefenamic-acid"];
const _steroids = ["prednisolone", "dexamethasone"];
const _beta2 = ["salbutamol-oral", "salbutamol-neb", "levosalbutamol"];
const _macrolides = ["azithromycin", "clarithromycin"];
const _sedatingAntihistamines = ["chlorphenamine", "hydroxyzine"];
const _antihistamines = ["cetirizine", "levocetirizine", "chlorphenamine", "hydroxyzine", "fexofenadine"];
const _penicillins = ["amoxicillin", "coamoxiclav", "flucloxacillin", "penicillin-v", "penicillin-g", "ampicillin", "cloxacillin", "piperacillin-tazobactam"];
const _cephalosporins = ["cephalexin", "cefixime", "ceftriaxone", "cefpodoxime", "cefoperazone", "cefotaxime", "ceftazidime", "cefuroxime"];
const _ppis = ["omeprazole", "pantoprazole", "lansoprazole"];
const _acidSuppressants = [..._ppis, "ranitidine"];

InteractionRule _r(String id, List<String> a, List<String> b, InteractionSeverity s, String title, String detail, String rec, [String mon = ""]) =>
  InteractionRule(id, a, b, s, title, detail, rec, mon);

/// A rule fires when one drug from [a] and a different drug from [b] are both selected.
class InteractionRule {
  final String id, title, detail, recommendation, monitoring; final List<String> a, b; final InteractionSeverity severity;
  const InteractionRule(this.id, this.a, this.b, this.severity, this.title, this.detail, this.recommendation, this.monitoring);
}

const _sev = InteractionSeverity.severe, _mod = InteractionSeverity.moderate, _min = InteractionSeverity.minor;

final pairRules = <InteractionRule>[
  // QT prolongation
  _r("qt-domperidone", ["domperidone"], ["ondansetron", ..._macrolides, "levofloxacin", "hydroxyzine"], _sev, "QT prolongation — contraindicated with domperidone", "Domperidone must not be combined with other QT-prolonging drugs; clarithromycin also raises domperidone levels (CYP3A4).", "Do not co-prescribe.", "ECG, K⁺ and Mg²⁺ if already exposed."),
  _r("qt-ondansetron", ["ondansetron"], [..._macrolides, "levofloxacin", "hydroxyzine"], _mod, "Additive QT prolongation", "Both drugs prolong the QT interval.", "Avoid if there is another QT risk factor; otherwise use with ECG monitoring.", "ECG, K⁺, Mg²⁺."),
  _r("qt-levofloxacin", ["levofloxacin"], [..._macrolides, "hydroxyzine"], _mod, "Additive QT prolongation", "Both drugs prolong the QT interval.", "Choose an alternative where possible.", "ECG, K⁺, Mg²⁺."),
  _r("qt-hydroxyzine", ["hydroxyzine"], _macrolides, _mod, "Additive QT prolongation", "Hydroxyzine and macrolides prolong the QT interval.", "Use a non-sedating antihistamine instead.", "ECG."),
  // Kidney and hearing
  _r("amino-loop", _aminoglycosides, ["furosemide"], _sev, "Ototoxicity and nephrotoxicity", "Aminoglycosides and loop diuretics are ototoxic together, and volume depletion adds kidney injury.", "Avoid concurrent use.", "Daily creatinine, drug levels, hearing check."),
  _r("amino-glyco", _aminoglycosides, ["vancomycin"], _sev, "Nephrotoxicity and ototoxicity", "Vancomycin with an aminoglycoside markedly raises the risk of kidney injury.", "Use only if essential, for the shortest time.", "Daily creatinine and levels of both drugs."),
  _r("colistin-nephro", ["colistin"], [..._aminoglycosides, "vancomycin"], _sev, "Severe nephrotoxicity / neurotoxicity", "Colistin with an aminoglycoside or vancomycin has additive kidney toxicity; aminoglycosides also add neuromuscular blockade.", "Avoid; specialist advice if unavoidable.", "Daily creatinine, levels, respiratory effort."),
  _r("colistin-other", ["colistin"], ["furosemide", ..._nsaids, "acyclovir"], _mod, "Additive kidney toxicity", "Both drugs can injure the kidney or reduce its perfusion.", "Avoid where possible; keep well hydrated.", "Creatinine, urine output."),
  _r("amino-nsaid", _aminoglycosides, _nsaids, _mod, "Nephrotoxicity — NSAID + aminoglycoside", "NSAIDs reduce renal perfusion and can raise aminoglycoside levels.", "Avoid the NSAID; use paracetamol.", "Creatinine, urine output, levels."),
  _r("vanc-nephro", ["vancomycin"], ["piperacillin-tazobactam", "furosemide", ..._nsaids, "acyclovir"], _mod, "Increased kidney injury risk with vancomycin", "The combination is associated with more acute kidney injury than vancomycin alone.", "Use an alternative where possible.", "Creatinine and vancomycin levels."),
  _r("aciclovir-nephro", ["acyclovir"], [..._aminoglycosides, ..._nsaids], _mod, "Additive kidney toxicity", "Mainly with IV aciclovir, which can crystallise in the kidney.", "Hydrate well; avoid the NSAID.", "Creatinine, urine output."),
  _r("nsaid-loop", _nsaids, ["furosemide"], _mod, "Reduced diuretic effect and kidney risk", "NSAIDs blunt the effect of furosemide and reduce renal perfusion.", "Avoid; use paracetamol.", "Creatinine, fluid balance."),
  // Bleeding, tendon, seizure
  _r("steroid-nsaid", _steroids, _nsaids, _mod, "GI bleeding risk — steroid + NSAID", "Corticosteroids and NSAIDs both increase the risk of ulceration and bleeding.", "Avoid; if needed, add gastroprotection.", "Melaena, Hb."),
  _r("quinolone-steroid", ["levofloxacin"], _steroids, _mod, "Tendon damage", "Steroids increase the risk of quinolone tendinitis and rupture.", "Avoid if possible; stop at the first tendon pain.", "Tendon pain."),
  _r("quinolone-nsaid", ["levofloxacin"], _nsaids, _mod, "Seizure risk", "NSAIDs may lower the seizure threshold further with quinolones.", "Avoid in epilepsy; use paracetamol.", "Neurological symptoms."),
  // Potassium
  _r("beta2-steroid", _beta2, _steroids, _mod, "Hypokalaemia — β₂-agonist + steroid", "Both lower K⁺. The combination is standard in asthma.", "Can be used; check K⁺ with frequent dosing.", "K⁺, ECG."),
  _r("beta2-loop", _beta2, ["furosemide"], _mod, "Hypokalaemia — β₂-agonist + furosemide", "Both lower K⁺.", "Monitor K⁺.", "K⁺, ECG."),
  _r("steroid-loop", _steroids, ["furosemide"], _mod, "Hypokalaemia — steroid + furosemide", "Both lower K⁺.", "Monitor K⁺.", "K⁺."),
  // Sedation and serotonin
  _r("opioid-sedating", ["morphine-iv"], _sedatingAntihistamines, _mod, "Sedation and respiratory depression", "Opioid with a sedating antihistamine adds to CNS depression.", "Avoid; use a non-sedating antihistamine.", "Sedation score, RR, SpO₂."),
  _r("linezolid-serotonin", ["linezolid"], ["ondansetron", "morphine-iv"], _mod, "Serotonin syndrome risk", "Linezolid is a weak MAO inhibitor; serotonin toxicity has been reported.", "Use an alternative if possible.", "Agitation, tremor, fever, clonus."),
  _r("linezolid-pressor", ["linezolid"], ["adrenaline-im", ..._beta2], _mod, "Exaggerated sympathomimetic response", "Linezolid is a weak MAO inhibitor and can increase the pressor effect. Never withhold adrenaline in anaphylaxis.", "Monitor closely.", "BP, heart rate."),
  // Calcium, chelation, absorption
  _r("ceftriaxone-calcium", ["ceftriaxone"], ["calcium"], _sev, "Ceftriaxone + IV calcium — fatal precipitation in neonates", "Applies to IV calcium. Contraindicated in neonates (≤ 28 days) needing calcium-containing IV fluids. No interaction is reported with oral calcium.", "Never give together in neonates; in older children never mix or run in the same line, and flush between them."),
  _r("chelation", ["calcium", "iron"], ["levofloxacin", "doxycycline"], _mod, "Antibiotic not absorbed (chelation)", "Calcium and iron bind the antibiotic in the gut.", "Give the antibiotic at least 2 h before or 4-6 h after the supplement."),
  _r("iron-calcium", ["iron"], ["calcium"], _min, "Reduced iron absorption", "Calcium reduces iron absorption.", "Separate by at least 2 h."),
  _r("iron-acid", ["iron"], _acidSuppressants, _min, "Reduced iron absorption", "Acid suppression reduces iron absorption.", "Review the need for acid suppression."),
  _r("cef-acid", ["cefpodoxime", "cefuroxime"], _acidSuppressants, _mod, "Reduced antibiotic absorption", "Oral cefpodoxime and cefuroxime need stomach acid. Does not apply to IV cefuroxime.", "Avoid the acid suppressant or choose another antibiotic."),
  _r("clari-steroid", ["clarithromycin"], _steroids, _mod, "Raised steroid exposure", "Clarithromycin inhibits CYP3A4.", "Short courses are usually acceptable; watch for steroid effects."),
  _r("ppi-h2", _ppis, ["ranitidine"], _min, "Duplicate acid suppression", "A PPI with an H₂ blocker rarely adds benefit.", "Use one."),
  _r("para-nsaid-info", ["paracetamol"], _nsaids, _min, "Paracetamol + NSAID — generally safe", "Commonly combined for pain; no significant interaction.", "Can be used together with a clear dosing plan."),
];

final classRules = [
  {'id': "aminoglycosides", 'members': _aminoglycosides, 'severity': _sev, 'title': "Duplicate aminoglycoside", 'detail': "Two aminoglycosides — additive kidney and hearing toxicity.", 'recommendation': "Never combine."},
  {'id': "nsaids", 'members': _nsaids, 'severity': _sev, 'title': "Duplicate NSAID", 'detail': "Two NSAIDs — more GI bleeding and kidney injury, no added benefit.", 'recommendation': "Use one NSAID only."},
  {'id': "beta2", 'members': _beta2, 'severity': _mod, 'title': "Duplicate β₂-agonist", 'detail': "Two β₂-agonists — tachycardia, tremor and hypokalaemia.", 'recommendation': "Use one β₂-agonist; prefer inhaled."},
  {'id': "penicillins", 'members': _penicillins, 'severity': _mod, 'title': "Duplicate β-lactam — penicillins", 'detail': "Two penicillins together — usually duplicate therapy.", 'recommendation': "Use a single agent unless a specialist has advised otherwise."},
  {'id': "macrolides", 'members': _macrolides, 'severity': _mod, 'title': "Duplicate macrolide", 'detail': "Two macrolides — duplicate, QT and GI risk.", 'recommendation': "Use one macrolide."},
  {'id': "cephalosporins", 'members': _cephalosporins, 'severity': _mod, 'title': "Duplicate cephalosporin", 'detail': "Two cephalosporins — duplicate.", 'recommendation': "Use one."},
  {'id': "steroids", 'members': _steroids, 'severity': _mod, 'title': "Duplicate corticosteroid", 'detail': "Two steroids — duplicate, adrenal suppression.", 'recommendation': "Use one steroid per indication."},
  {'id': "antihistamines", 'members': _antihistamines, 'severity': _mod, 'title': "Duplicate antihistamine", 'detail': "Two antihistamines — duplicate, sedation.", 'recommendation': "Use one."},
  {'id': "ppis", 'members': _ppis, 'severity': _mod, 'title': "Duplicate PPI", 'detail': "Two proton-pump inhibitors — duplicate.", 'recommendation': "Use one."},
];

final comboRules = [
  {'id': "combo-hypok-triple", 'requiredSets': [_beta2, _steroids, ["furosemide"]], 'severity': _sev, 'title': "Severe hypokalaemia triple — β₂-agonist + steroid + furosemide", 'detail': "Triple hypokalaemia risk (β₂ + steroid + loop).", 'recommendation': "Aggressive K⁺ monitoring and replacement; consider alternatives.", 'monitoring': "K⁺ q6h, ECG."},
  {'id': "combo-qt-triple", 'requiredSets': [["domperidone"], [..._macrolides, "levofloxacin", "hydroxyzine"], ["ondansetron"]], 'severity': _sev, 'title': "QT stack triple", 'detail': "Three QT-prolonging drugs together.", 'recommendation': "Do not combine.", 'monitoring': "ECG, K⁺, Mg²⁺."},
  {'id': "combo-renal-triple", 'requiredSets': [_aminoglycosides, ["furosemide"], _nsaids], 'severity': _sev, 'title': "Renal insult triple — aminoglycoside + furosemide + NSAID", 'detail': "Triple nephrotoxic/ototoxic.", 'recommendation': "Avoid triple; daily creatinine.", 'monitoring': "Creatinine, drug levels, hearing."},
];

int get interactionRuleCount => pairRules.length + classRules.length + comboRules.length;

InteractionReport checkInteractions(List<String> drugIds){
  final ids = drugIds.toSet().toList();
  // filter unknown
  final known = drugs.map((d) => d.id).toSet();
  final filtered = ids.where((id) => known.contains(id)).toList();
  List<InteractionFinding> findings = [];
  // Pair rules
  for (final r in pairRules) {
    final inA = r.a.where(filtered.contains).toList();
    final inB = r.b.where((d) => filtered.contains(d) && !inA.contains(d)).toList();
    if (inA.isEmpty || inB.isEmpty) continue;
    String names(List<String> l) => l.map((d) => getDrug(d)?.genericName ?? d).join(" / ");
    findings.add(InteractionFinding(
      id: r.id, severity: r.severity, title: r.title,
      drugsInvolved: [...inA, ...inB],
      drugsDisplay: "${names(inA)} + ${names(inB)}",
      detail: r.detail, recommendation: r.recommendation, monitoring: r.monitoring,
    ));
  }
  // Class rules
  for (var r in classRules) {
    List<String> members = List<String>.from(r['members'] as List);
    int count = members.where((m) => filtered.contains(m)).length;
    if (count >= 2) {
      List<String> involved = members.where((m) => filtered.contains(m)).toList();
      findings.add(InteractionFinding(
        id: r['id'] as String,
        severity: r['severity'] as InteractionSeverity,
        title: r['title'] as String,
        drugsInvolved: involved,
        drugsDisplay: involved.map((id) => getDrug(id)?.genericName ?? id).join(" + "),
        detail: r['detail'] as String,
        recommendation: r['recommendation'] as String,
      ));
    }
  }
  // Combo rules
  for (var r in comboRules) {
    List<List<String>> sets = List<List<String>>.from((r['requiredSets'] as List).map((e) => List<String>.from(e as List)));
    bool all = true;
    for (var s in sets) {
      if (!s.any((id) => filtered.contains(id))) { all = false; break; }
    }
    if (all) {
      List<String> involved = [];
      for (var s in sets) {
        for (var id in s) if (filtered.contains(id)) { involved.add(id); break; }
      }
      findings.add(InteractionFinding(
        id: r['id'] as String,
        severity: r['severity'] as InteractionSeverity,
        title: r['title'] as String,
        drugsInvolved: involved,
        drugsDisplay: involved.map((id) => getDrug(id)?.genericName ?? id).join(" + "),
        detail: r['detail'] as String,
        recommendation: r['recommendation'] as String,
        monitoring: (r['monitoring'] as String?) ?? "",
      ));
    }
  }
  // Dedupe by id
  final seen = <String>{};
  findings = findings.where((f) => seen.add(f.id)).toList();
  // Sort severe first
  findings.sort((a,b){
    int order(InteractionSeverity s) => s == InteractionSeverity.severe ? 0 : s == InteractionSeverity.moderate ? 1 : 2;
    return order(a.severity).compareTo(order(b.severity));
  });
  int severe = findings.where((f) => f.severity == InteractionSeverity.severe).length;
  int moderate = findings.where((f) => f.severity == InteractionSeverity.moderate).length;
  int minor = findings.where((f) => f.severity == InteractionSeverity.minor).length;
  int pairs = filtered.length * (filtered.length -1) ~/2;
  return InteractionReport(ok: true, drugIds: filtered, findings: findings, summary: {'total': findings.length, 'severe': severe, 'moderate': moderate, 'minor': minor, 'drugsChecked': filtered.length, 'pairsChecked': pairs, 'rulesEvaluated': interactionRuleCount});
}

String interactionRulesDigest(){
  StringBuffer sb = StringBuffer();
  sb.writeln("Pair rules:");
  for (var r in pairRules) sb.writeln("- ${r.id}: ${r.a} + ${r.b} (${r.severity}) — ${r.title}");
  sb.writeln("Class rules:");
  for (var r in classRules) sb.writeln("- ${r['id']}: ${r['members']} (${r['severity']})");
  sb.writeln("Combo rules:");
  for (var r in comboRules) sb.writeln("- ${r['id']}: ${r['requiredSets']} (${r['severity']})");
  return sb.toString();
}
