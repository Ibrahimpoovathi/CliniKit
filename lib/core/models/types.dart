// CliniKit Types - port of src/lib/clinical/types.ts
enum Severity { normal, borderline, mild, moderate, severe, info }

enum CalculatorCategoryId {
  general, renal, emergency, cardiology, pulmonary, gastro, paediatrics,
  respiratory, neuro, obg, surgery
}

class CategoryMeta {
  final CalculatorCategoryId id;
  final String label;
  final String icon;
  final String blurb;
  const CategoryMeta({required this.id, required this.label, required this.icon, required this.blurb});
}

class NumberField {
  final String id, label;
  final String? unit, placeholder, helpText;
  final double? min, max, step;
  final bool required;
  const NumberField({required this.id, required this.label, this.unit, this.min, this.max, this.step, this.placeholder, this.required = true, this.helpText});
}

class SelectOption { final String value, label; const SelectOption(this.value, this.label); }
class SelectField {
  final String id, label;
  final List<SelectOption> options;
  final String? helpText;
  const SelectField({required this.id, required this.label, required this.options, this.helpText});
}
class CheckboxField {
  final String id, label;
  final String? helpText;
  final double? points;
  const CheckboxField({required this.id, required this.label, this.helpText, this.points});
}

class CalculatorMeta {
  final String id, name, description, useCase, outputLabel;
  final String? abbr, outputUnit, reference;
  final CalculatorCategoryId category;
  final List<String> tags;
  final List<String>? searchAliases;
  final List<dynamic> fields;
  final bool popular;
  const CalculatorMeta({
    required this.id, required this.name, this.abbr, required this.category,
    required this.description, required this.useCase, required this.tags,
    this.searchAliases, required this.fields, required this.outputLabel, this.outputUnit, this.reference, this.popular=false
  });
}

class Band {
  final String label, range;
  final bool active;
  final Severity severity;
  const Band(this.label, this.range, this.active, this.severity);
}

class CalcOutput {
  final dynamic primary; // {label, value, unit, severity}
  final List<dynamic> secondary, details;
  final String interpretation, formula;
  final List<Band>? bands;
  final List<String> notes;
  final List<String>? followUp;
  const CalcOutput({required this.primary, required this.secondary, required this.interpretation, required this.details, required this.formula, this.bands, required this.notes, this.followUp});
}

// Paeds types
enum DrugCategoryId { analgesic, antibiotic, antiemetic, respiratory, steroid, antihistamine, emergency, gi, cardio, anthelmintic, antiviral, supplement }
class DrugCategoryMeta { final DrugCategoryId id; final String label, icon; const DrugCategoryMeta(this.id,this.label,this.icon); }
enum FormulationKind { liquid, solid, injection }
class DrugFormulation {
  final String id, label, perUnit, device;
  final FormulationKind kind;
  final String route;
  final double strengthMg;
  final double concentrationMgPerMl;
  final double stepMl;
  final int? minAgeMonths;
  final String? note;
  const DrugFormulation({required this.id, required this.label, required this.kind, required this.route, required this.strengthMg, required this.perUnit, required this.concentrationMgPerMl, required this.device, required this.stepMl, this.minAgeMonths, this.note});
}
class DoseRegimen { final String id, label; final double mgPerKg; final double? fixedMg; final int perDay; final bool prn; final String? note; /* Routes this regimen is valid for; null = any. */ final List<String>? routes; /* Limits for this regimen, overriding the drug-level ones. */ final double? maxSingleMg, minSingleMg; const DoseRegimen({required this.id, required this.label, required this.mgPerKg, required this.perDay, this.fixedMg, this.prn=false, this.note, this.routes, this.maxSingleMg, this.minSingleMg}); }
class DrugDosing {
  final double minMgPerKgDose, maxMgPerKgDose;
  final List<DoseRegimen> regimens;
  final double? maxSingleMg, minSingleMg, maxDailyMg, maxDailyMgPerKg;
  final int? minAgeMonths;
  final String? renalNote;
  const DrugDosing({required this.minMgPerKgDose, required this.maxMgPerKgDose, required this.regimens, this.maxSingleMg, this.minSingleMg, this.maxDailyMg, this.maxDailyMgPerKg, this.minAgeMonths, this.renalNote});
}
class Drug {
  final String id, genericName, drugClass;
  final DrugCategoryId category;
  final List<String> indications, cautions;
  final DrugDosing dosing;
  final List<DrugFormulation> formulations;
  final List<String>? brandExamples;
  const Drug({required this.id, required this.genericName, required this.drugClass, required this.category, required this.indications, required this.dosing, required this.formulations, required this.cautions, this.brandExamples});
}
class DoseSafeguard { final String level, label, detail; const DoseSafeguard(this.level,this.label,this.detail); }
class DoseResult {
  final bool ok; final String? error;
  final Map<String,dynamic> drug, formulation, regimen, computed;
  final List<DoseSafeguard> safeguards; final List<String> warnings; final String measuringAdvice;
  const DoseResult({required this.ok, this.error, required this.drug, required this.formulation, required this.regimen, required this.computed, required this.safeguards, required this.warnings, required this.measuringAdvice});
}
class ResusItem { final String label, detail, value, unit; final String? note; final bool? capped; const ResusItem(this.label,this.detail,this.value,this.unit,{this.note,this.capped}); }
class ResusResult { final bool ok; final String? error; final double weightKg; final List<String> weightWarnings; final List<ResusItem> items; final Map<String,String>? ett; const ResusResult({required this.ok,this.error,required this.weightKg,required this.weightWarnings,required this.items,this.ett}); }
class CalcRecordDto { final String id, calculatorId, calculatorName, category, inputsJson, primaryValue; final String? primaryUnit, severity, resultJson, createdAt; const CalcRecordDto({required this.id, required this.calculatorId, required this.calculatorName, required this.category, required this.inputsJson, required this.primaryValue, this.primaryUnit, this.severity, this.resultJson, this.createdAt}); }
enum InteractionSeverity { severe, moderate, minor }
class InteractionFinding { final String id, title, detail, recommendation, drugsDisplay, monitoring; final InteractionSeverity severity; final List<String> drugsInvolved; const InteractionFinding({required this.id, required this.severity, required this.title, required this.drugsInvolved, required this.drugsDisplay, required this.detail, required this.recommendation, this.monitoring=''}); }
class InteractionReport { final bool ok; final List<String> drugIds; final List<InteractionFinding> findings; final Map<String,int> summary; const InteractionReport({required this.ok, required this.drugIds, required this.findings, required this.summary}); }
