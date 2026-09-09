import '../data/drugs.dart';
import '../models/types.dart';

final pairRules = [
  {'id': "dompe-qt-macro-azi", 'a': "domperidone", 'b': "azithromycin", 'severity': InteractionSeverity.severe, 'title': "QT prolongation — avoid combination", 'detail': "Both domperidone and azithromycin prolong the QT interval; together the risk of torsades de pointes is materially increased.", 'recommendation': "Avoid co-prescribing.", 'monitoring': "ECG + electrolytes if unavoidable."},
  {'id': "dompe-qt-macro-clari", 'a': "domperidone", 'b': "clarithromycin", 'severity': InteractionSeverity.severe, 'title': "QT prolongation + CYP3A4 inhibition — contraindicated", 'detail': "Clarithromycin both prolongs QT and inhibits CYP3A4, raising domperidone exposure.", 'recommendation': "Do not co-prescribe.", 'monitoring': "ECG if previously exposed."},
  {'id': "dompe-qt-ondan", 'a': "domperidone", 'b': "ondansetron", 'severity': InteractionSeverity.severe, 'title': "Additive QT prolongation", 'detail': "Ondansetron and domperidone each prolong QT.", 'recommendation': "Avoid combination.", 'monitoring': "K⁺, Mg²⁺ and ECG."},
  {'id': "gent-ototo-furos", 'a': "gentamicin", 'b': "furosemide", 'severity': InteractionSeverity.severe, 'title': "Ototoxicity and nephrotoxicity stack", 'detail': "Aminoglycosides and loop diuretics are ototoxic and nephrotoxic together.", 'recommendation': "Avoid concurrent use.", 'monitoring': "Daily creatinine + levels; hearing check."},
  {'id': "gent-nephro-nsaid", 'a': "gentamicin", 'b': "ibuprofen", 'severity': InteractionSeverity.moderate, 'title': "Nephrotoxicity — NSAID + aminoglycoside", 'detail': "NSAIDs reduce renal perfusion; with gentamicin, AKI risk rises.", 'recommendation': "Avoid NSAID while on gentamicin; use paracetamol.", 'monitoring': "Creatinine, urine output."},
  {'id': "steroid-nsaid-gi", 'a': "prednisolone", 'b': "ibuprofen", 'severity': InteractionSeverity.moderate, 'title': "GI bleeding risk — steroid + NSAID", 'detail': "Corticosteroids and NSAIDs both increase GI bleeding risk.", 'recommendation': "Avoid NSAID with steroids; if needed, add PPI and monitor.", 'monitoring': "Watch for melaena, Hb."},
  {'id': "steroid-nsaid-dexa", 'a': "dexamethasone", 'b': "ibuprofen", 'severity': InteractionSeverity.moderate, 'title': "GI bleeding — dexamethasone + NSAID", 'detail': "As above, with dexamethasone.", 'recommendation': "Avoid NSAID with dexamethasone.", 'monitoring': "GI symptoms."},
  {'id': "salb-hypok-steroid", 'a': "salbutamol-oral", 'b': "prednisolone", 'severity': InteractionSeverity.moderate, 'title': "Hypokalaemia — salbutamol + steroid", 'detail': "β₂-agonists and steroids both lower K⁺.", 'recommendation': "Monitor K⁺ with frequent salbutamol + steroids.", 'monitoring': "K⁺, ECG."},
  {'id': "salb-neb-hypok-steroid", 'a': "salbutamol-neb", 'b': "prednisolone", 'severity': InteractionSeverity.moderate, 'title': "Hypokalaemia — nebulised salbutamol + steroid", 'detail': "Nebulised salbutamol + steroids lower K⁺.", 'recommendation': "Monitor K⁺.", 'monitoring': "K⁺."},
  {'id': "salb-neb-hypok-furos", 'a': "salbutamol-neb", 'b': "furosemide", 'severity': InteractionSeverity.moderate, 'title': "Hypokalaemia — salbutamol + furosemide", 'detail': "Both lower K⁺.", 'recommendation': "Monitor K⁺.", 'monitoring': "K⁺, ECG."},
  {'id': "salb-hypok-furos", 'a': "salbutamol-oral", 'b': "furosemide", 'severity': InteractionSeverity.moderate, 'title': "Hypokalaemia — oral salbutamol + furosemide", 'detail': "Both lower K⁺.", 'recommendation': "Monitor K⁺.", 'monitoring': "K⁺."},
  {'id': "morph-sed-chlor", 'a': "morphine-iv", 'b': "chlorphenamine", 'severity': InteractionSeverity.moderate, 'title': "Sedation — morphine + chlorphenamine", 'detail': "Opioid + sedating antihistamine → CNS depression.", 'recommendation': "Avoid combination; use non-sedating antihistamine.", 'monitoring': "Sedation score, RR."},
  {'id': "ondan-qt-macro-azi", 'a': "ondansetron", 'b': "azithromycin", 'severity': InteractionSeverity.moderate, 'title': "QT — ondansetron + azithromycin", 'detail': "Both prolong QT.", 'recommendation': "Monitor ECG if combined.", 'monitoring': "ECG."},
  {'id': "ondan-qt-macro-clari", 'a': "ondansetron", 'b': "clarithromycin", 'severity': InteractionSeverity.moderate, 'title': "QT — ondansetron + clarithromycin", 'detail': "Both prolong QT.", 'recommendation': "Monitor ECG.", 'monitoring': "ECG."},
  {'id': "para-ibu-info", 'a': "paracetamol", 'b': "ibuprofen", 'severity': InteractionSeverity.minor, 'title': "Paracetamol + ibuprofen — generally safe", 'detail': "Combination is commonly used for fever/pain; no significant interaction.", 'recommendation': "Can be used together or alternated with clear plan.", 'monitoring': ""},
];

