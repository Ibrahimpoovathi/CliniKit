# CliniKit — The Clinician's Toolkit

> **Offline Clinical Calculators & Paediatric Dosing** — 100 calculators, 59 drugs, zero network. Fast, reliable answers at the point of care.

[![Flutter](https://img.shields.io/badge/Flutter-3.22.3-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart SDK](https://img.shields.io/badge/Dart-3.4.4-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Version](https://img.shields.io/badge/version-1.5.4%2B9-emerald?label=CliniKit)](pubspec.yaml)
[![Calculators](https://img.shields.io/badge/calculators-100-blue)](lib/core/data/registry.dart)
[![Drugs](https://img.shields.io/badge/drugs-59-teal)](lib/core/data/drugs.dart)
[![Tests](https://img.shields.io/badge/tests-232%2F232-success)](test/clinical_reference_test.dart)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Linux-lightgrey)](android/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

> ⚠️ **Clinical Decision Support Only** — always verify against local protocols and formularies. This app does not replace clinical judgment. Verify critical doses and resuscitation values with a second checker.

> 🩺 **Not yet clinically reviewed.** No clinician has reviewed any version of this app. 1.5.4 is published for clinician review only and must not be used for patient care.

---

## Table of Contents

- [Overview](#overview)
- [Features](#-features)
- [Clinical Calculators — 100 across 10 Categories](#-clinical-calculators--100-across-10-categories)
- [Paediatric Dosing — 59 Drugs across 12 Categories](#-paediatric-dosing--59-drugs-across-12-categories)
- [Interaction Checker](#-interaction-checker)
- [Broselow Tape & Resuscitation Card](#-broselow-tape--resuscitation-card)
- [Unit Converter](#-unit-converter)
- [Command Palette](#-command-palette)
- [Screenshots](#-screenshots)
- [Architecture](#️-architecture)
- [Project Structure](#-project-structure)
- [Tech Stack](#️-tech-stack)
- [Getting Started](#-getting-started)
- [Build & Release](#-build--release)
- [Usage Guide](#-usage-guide)
- [Data Persistence & Offline-First](#-data-persistence--offline-first)
- [Theming & UI](#-theming--ui)
- [Testing](#-testing)
- [Calculation References](#-calculation-references)
- [Roadmap](#️-roadmap)
- [Version History](#-version-history)
- [Contributing](#-contributing)
- [Medical Disclaimer](#-medical-disclaimer)
- [License](#-license)

---

## Overview

**CliniKit** (`clinikit_app` `1.5.4+9` in `pubspec.yaml`) is an offline-first Flutter toolkit for clinicians.

- **100 calculators** across 10 categories, declared in `lib/core/data/registry.dart` and executed by `runCalculator()` in `lib/core/logic/engine.dart`
- **59 paediatric drugs** across 12 categories in `lib/core/data/drugs.dart`, with weight/age-aware dosing (including fixed-dose band regimens) via `computeDose()` in `lib/core/logic/dose_engine.dart`
- **41-rule interaction checker** (`lib/core/logic/interactions.dart`) — pair, class and combo rules with severity chips
- **9-band Broselow tape** (`lib/features/paeds/resus_tape.dart`, 3–36 kg) + **9-item resuscitation card** with ETT sizing via `computeResus()`
- **10-pair unit converter** and **search in the top bar** (fuzzy search across calculators, drugs, tabs)
- **100% offline** — all formulas, drug tables and thresholds are in-code Dart constants; no API, no sync, no `INTERNET` permission in `AndroidManifest.xml`
- **3-tab shell** (`lib/app_shell.dart`): Dashboard · Calculators · Peds Dose, with theme toggle, search trigger, History button (its badge counts entries added since History was last opened) and disclaimer bar

Description from `pubspec.yaml`:

```
CliniKit - Offline Clinical Calculators & Paediatric Dosing
```

---

## ✨ Features

| Area | Detail | Source |
|------|--------|--------|
| **Calculators** | 100 searchable, category-grouped, `popular` flagged, with severity bands, interpretation, formula, notes, follow-up | `lib/core/data/registry.dart`, `lib/core/logic/engine.dart` |
| **Search** | Normalized diacritic/subscript/dash-tolerant search across name/description/useCase/tags/aliases | `lib/core/utils/calc_helpers.dart:normalizeSearchTerm` |
| **Paeds Dosing** | Weight (0.5–120 kg) + age, regimen/formulation picker, fixed-dose band regimens, volume/tablet math, safeguards (ok/warn/danger) | `lib/core/logic/dose_engine.dart:computeDose` |
| **Interaction Checker** | 41 rules (pair/class/combo), severity chips, load-from-dose-log, clear | `lib/core/logic/interactions.dart`, `lib/features/paeds/interaction_checker.dart` |
| **Broselow Tape** | 9 bands 3–36 kg, tap-to-set weight, per-band ETT/adrenaline/defib/fluid/amio/atropine | `lib/features/paeds/resus_tape.dart` |
| **Resus Card** | Weight-based arrest/anaphylaxis/defib/fluid/antiarrhythmic dosing + ETT for age | `lib/core/logic/dose_engine.dart:computeResus`, `lib/features/paeds/resus_card.dart` |
| **Unit Converter** | 10 clinical pairs with two-way live conversion | `lib/features/tools/unit_converter.dart` |
| **Command Palette** | Search across calculators, drugs and tabs | `lib/core/widgets/command_palette.dart` |
| **Compare** | _Compare all formulations_ bottom sheet that re-runs `computeDose` per formulation | `lib/features/paeds/paeds_page.dart` |
| **Dashboard** | One-tap paediatric emergency doses, favorites, hero panel, CountUp stats (calculators/drugs/history), activity sparkline, recent history, unit converter | `lib/features/dashboard/dashboard_page.dart` |
| **History** | Last 50 calculations + 50 dose logs, favorites set, copy summary, clear | `lib/core/store/app_store.dart`, `lib/features/history/history_page.dart` |
| **Offline** | No network permission in `android/app/src/main/AndroidManifest.xml` | `android/` |
| **Theming** | Material 3, emerald seed, light + dark, reduced-motion respect, tabular numerals | `lib/core/theme.dart` |

---

## 📊 Clinical Calculators — 100 across 10 Categories

Registry: `lib/core/data/registry.dart` — each `CalculatorMeta` defines `id`, `name`, `abbr`, `description`, `useCase`, `tags`, `searchAliases`, `fields` (`number`/`select`/`checkbox`), `outputLabel`/`outputUnit`, `reference`, `popular`. Engine: `engines` map in `lib/core/logic/engine.dart`, dispatched by `runCalculator(id, inputs)` with `CalculationError` on bad input.

✅ = popular (pinned/surfaced first).

### General & Bedside Essentials — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 1 | `bmi` | Body Mass Index (BMI) | ✅ |
| 2 | `map` | Mean Arterial Pressure (MAP) | ✅ |
| 3 | `bsa` | Body Surface Area (Mosteller) | ✅ |
| 4 | `ibw` | Ideal Body Weight (Devine) | ✅ |
| 5 | `abw` | Adjusted Body Weight | — |
| 6 | `weightdose` | Weight-Based Dosing | ✅ |
| 7 | `ebv` | Estimated Blood Volume (EBV) | — |
| 8 | `abl` | Allowable Blood Loss | — |
| 9 | `pedsfluids` | Maintenance Fluids (4-2-1 Rule) | ✅ |
| 10 | `holliday` | Paediatric Maintenance Fluids (Holliday–Segar) | — |

### Cardiology — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 11 | `qtc` | Corrected QT Interval (QTc) | — |
| 12 | `heart` | HEART Score (Chest Pain) | ✅ |
| 13 | `timi` | TIMI Risk Score (UA/NSTEMI) | — |
| 14 | `grace` | GRACE ACS Risk Score | ✅ |
| 15 | `cha2ds2vasc` | CHA₂DS₂-VASc Score | ✅ |
| 16 | `hasbled` | HAS-BLED Score | — |
| 17 | `orbit` | ORBIT Bleeding Score | — |
| 18 | `ascvd` | ASCVD Risk — Pooled Cohort Equations | ✅ |
| 19 | `framingham` | Framingham 10-Year CVD Risk | — |
| 20 | `killip` | Killip Classification (AMI) | — |

### Renal, Electrolytes & Acid–Base — 11

| # | ID | Name | Popular |
|---|----|------|---------|
| 21 | `crcl` | Creatinine Clearance (Cockcroft-Gault) | ✅ |
| 22 | `egfr` | eGFR (CKD-EPI 2021) | — |
| 23 | `fena` | Fractional Excretion of Sodium | — |
| 24 | `corrna` | Corrected Sodium (Hyperglycaemia) | ✅ |
| 25 | `freewater` | Free Water Deficit | ✅ |
| 26 | `corrca` | Corrected Calcium (Albumin) | — |
| 27 | `agap` | Anion Gap (± albumin-corrected) | ✅ |
| 28 | `winters` | Winter's Formula | — |
| 29 | `deltaratio` | Delta Ratio (ΔAG / ΔHCO₃) | — |
| 30 | `osmolality` | Serum Osmolality (Calculated) | — |
| 31 | `osmolargap` | Osmolar Gap | ✅ |

### Respiratory — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 32 | `wellsdvt` | Wells Score — DVT | — |
| 33 | `wellspe` | Wells Score — PE | ✅ |
| 34 | `perc` | PERC Rule — PE Exclusion | — |
| 35 | `pesi` | PESI — PE Severity Index | ✅ |
| 36 | `aagradient` | A–a Gradient | — |
| 37 | `pfratio` | P/F Ratio & Berlin ARDS | ✅ |
| 38 | `curb65` | CURB-65 Score | — |
| 39 | `psi` | PSI / PORT Score | — |
| 40 | `centor` | Centor / McIsaac Score | — |
| 41 | `bode` | BODE Index (COPD) | — |

### Gastroenterology & Hepatology — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 42 | `childpugh` | Child–Pugh Score | ✅ |
| 43 | `meldna` | MELD-Na Score | — |
| 44 | `gbs` | Glasgow–Blatchford Score | ✅ |
| 45 | `rockall` | Rockall Score (Complete) | — |
| 46 | `ranson` | Ranson Criteria — Pancreatitis | — |
| 47 | `bisap` | BISAP Score | — |
| 48 | `fib4` | FIB-4 Index | — |
| 49 | `apri` | APRI Score | — |
| 50 | `maddrey` | Maddrey Discriminant Function | — |
| 51 | `alvarado` | Alvarado Score | — |

### Emergency & Critical Care — 11

| # | ID | Name | Popular |
|---|----|------|---------|
| 52 | `gcs` | Glasgow Coma Scale (GCS) | ✅ |
| 53 | `news2` | NEWS2 (National Early Warning Score 2) | ✅ |
| 54 | `qsofa` | qSOFA | — |
| 55 | `sofa` | SOFA Score (Sequential Organ Failure Assessment) | ✅ |
| 56 | `sirs` | SIRS Criteria | — |
| 57 | `shockindex` | Shock Index | — |
| 58 | `rts` | Revised Trauma Score (RTS) | — |
| 59 | `parkland` | Parkland Formula (Burn Fluid Resuscitation) | ✅ |
| 60 | `tbsanines` | TBSA — Rule of Nines | — |
| 61 | `lundbrowder` | Lund & Browder Burn Chart | — |
| 62 | `drip` | IV Infusion & Drip Rate | ✅ |

### Neurology — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 63 | `nihss` | NIH Stroke Scale (NIHSS) | ✅ |
| 64 | `abcd2` | ABCD² Score — Post-TIA Stroke Risk | — |
| 65 | `ichscore` | ICH Score (Intracerebral Haemorrhage) | ✅ |
| 66 | `hunthess` | Hunt & Hess Grade (SAH) | — |
| 67 | `fourscore` | FOUR Score (Coma) | — |
| 68 | `mrs` | Modified Rankin Scale (mRS) | — |
| 69 | `barthel` | Barthel Index of ADL | — |
| 70 | `rass` | RASS — Richmond Agitation–Sedation Scale | — |
| 71 | `ciwa` | CIWA-Ar — Alcohol Withdrawal | ✅ |
| 72 | `phq9` | PHQ-9 — Depression Severity | ✅ |

### Paediatrics — 10

| # | ID | Name | Popular |
|---|----|------|---------|
| 73 | `pedsweight` | Paediatric Weight Estimation | — |
| 74 | `apgar` | APGAR Score | ✅ |
| 75 | `pedsett` | Paediatric ETT Size & Depth | — |
| 76 | `pedgcs` | Paediatric Glasgow Coma Scale | — |
| 77 | `westley` | Westley Croup Score | — |
| 78 | `pram` | PRAM — Paediatric Asthma Score | — |
| 79 | `cds` | Clinical Dehydration Scale | — |
| 80 | `fluiddeficit` | Paediatric Fluid Deficit | — |
| 81 | `bilirubin` | Neonatal Bilirubin — Phototherapy (AAP 2022) | ✅ |
| 82 | `pedvitals` | Paediatric Vitals & Hypotension Cutoff | — |

### Obstetrics & Gynaecology — 9

| # | ID | Name | Popular |
|---|----|------|---------|
| 83 | `edd` | Pregnancy Dating — Naegele EDD & Gestational Age | ✅ |
| 84 | `crl` | Gestational Age from CRL (Robinson–Fleming) | ✅ |
| 85 | `bishop` | Bishop Score | ✅ |
| 86 | `iomgain` | Pregnancy Weight Gain — IOM Targets | — |
| 87 | `fgscore` | Ferriman–Gallwey Hirsutism Score | — |
| 88 | `rmi` | Risk of Malignancy Index (RMI) | ✅ |
| 89 | `gdm` | GDM Diagnosis — OGTT Thresholds | — |
| 90 | `vbac` | VBAC Success — Flamm–Geiger Score | — |
| 91 | `epds` | Edinburgh Postnatal Depression Scale | ✅ |

### Surgery & Perioperative — 9

| # | ID | Name | Popular |
|---|----|------|---------|
| 92 | `asa` | ASA Physical Status | ✅ |
| 93 | `charlson` | Charlson Comorbidity Index | ✅ |
| 94 | `rcri` | Revised Cardiac Risk Index (Lee) | ✅ |
| 95 | `surgapgar` | Surgical Apgar Score | ✅ |
| 96 | `stopbang` | STOP-Bang OSA Screen | — |
| 97 | `cfs` | Clinical Frailty Scale (Rockwood) | ✅ |
| 98 | `ariscat` | ARISCAT — Postoperative Pulmonary Risk | — |
| 99 | `apache2` | APACHE II Score | ✅ |
| 100 | `hinchey` | Hinchey Staging — Diverticulitis | — |

> All names/descriptions/references taken from `lib/core/data/registry.dart`. Engines in `lib/core/logic/engine.dart` plus shared helpers (`lbCoeffs`, `burnBands`, `grace*`, `pceCoefs`/`pceRisk`, `band()`, `r1`/`r2`).

---

## 💊 Paediatric Dosing — 59 Drugs across 12 Categories

Formulary: `lib/core/data/drugs.dart` — each `Drug` (`lib/core/models/types.dart`) carries `DrugDosing` (mg/kg range, regimens incl. optional `fixedMg` band doses, max single/daily caps, min effective floor, age/renal guards) + `DrugFormulation` list (kind, route, strength, concentration, device, step, age guards) + `indications`/`cautions`/`brandExamples`.

Engine: `computeDose({drugId, formulationId, regimenId, weightKg, ageMonths, mgPerKg})` in `lib/core/logic/dose_engine.dart`.

### Analgesic / Antipyretic — 4

| Drug ID | Generic Name | Default Regimen | Forms |
|---------|--------------|-----------------|-------|
| `paracetamol` | Paracetamol (Acetaminophen) | 15 mg/kg q6h | syrup, suspension, drops, IV, tabs |
| `ibuprofen` | Ibuprofen | 8 mg/kg q8h | suspensions, tabs |
| `diclofenac` | Diclofenac | 1 mg/kg q8h | tabs |
| `mefenamic-acid` | Mefenamic acid | 8 mg/kg q8h | suspensions, tabs |

### Antibiotic — 28

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `amoxicillin` | Amoxicillin | 15 mg/kg 3×/d; high-dose 40 mg/kg 2×/d |
| `coamoxiclav` | Amoxicillin + Clavulanate | per-amox 8.3 TDS / 12.5 BD / 22.5 BD refractory |
| `ampicillin` | Ampicillin | 50 mg/kg q6h IV/IM |
| `flucloxacillin` | Flucloxacillin | 25 mg/kg 4×/d |
| `cloxacillin` | Cloxacillin | 25 mg/kg q6h |
| `penicillin-v` | Phenoxymethylpenicillin (Pen V) | 12.5 mg/kg QDS |
| `penicillin-g` | Benzylpenicillin (Pen G) IV | 50,000 U/kg (≈30 mg/kg) q6h |
| `piperacillin-tazobactam` | Piperacillin + Tazobactam | 100 mg/kg (pip) q8h |
| `meropenem` | Meropenem | 20 mg/kg q8h; 40 meningitis |
| `cotrimoxazole` | Cotrimoxazole (TMP + SMZ) | 3 mg/kg (TMP) BD; PCP 5 mg/kg q6h |
| `azithromycin` | Azithromycin | 10 mg/kg OD ×3 d |
| `clarithromycin` | Clarithromycin | 7.5 mg/kg 2×/d |
| `levofloxacin` | Levofloxacin | 10 mg/kg OD (restricted) |
| `amikacin` | Amikacin | 15 mg/kg OD |
| `gentamicin` | Gentamicin | 5 mg/kg OD (traditional TDS alt) |
| `cephalexin` | Cephalexin | 20 mg/kg QDS |
| `cefixime` | Cefixime | 5 mg/kg BD |
| `cefpodoxime` | Cefpodoxime | 5 mg/kg BD |
| `cefoperazone` | Cefoperazone (+ Sulbactam) | 50 mg/kg BD (150/d alt) |
| `cefotaxime` | Cefotaxime | 50 mg/kg q8h (q6h meningitis) |
| `ceftazidime` | Ceftazidime | 50 mg/kg q8h |
| `ceftriaxone` | Ceftriaxone | 50 mg/kg BD; OD alt; meningitis 100 mg/kg OD (over 20 kg: 50 mg/kg q12h, max 4 g/day) |
| `cefuroxime` | Cefuroxime | 15 mg/kg BD oral; 50 q8h IV |
| `colistin` | Colistin (Colistimethate) | 0.83 mg/kg q8h (≈25,000 IU/kg/dose) |
| `doxycycline` | Doxycycline | 2.2 mg/kg BD (≥8 y) |
| `linezolid` | Linezolid | 10 mg/kg q8h |
| `vancomycin` | Vancomycin IV | 15 mg/kg q6h (20 severe) |
| `metronidazole` | Metronidazole | 7.5 mg/kg TDS (10 severe) |

### Antiemetic — 1

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `ondansetron` | Ondansetron | 0.1 mg/kg q8h PRN |

### Respiratory — 4

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `salbutamol-oral` | Salbutamol (oral) | 0.1 mg/kg 3×/d |
| `salbutamol-neb` | Salbutamol (nebulised) | 0.15 mg/kg (floor 2.5, cap 5) |
| `levosalbutamol` | Levosalbutamol | 0.05 oral TDS / 0.075 neb |
| `montelukast` | Montelukast | fixed 4 / 5 / 10 mg OD by age |

### Corticosteroid — 2

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `prednisolone` | Prednisolone | 1.5 mg/kg OD asthma; 2 nephrotic |
| `dexamethasone` | Dexamethasone | 0.6 mg/kg croup once; 0.15 mild |

### Antihistamine — 5

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `cetirizine` | Cetirizine | 0.25 mg/kg OD (age bands noted) |
| `chlorphenamine` | Chlorphenamine | 0.1 mg/kg q8h PRN |
| `fexofenadine` | Fexofenadine | fixed 15 / 30 / 60 mg BD by age |
| `levocetirizine` | Levocetirizine | 0.125 mg/kg OD; fixed 2.5/5 >6 y |
| `hydroxyzine` | Hydroxyzine | 0.5 mg/kg q6h |

### GI — 5

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `domperidone` | Domperidone | 0.25 mg/kg 3×/d |
| `omeprazole` | Omeprazole | 1 mg/kg OD |
| `pantoprazole` | Pantoprazole | 1 mg/kg OD |
| `lansoprazole` | Lansoprazole | 1 mg/kg OD |
| `ranitidine` | Ranitidine | 3 mg/kg BD oral; 1 mg/kg q8h IV |

### Emergency — 2

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `adrenaline-im` | Adrenaline IM — anaphylaxis | 0.01 mg/kg IM q5–15 min (cap 0.5) |
| `morphine-iv` | Morphine IV/IM | 0.05 mg/kg IV / 0.1 IM |

### Cardiac — 1

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `furosemide` | Furosemide | 1 mg/kg OD/BD; 0.5 IV slow |

### Anthelmintic — 3

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `albendazole` | Albendazole | fixed 200 mg (1–2 y) / 400 mg (≥2 y) |
| `dec` | Diethylcarbamazine | 2 mg/kg q8h |
| `ivermectin` | Ivermectin | 0.2 mg/kg single |

### Antiviral — 2

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `acyclovir` | Acyclovir | 20 mg/kg QDS oral; 10–20 q8h IV |
| `oseltamivir` | Oseltamivir | fixed 12–75 mg BD by age/weight band |

### Supplements — 2

| Drug ID | Generic Name | Default Regimen |
|---------|--------------|-----------------|
| `iron` | Iron (elemental) | 3 mg/kg OD (1.5 BD alt) |
| `calcium` | Calcium (elemental) | 50 mg/kg BD (50–150/d) |

### Dose Engine Safeguards — `lib/core/logic/dose_engine.dart`

- **Weight gate** 0.5–120 kg; **age guards** (`minAgeMonths` on drug and formulation) with danger/warn safeguards; neonatal `<1 mo` warning
- **Weight–age plausibility** vs expected weight — warns on mismatch
- **mg/kg clamp** to `[min,max]` with warning; **max single cap**; **min effective floor** (`minSingleMg`); **daily cap** (dose is reduced to fit) vs min(`maxDailyMg`, `maxDailyMgPerKg × w`)
- **Fixed-dose path** (`DoseRegimen.fixedMg`) for band doses — skips weight scaling, keeps caps, adds `Fixed dose` safeguard
- **Liquids:** volume = dose/conc rounded down to `stepMl` (refused if the dose is below the smallest measurable volume), device advice by volume, flags ≤0.2 mL (error-prone) and ≥15 mL oral (large)
- **Solids:** rounded **down** to half tablets (whole units for capsules and enteric-coated tablets); refused if the tablet is too strong, warned if less than 80 % of the dose is delivered
- **Routes:** a regimen marked for one route (`DoseRegimen.routes`) cannot be used with a formulation for another
- Returns `DoseResult` with computed values, safeguards (`ok`/`warn`/`danger`), warnings and measuring advice

---

## 🚨 Interaction Checker

`lib/core/logic/interactions.dart` + `lib/features/paeds/interaction_checker.dart` — 41 rules (pair, class and combo), evaluated offline:

- Severity chips (severe / moderate / minor), per-finding title, drugs involved, detail, recommendation and monitoring
- Multi-select drug chips with category dots, "load from dose log", clear
- Rules are written for drug groups (all aminoglycosides, all NSAIDs, …), so every member is covered
- No match is shown as "no rule matched — check a formulary", never as "safe"
- Example rules: domperidone + macrolide QT (severe), gentamicin + furosemide + ibuprofen renal triple (severe), paracetamol + ibuprofen (minor/info)

---

## 🩺 Broselow Tape & Resuscitation Card

**Broselow tape** (`lib/features/paeds/resus_tape.dart`) — 9 bands, 3–36 kg (Grey → Green), horizontal scroll; tap a band to set the dosing weight. Each band shows a fixed cuffed tube size for its colour, plus adrenaline IV/IM, defibrillation, fluids, amiodarone and atropine from `computeResus()` at the band midpoint.

**Resuscitation card** (`computeResus()` in `lib/core/logic/dose_engine.dart` + `lib/features/paeds/resus_card.dart`):

| Item | Detail | Dose |
|------|--------|------|
| Adrenaline IV/IO — arrest | 0.01 mg/kg q3–5 min | cap 1 mg |
| Adrenaline IM — anaphylaxis | 0.01 mg/kg IM | cap 0.5 mg |
| Defibrillation | 2 J/kg → 4 J/kg | cap 200 J → 360 J |
| Fluid bolus | 20 mL/kg | cap 1000 mL |
| Amiodarone | 5 mg/kg | cap 300 mg |
| Lidocaine | 1 mg/kg | cap 100 mg |
| Atropine | 0.02 mg/kg | min 0.1, max 0.5 mg |
| Dextrose 10% | 5 mL/kg | cap 250 mL |
| Lorazepam | 0.1 mg/kg | cap 4 mg |

**ETT sizing** (by age): 2–18 y → cuffed `age/4+3.5`, uncuffed `age/4+4`, depth `age/2+12 cm`, suction derived; <1 y cuffed 3.0 / uncuffed 3.5 at 10 cm; 1 y cuffed 3.5 / uncuffed 4.0 at 11 cm; <3 kg newborn by weight. No size is shown without an age. Weight warnings for <3 kg (neonatal) and >50 kg (adult).

---

## 🔄 Unit Converter

`lib/features/tools/unit_converter.dart` — 10 clinical pairs with two-way live conversion: weight kg↔lb, length cm↔in, temperature °C↔°F, pressure mmHg↔kPa, glucose mg/dL↔mmol/L, creatinine mg/dL↔µmol/L, urea mg/dL↔mmol/L, bilirubin mg/dL↔µmol/L, cholesterol mg/dL↔mmol/L, HbA1c %↔mmol/mol.

---

## ⌘ Command Palette

`lib/core/widgets/command_palette.dart` — search from the top bar on every screen size (`normalizeSearchTerm`) across all 100 calculators, 59 drugs and 3 tabs, with quick-jump actions.

---

## 📸 Screenshots

> _No image assets are bundled (`pubspec.yaml` declares only `uses-material-design: true`). Add to `screenshots/` and reference here._

| Dashboard | Calculators | Peds Dose | Resus Card |
|-----------|-------------|-----------|------------|
| `lib/features/dashboard/dashboard_page.dart` | `lib/features/calculators/calculator_browser_page.dart` | `lib/features/paeds/paeds_page.dart` | `lib/features/paeds/resus_card.dart` |
| Emergency doses + favorites + hero + CountUp stats + sparkline + recent | Search + category chips + 2-col grid + ★ | Weight/age + drug/regimen/form + result + compare + tape + interactions | Red card + 9 items + ETT |

Placeholder paths: `screenshots/dashboard.png`, `screenshots/calculators.png`, `screenshots/paeds.png`, `screenshots/resus.png`.

---

## 🏗️ Architecture

```
MaterialApp (lib/main.dart)
 └─ ChangeNotifierProvider<AppStore> (provider)
     └─ AppShell StatefulWidget (lib/app_shell.dart)  tab=0..3
         ├─ AppBar: brand + search trigger + safety pill + theme toggle + History button + new-entries badge
         ├─ Body: pages[tab]
         │   ├─ [0] DashboardPage(onNavigate)
         │   │     └─ emergency doses + favorites + hero + stats + sparkline + recent + UnitConverterPage
         │   ├─ [1] CalculatorBrowserPage
         │   │     └─ showModalBottomSheet → CalculatorDialog → runCalculator() → addHistory()
         │   ├─ [2] PaedsPage
         │   │     ├─ computeDose() → DoseResult → addDoseLog() + compare sheet
         │   │     ├─ ResusCard → computeResus()
         │   │     ├─ ResusTape → onSelectWeight
         │   │     └─ InteractionChecker → checkInteractions()
         │   └─ [3] HistoryPage, from the AppBar (calculations + doses, copy summary, clear)
         ├─ _DisclaimerBar (dynamic calculator/drug counts)
         └─ NavigationBar (M3) 3 destinations
```

**Navigation:** `go_router` is declared but unused — all navigation is local `setState(tab)` + `showModalBottomSheet`/`DraggableScrollableSheet` + search dialog.

**State:** Single `AppStore extends ChangeNotifier` — favorites/history/doseLog/patient + theme/search-sort prefs, persisted via `SharedPreferences`, consumed via `watch`/`read`.

**Logic isolation:** UI ↔ `core/models/types.dart` ↔ `core/logic/{engine,dose_engine,interactions}.dart` ↔ `core/data/{registry,drugs}.dart` ↔ `core/utils/calc_helpers.dart` (`numVal`/`optNum`/`strVal`/`boolVal`/`checkboxVal`, `r1`/`r2`, `band()`, `normalizeSearchTerm`, `CalculationError`).

---

## 📁 Project Structure

```
CliniKit/
├── lib/
│   ├── main.dart                          # AppStore.load() + Provider root + themeMode
│   ├── app_shell.dart                     # 3-tab shell, brand, search trigger, disclaimer
│   ├── core/
│   │   ├── theme.dart                     # light/dark M3 themes, severity + category tints, CountUp, DotGrid
│   │   ├── models/types.dart              # Severity, CategoryIds, CalculatorMeta, Band, CalcOutput, Drug*, DoseResult, Resus*, Interaction*
│   │   ├── utils/calc_helpers.dart        # CalculationError, numVal/optNum/strVal/boolVal/checkboxVal, r1/r2, band, normalizeSearchTerm
│   │   ├── data/
│   │   │   ├── registry.dart              # 100 CalculatorMeta + 10 CategoryMeta
│   │   │   └── drugs.dart                 # 59 Drug + 12 DrugCategoryMeta
│   │   ├── logic/
│   │   │   ├── engine.dart                # runCalculator + 100 engines + shared helpers
│   │   │   ├── dose_engine.dart           # computeDose (mg/kg + fixed-dose) + computeResus
│   │   │   └── interactions.dart          # 41 interaction rules + checkInteractions
│   │   ├── store/app_store.dart           # AppStore ChangeNotifier + SharedPreferences (caps 50)
│   │   └── widgets/
│   │       ├── chip_group.dart            # ChipVariant family (5 recipes)
│   │       ├── command_palette.dart       # search dialog
│   │       └── confirm_clear.dart         # asks before clearing history or the dose log
│   └── features/
│       ├── dashboard/dashboard_page.dart  # emergency doses, favorites, hero, CountUp stats, sparkline, recent, converter
│       ├── calculators/
│       │   ├── calculator_browser_page.dart # search + category chips + grid + favorites
│       │   └── calculator_dialog.dart       # dynamic fields + Calculate → result card + bands/notes
│       ├── paeds/
│       │   ├── paeds_page.dart            # patient + drug/regimen/form + result + compare + resus + tape + interactions + log
│       │   ├── drug_picker.dart           # searchable drug list with category filters
│       │   ├── resus_card.dart            # 9-item resus card + ETT
│       │   ├── resus_tape.dart            # 9-band Broselow tape
│       │   └── interaction_checker.dart   # multi-select interaction checker
│       ├── tools/unit_converter.dart      # 10-pair bedside converter
│       └── history/history_page.dart      # calculations + doses, copy summary, clear
├── android/                               # Gradle 7.6.3, namespace com.clinikit.clinikit_app, no INTERNET permission
├── linux/                                 # CMake/GTK flutter_linux
├── assets/icons/, web/icons/              # app icon sources (not bundled by pubspec.yaml)
├── test/widget_test.dart                  # engines, dose, resus, dialog, formulary, store, shell
├── test/layout_test.dart                  # every screen, result and drug at phone sizes with large text; navigation and search
├── test/clinical_reference_test.dart      # reference values for all 100 calculators, dosing, interactions
├── pubspec.yaml                           # flutter, provider, shared_preferences, hive, fl_chart, go_router…
├── analysis_options.yaml                  # flutter_lints
├── CliniKit.apk                           # prebuilt release APK at repo root
├── worklog.md                             # dated record of every change: what, why, which files, how it was checked
└── README.md                              # ← this file
```

*`assets/` holds only icon files and is not bundled — all clinical data is in-code.*

---

## 🛠️ Tech Stack

| Dependency | Version | Used | Purpose |
|------------|---------|------|---------|
| `flutter` | SDK `>=3.4.4 <4.0.0` | ✅ | Framework, M3, `MaterialApp`, `NavigationBar` |
| `provider` | `^6.1.2` | ✅ | `ChangeNotifierProvider` + `watch`/`read` |
| `shared_preferences` | `^2.2.3` | ✅ | favorites/patient/history/doseLog/theme persistence |
| `hive` + `hive_flutter` | `^2.2.3` / `^1.1.0` | ⚠️ Vestigial | `Hive.initFlutter()` called, no box opened |
| `fl_chart` | `^0.68.0` | ✅ | Dashboard 7-day activity sparkline |
| `go_router` | `^14.6.0` | ⚠️ Reserved | Declared, not used — shell uses `int tab` |
| `intl` | `^0.19.0` | ⚠️ Reserved | Declared, not used |
| `cupertino_icons` | `^1.0.6` | ⚠️ Reserved | Declared, not used |
| `flutter_lints` | `^3.0.0` | ✅ | `analysis_options.yaml` |

Platforms: `android` (Gradle 7.6.3, Kotlin, `com.clinikit.clinikit_app`), `linux` (CMake/GTK).

---

## 🚀 Getting Started

### Prerequisites

- Flutter `3.22.3` — https://docs.flutter.dev/get-started/install
- Dart SDK `>=3.4.4 <4.0.0`
- Android SDK (via `flutter`) for APK; Linux: `cmake`, `gtk3`, `clang`
- JDK 17 for Gradle builds: `org.gradle.java.home` is set in `android/gradle.properties`

```bash
flutter --version
dart --version
```

### Install & Run

```bash
git clone <repo-url>
cd CliniKit

# 1. Fetch deps
flutter pub get

# 2. Analyze
flutter analyze

# 3. Run (choose device)
flutter devices
flutter run                 # default device
flutter run -d linux        # Linux desktop
flutter run -d android      # Android device/emulator

# 4. Hot reload: r   Hot restart: R   Quit: q
```

### Verify

```bash
flutter test                     # 232 tests
flutter analyze
```

---

## 📦 Build & Release

Prebuilt: `CliniKit.apk` at repo root (1.5.4, 22.6 MB, release).

```bash
# Release APK
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# App bundle
flutter build appbundle --release

# Linux
flutter build linux
# → build/linux/x64/release/bundle/

# Clean
flutter clean && flutter pub get
```

### Signing

Release builds need the private signing key, which is **not** in this repository. Copy `key.properties` and `clinikit-release.jks` into `android/` (both are ignored by git). Without them a release build stops with an error; debug builds work as usual.

Every release from 1.5.4 on must use this key, or phones will refuse the update. 1.5.3 and earlier used other keys, so they must be uninstalled before installing 1.5.4. Its SHA-256 fingerprint is:

`6E:97:6A:42:0F:8C:A9:D2:4C:CC:49:C0:BB:79:66:74:E1:F9:2F:81:07:F9:70:3E:B7:E8:CF:99:59:41:C5:9E`

Check an APK with `apksigner verify --print-certs CliniKit.apk`.

Android config: `android/app/build.gradle` `namespace com.clinikit.clinikit_app`, `MainActivity` `FlutterActivity` singleTop, `android:label="CliniKit"`, no `INTERNET` permission.

---

## 📖 Usage Guide

### Dashboard

1. `Paediatric emergency doses` button: opens Peds Dose with the resuscitation card and tape already showing.
2. Favorites card (star calculators to pin); tapping one opens the calculator.
3. Hero panel with live counts (`${calculators.length} calculators … ${drugs.length} paediatric drugs`).
4. CountUp stat cards: Calculators / Drugs / History.
5. 7-day activity sparkline from history buckets + top-category chips.
6. Recent 5 calculations; tapping one opens the calculator, `View all` opens History.
7. Quick actions (`Browse Calculators` / `Peds Dosing`), embedded unit converter, safety disclaimer card.

### Calculators

1. Header with tool count + verified pill.
2. **Search** `TextField` → `normalizeSearchTerm()` against name/description/useCase/abbr/tags/aliases; sort menu (popular / A–Z / category).
3. Horizontal category chips (All + 10 categories with counts); result count + clear.
4. 2-column cards sized to their content: tinted category icon, ★ favorite toggle, POPULAR/abbr pills, name, description, tag chips. Empty state when no match.
5. Tap → bottom-sheet `CalculatorDialog` (sticky header, category icon, use-case box):
   - Dynamic `number` / `select` / `checkbox` fields with min/max validation.
   - **Calculate** → `runCalculator()` → `addHistory()` + result card: severity pill, value + unit, interpretation, formula chip, secondary rows, interpretation bands, clinical notes, follow-up, reference.

### Peds Dose

1. **Patient card:** weight (0.5–120 kg) + age (months) with validation and weight presets. Both fields start blank. `Emergency doses & tube size` below it shows or hides the `ResusCard` (live from weight) and `ResusTape` (tap band to set weight).
2. **Drug card:** tap to open a searchable drug list with category filters, regimen radios (mg/kg or `Fixed X mg` for band doses), formulation radios, indications + cautions boxes.
3. **Calculate dose** → `computeDose()` → `addDoseLog()` + result card; the page scrolls to the dose. A missing or invalid weight or age is explained beside the button. The card shows: READY/REVIEW badge, dose pill, display amount, measuring advice, mg/kg actual, safeguards (`ok`/`warn`/`danger`), warnings, daily total. Actions: compare formulations, copy dose.
4. **Compare sheet:** all formulations recalculated for the weight, `SELECTED` badge, one-tap switch.
5. Embedded `InteractionChecker` (tap-to-select drugs, findings with recommendations), recent dose log with clear.

### History

Opened from the History button in the top bar (or `View all` on the Dashboard). The number on the button counts entries added since History was last opened; opening it clears the number. Shows calculations + paediatric dose logs with timestamps, `Copy summary` (plain text), clear-all with confirm, offline-and-private note.

### Theming

- `ThemeData(useMaterial3: true)` with seeded light/dark `ColorScheme`, tabular numerals on all numbers, 6 px scrollbars, emerald severity + category tint systems (`lib/core/theme.dart`).
- Header theme toggle (light/dark) with animated icon; reduced-motion respected by `CountUp`.

---

## 💾 Data Persistence & Offline-First

| Key | Type | Cap | Codec |
|-----|------|-----|-------|
| `favorites` | `StringList` | — | `setStringList` |
| `patient` | `String` | — | `jsonEncode` |
| `history` | `String` | 50 | `jsonEncode(history.take(50))` |
| `doseLog` | `String` | 50 | `jsonEncode(doseLog.take(50))` |
| `newHistory` / `newDoses` | `int` | 50 | entries added since History was last opened |
| `themeMode` / `searchSort` | `String` | — | plain |

- Restored on launch via `SharedPreferences` + `jsonDecode`; saved on every mutation + `notifyListeners()`.
- `Hive.initFlutter()` is called but **no Hive box is opened** — persistence is exclusively `SharedPreferences`.
- **Offline:** 100% local execution, no `INTERNET` permission, all in-code constants.
- No encryption, no cloud sync — local device only.

---

## 🎨 Theming & UI

- **Seeds:** light `#007A54`, dark `#00BC7C`; scaffolds `#FAFCFA` / `#070F0C`; cards `#FFFFFF` / `#101B16`; radius 10 cards / 8 inputs / 999 chips; tabular numerals everywhere
- **Semantic systems:** 6 severity styles + dark variants, 10 calculator tints (+dark, incl. legacy `pulmonary`), 12 drug tints (+dark), `SeverityChip`, `ChipGroup` (5 variants), `CountUp` (600 ms, reduced-motion aware), `DotGrid`, `NiceScrollWrapper`
- **Primitives:** `Card`, `Chip`/`ChoiceChip`/`ActionChip`/`FilterChip`, `NavigationBar` (3 destinations), `FilledButton`/`OutlinedButton`/`TextButton`, `ListView`/`GridView`, `TextField`/`DropdownButtonFormField`/`CheckboxListTile`/`RadioListTile`, gradient heroes, tinted info/error/notes boxes
- **No custom fonts/assets** beyond Material/Cupertino icons via `uses-material-design: true`

---

## 🧪 Testing

`test/clinical_reference_test.dart` drives every calculator through its real form fields and compares it with hand-worked reference values. It also checks that no form input is ignored, that no dose is rounded up, resuscitation maxima and interaction rules.

The reference values follow the published scoring rules but have **not** been signed off by a clinician.

The bilirubin calculator does not contain the AAP 2022 threshold tables: the user reads both thresholds from the chart and enters them.

`test/layout_test.dart` opens every tab, calculator result and drug at phone sizes (360 px, normal and enlarged text) and fails if anything overflows. It also covers favourites and recents opening their calculator, phone search, the drug shown always being the drug calculated, Calculate dose at real phone heights, the History counter, and clearing history asking first.

`test/widget_test.dart` — 11 tests, all offline:

| Test | What it covers |
|------|----------------|
| 100 calculators smoke | 51 engine cases execute; `calculators.length == 100` |
| engine validation throws | bad input → `CalculationError` |
| dose engine offline | multi-drug dosing + safeguards (age, caps, volumes) |
| resus card compute | 9 items + ETT, invalid weight fails |
| normalizeSearchTerm | subscripts/diacritics |
| AppStore caps | history cap 50, favorites toggle |
| AppShell pumps | shell + theme toggle |
| Dashboard | hero + stats render |
| CalculatorDialog BMI | end-to-end dialog: enter 70/170 → `24.2` + interpretation (severity-safe regression) |
| formulary integrity | 59 unique drugs, every drug has regimens + formulations, category metas unique |
| dose engine reference | gentamicin 100 mg, ceftriaxone 1000 mg, albendazole 400 fixed, montelukast 4, oseltamivir 30 |

Run:

```bash
flutter test                     # all 232
flutter test --verbose
flutter test --coverage          # gen lcov
```

Lints: `analysis_options.yaml` → `flutter analyze` must show 0 errors.

---

## 📚 Calculation References

Selected (full per-calculator reference in `lib/core/data/registry.dart:reference`):

| Calculator | Reference |
|------------|-----------|
| BMI | WHO Expert Consultation, Lancet 2004 |
| BSA | Mosteller, NEJM 1987 |
| IBW/AdjBW | Devine 1974 |
| Fluids | Holliday & Segar, Pediatrics 1957 |
| QTc | Bazett 1920; Fridericia 1920 |
| HEART | Backus et al 2013 |
| GRACE | Granger et al 2003 |
| CHA₂DS₂-VASc | Lip et al 2010 |
| CrCl / eGFR | Cockcroft–Gault 1976; CKD-EPI 2021 |
| MELD-Na | Kim et al 2008 |
| Wells / CURB-65 / Centor | Wells 1997–2001; Lim 2003; McIsaac 1998 |
| NEWS2 / SOFA / qSOFA | RCP; Vincent 1996; Sepsis-3 |
| Burns | Lund & Browder 1944; Baxter (Parkland) 1968 |
| NIHSS / mRS / GCS | Brott 1989; Rankin 1957; Teasdale 1974 |
| APACHE II | Knaus et al 1985 |
| IOM gain | IOM/NRC 2009 |
| RMI | Jacobs et al 1990 |

Each result card shows `formula`, `interpretation`, `bands`, `notes` and `reference`.

---

## 🗺️ Roadmap

- [x] **Theme toggle (light/dark)** — wired with animated icon
- [x] **fl_chart sparkline** — dashboard 7-day activity chart
- [x] **Respiratory / Neuro / OB-GYN / Surgery calculators** — 49 added (100 total)
- [x] **Expanded formulary** — 25 → 59 drugs (antibiotics, anthelmintics, antivirals, supplements…)
- [x] **Fixed-dose band regimens** — `fixedMg` support in dose engine
- [ ] **Clinician review** — sign-off on calculators, doses and resuscitation values; none has been done yet
- [ ] **Check on a real phone** — including fields behind the on-screen keyboard
- [x] **Permanent release signing** — updates install in place from 1.5.4 on
- [ ] **Resus share/print** — copies as text today; file sharing and printing still to do (`share_plus`/`printing`)
- [ ] **History export** — copies as text today; CSV (RFC4180) + structured JSON file export
- [ ] **go_router migration** — deep links (`/calculator/bmi`)
- [ ] **Hive typed boxes** — replace/augment `SharedPreferences`
- [ ] **Localization** (Hindi, etc.) via `intl`
- [ ] **Neonatal formulary + renal dosing UI** from `renalNote`
- [x] **Interaction rules for drug groups** — 41 rules, including drugs added in the 59-drug expansion
- [ ] **Screenshots** — still pending `screenshots/` for store listing

---

## 🕘 Version History

Short summary. [`worklog.md`](worklog.md) has the full record: what changed, in which files, and how it was checked.

| Version | Date | Main changes | Status |
|---------|------|--------------|--------|
| 1.5.4 (+9) | 2026-12-23 | Includes the 1.5.3 fix; History only in the top bar, counting new entries; new permanent signing key | Published for clinician review only |
| 1.5.3 (+8) | 2026-12-23 | Calculate dose always responds on phones | Built, never published |
| 1.5.2 (+7) | 2026-12-23 | First permanent signing key; no app changes | Replaced by 1.5.4 |
| 1.5.1 (+6) | 2026-12-23 | Dose always matches the drug shown; weight and age start blank; easier to use on phones | Replaced |
| 1.5.0 (+5) | 2026-12-22 | About 30 calculators corrected; safer dosing, resuscitation limits and interaction rules; reference tests | Replaced |
| 1.4.0 (+4) and earlier | 2026-09 | 100 calculators, 59 drugs, dark mode | **Do not use:** known calculator and dosing errors |

---

## 🤝 Contributing

```bash
# Fork & branch
git clone <fork-url> && cd CliniKit
git checkout -b feat/my-change

# Deps + checks
flutter pub get
flutter analyze          # must show 0 errors
flutter test             # must show all passing

# Commit — conventional commits
git commit -m "feat(calculators): add FEUrea calculator"
git push origin feat/my-change
# Open PR — include calculator reference + test
```

- Style: Material 3, `CalculationError` for validation, `Band`/`CalcOutput` for results; tabular numerals on numbers
- Adding a calculator: 1) `CalculatorMeta` in `registry.dart`, 2) engine in `engine.dart`, 3) reference case in `clinical_reference_test.dart` (required for every calculator), 4) update README tables
- Every change: add a dated entry to the end of `worklog.md` (what, why, files, checks) and update this README if it describes what changed
- Adding a drug: 1) append `Drug` in `drugs.dart` (unique id), 2) verify `computeDose` clamps/caps, 3) add integrity coverage if new category

---

## ⚠️ Medical Disclaimer

- **CDS only.** CliniKit is a clinical decision support tool. All outputs are informational and must be verified against local formularies, guidelines and protocols. Verify critical doses and resuscitation values with a second checker.
- **Not a substitute** for professional judgment, laboratory confirmation, or senior review. The paediatric dosing engine flags safeguards but cannot detect all interactions, allergies, or comorbidities.
- **No warranty.** Formulas are implemented from cited references; local practice varies. The authors and contributors accept no liability for clinical decisions made using this software.
- Persistent banner in-app + dashboard disclaimer card.

---

## 📄 License

```
MIT License — Copyright (c) 2026 CliniKit contributors
```

> Until a `LICENSE` file is added to the repo root, all rights reserved to the repository owner.

---

## 🔗 Resources

- Flutter docs: https://docs.flutter.dev
- Dart: https://dart.dev
- Provider: https://pub.dev/packages/provider
- SharedPreferences: https://pub.dev/packages/shared_preferences
- fl_chart: https://pub.dev/packages/fl_chart

---

<p align="center">
  <b>CliniKit</b> — 100 calculators · 59 drugs · 41 interaction rules · 9-band tape · 100% offline<br/>
  <code>lib/main.dart</code> → <code>AppStore.load()</code> → <code>AppShell</code> → point-of-care answers
</p>