final classRules = [
  {'id': "penicillins", 'members': ["amoxicillin", "coamoxiclav", "flucloxacillin", "penicillin-v"], 'severity': InteractionSeverity.moderate, 'title': "Duplicate β-lactam — penicillins", 'detail': "Two penicillins together — duplicate therapy, no added benefit, more adverse effects.", 'recommendation': "Use single agent; de-duplicate."},
  {'id': "macrolides", 'members': ["azithromycin", "clarithromycin"], 'severity': InteractionSeverity.moderate, 'title': "Duplicate macrolide", 'detail': "Two macrolides — duplicate, QT and GI risk.", 'recommendation': "Use one macrolide."},
  {'id': "cephalosporins", 'members': ["cephalexin", "cefixime", "ceftriaxone"], 'severity': InteractionSeverity.moderate, 'title': "Duplicate cephalosporin", 'detail': "Two cephalosporins — duplicate.", 'recommendation': "Use one."},
  {'id': "steroids", 'members': ["prednisolone", "dexamethasone"], 'severity': InteractionSeverity.moderate, 'title': "Duplicate corticosteroid", 'detail': "Two steroids — duplicate, adrenal suppression.", 'recommendation': "Use one steroid per indication."},
  {'id': "antihistamines", 'members': ["cetirizine", "chlorphenamine"], 'severity': InteractionSeverity.moderate, 'title': "Duplicate antihistamine", 'detail': "Two antihistamines — duplicate, sedation.", 'recommendation': "Use one."},
];

final comboRules = [
  {'id': "combo-hypok-triple", 'requiredSets': [["salbutamol-oral", "salbutamol-neb"], ["prednisolone", "dexamethasone"], ["furosemide"]], 'severity': InteractionSeverity.severe, 'title': "Severe hypokalaemia triple — salbutamol + steroid + furosemide", 'detail': "Triple hypokalaemia risk (β₂ + steroid + loop).", 'recommendation': "Aggressive K⁺ monitoring and replacement; consider alternatives.", 'monitoring': "K⁺ q6h, ECG."},
  {'id': "combo-qt-triple", 'requiredSets': [["domperidone"], ["azithromycin", "clarithromycin"], ["ondansetron"]], 'severity': InteractionSeverity.severe, 'title': "QT stack triple", 'detail': "Three QT-prolonging drugs together.", 'recommendation': "Avoid triple; ECG mandatory if used.", 'monitoring': "ECG, K⁺, Mg²⁺."},
  {'id': "combo-renal-triple", 'requiredSets': [["gentamicin"], ["furosemide"], ["ibuprofen"]], 'severity': InteractionSeverity.severe, 'title': "Renal insult triple — gentamicin + furosemide + ibuprofen", 'detail': "Triple nephrotoxic/ototoxic.", 'recommendation': "Avoid triple; daily creatinine.", 'monitoring': "Creatinine, drug levels, hearing."},
];

InteractionReport checkInteractions(List<String> drugIds){
  final ids = drugIds.toSet().toList();
  // filter unknown
  final known = drugs.map((d) => d.id).toSet();
  final filtered = ids.where((id) => known.contains(id)).toList();
  List<InteractionFinding> findings = [];
  // Pair rules
  for (var r in pairRules) {
    String a = r['a'] as String; String b = r['b'] as String;
    if (filtered.contains(a) && filtered.contains(b)) {
      findings.add(InteractionFinding(
        id: r['id'] as String,
        severity: r['severity'] as InteractionSeverity,
        title: r['title'] as String,
        drugsInvolved: [a,b],
        drugsDisplay: "${getDrug(a)?.genericName ?? a} + ${getDrug(b)?.genericName ?? b}",
        detail: r['detail'] as String,
        recommendation: r['recommendation'] as String,
        monitoring: (r['monitoring'] as String?) ?? "",
      ));
    }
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
  return InteractionReport(ok: true, drugIds: filtered, findings: findings, summary: {'total': findings.length, 'severe': severe, 'moderate': moderate, 'minor': minor, 'drugsChecked': filtered.length, 'pairsChecked': pairs, 'rulesEvaluated': pairRules.length + classRules.length + comboRules.length});
}

String interactionRulesDigest(){
  StringBuffer sb = StringBuffer();
  sb.writeln("Pair rules:");
  for (var r in pairRules) sb.writeln("- ${r['id']}: ${r['a']} + ${r['b']} (${r['severity']}) — ${r['title']}");
  sb.writeln("Class rules:");
  for (var r in classRules) sb.writeln("- ${r['id']}: ${r['members']} (${r['severity']})");
  sb.writeln("Combo rules:");
  for (var r in comboRules) sb.writeln("- ${r['id']}: ${r['requiredSets']} (${r['severity']})");
  return sb.toString();
}
