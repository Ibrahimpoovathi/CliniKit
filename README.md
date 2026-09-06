# CliniKit — The Clinician's Toolkit

> **Offline Clinical Calculators & Paediatric Dosing** — Fast, reliable answers at the point of care. No network required.

[![Flutter](https://img.shields.io/badge/Flutter-3.4.4%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart SDK](https://img.shields.io/badge/Dart-%5E3.4.4-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Version](https://img.shields.io/badge/version-1.0.0%2B1-emerald?label=CliniKit)](pubspec.yaml)
[![Offline](https://img.shields.io/badge/offline-100%25-success?logo=offline)](lib/core/logic/engine.dart)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Linux-lightgrey)](android/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

> ⚠️ **Clinical Decision Support Only** — `lib/app_shell.dart:19` — _"Clinical decision support only — verify against local protocols."_ This app does not replace clinical judgment.

---

## Table of Contents

- [Overview](#overview)
- [Features](#-features)
- [Clinical Calculators — 51 across 7 Categories](#-clinical-calculators--51-across-7-categories)
- [Paediatric Dosing — 13 Drugs](#-paediatric-dosing--13-drugs)
- [Resuscitation Card](#-resuscitation-card)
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
- [Contributing](#-contributing)
- [Medical Disclaimer](#-medical-disclaimer)
- [License](#-license)

---

## Overview

**CliniKit** (`clinikit_app` `1.0.0+1` in `pubspec.yaml:1-4`) is a Flutter offline-first toolkit for clinicians, ported from a TypeScript clinical engine (`src/lib/clinical/engine.ts`) to Dart.

- **51 calculators** declared in `lib/core/data/registry.dart:15` and executed by `runCalculator()` in `lib/core/logic/engine.dart:59`
- **13 paediatric drugs** in `lib/core/data/drugs.dart:15` with weight/age-aware dosing via `computeDose()` in `lib/core/logic/dose_engine.dart:29`
- **9-item resuscitation cheat card** + ETT sizing via `computeResus()` in `lib/core/logic/dose_engine.dart:82`
- **100% offline** — all formulas, drug tables and thresholds are in-code Dart constants; no API, no sync
- **3-tab shell** (`lib/app_shell.dart:6-22`): Dashboard · Calculators · Peds Dose, with persistent disclaimer bottom sheet

Description from `pubspec.yaml:2`:

```
CliniKit - Offline Clinical Calculators & Paediatric Dosing
```

Tagline in UI — `lib/app_shell.dart:12`:

```
CliniKit — The Clinician's Toolkit
```

---

## ✨ Features

| Area | Detail | Source |
|------|--------|--------|
| **Calculators** | 51 searchable, category-grouped, `popular` flagged, with bands/interpretation/formula | `lib/core/data/registry.dart`, `lib/core/logic/engine.dart` |
| **Search** | Normalized diacritic/subscript/dash-tolerant search across name/description/useCase/tags/aliases | `lib/core/utils/calc_helpers.dart:normalizeSearchTerm` |
| **Paeds Dosing** | Weight (0.5–120 kg) + ageMonths, regimen/formulation picker, volume/tablet math, safeguards | `lib/core/logic/dose_engine.dart:29` |
| **Resus Card** | Weight-based arrest/anaphylaxis/defib/fluid/antiarrhythmic dosing + ETT for age | `lib/core/logic/dose_engine.dart:82`, `lib/features/paeds/resus_card.dart` |
| **Compare** | _Compare all formulations_ bottom sheet that re-runs `computeDose` per formulation | `lib/features/paeds/paeds_page.dart` |
| **Dashboard** | Gradient header, stat cards (calculators/drugs/history), favorites chips, recent history | `lib/features/dashboard/dashboard_page.dart` |
| **History** | Last 50 calculations + 50 dose logs, favorites set | `lib/core/store/app_store.dart:8-35` |
| **Offline** | No network permission in `android/app/src/main/AndroidManifest.xml` | `android/` |
| **Theming** | Material 3 emerald seed `0xFF059669`, light `#FAFAF9` + dark variant | `lib/core/theme.dart:2-3` |

---

## 📊 Clinical Calculators — 51 across 7 Categories

Registry: `lib/core/data/registry.dart:3-11` — 7 `CategoryMeta`; each `CalculatorMeta` (`lib/core/models/types.dart:39`) defines `id`, `name`, `abbr`, `description`, `useCase`, `tags`, `searchAliases`, `fields` (`number`/`select`/`checkbox`), `outputLabel`/`outputUnit`, `reference`, `popular`.

Engine: `lib/core/logic/engine.dart:63` — `engines: Map<String, CalcOutput Function(Map)>` dispatched by `runCalculator(id, inputs)` with `CalculationError` on bad input.

### General & Bedside Essentials — 10

| # | ID | Name | Output | Formula / Engine | Popular |
|---|----|------|--------|------------------|---------|
| 1 | `bmi` | Body Mass Index (BMI) | kg/m² | `weight/(height_m)^2` + WHO bands | ✅ |
| 2 | `map` | Mean Arterial Pressure | mmHg | `DBP + (SBP-DBP)/3` + perfusion tiers | ✅ |
| 3 | `bsa` | Body Surface Area (Mosteller) | m² | `sqrt(h*w/3600)` + Du Bois/Haycock cross-check | ✅ |
| 4 | `ibw` | Ideal Body Weight (Devine) | kg | `base(45.5F/50M)+2.3*in_over_5ft` + %IBW | ✅ |
| 5 | `abw` | Adjusted Body Weight | kg | `IBW+0.4*(actual-IBW)` if `actual>IBW` | — |
| 6 | `weightdose` | Weight-Based Dosing | mg | `w * mg/kg` + cap + `*perDay` | ✅ |
| 7 | `ebv` | Estimated Blood Volume | mL | `w * factor` 70M/65F/75child/80infant/85neonate/100preterm + ATLS tiers | — |
| 8 | `abl` | Allowable Blood Loss | mL | `EBV*(Hct0-HctMin)/Hct0` + Bourke `/meanHct` + 3:1 crystalloid | — |
| 9 | `pedsfluids` | Maintenance Fluids (4-2-1 Rule) | mL/hr | `≤10:4*w, ≤20:40+2*(w-10), >20:60+(w-20)` | ✅ |
|10| `holliday` | Paediatric Maintenance (Holliday–Segar) | mL/day | `100*10+50*next10+20*rest` mL/day + electrolyte composition | — |

### Cardiology — 10

| # | ID | Name | Output | Reference | Popular |
|---|----|------|--------|-----------|---------|
|11| `qtc` | Corrected QT (QTc) | ms | Bazett `QT/sqrt(RR)` + Fridericia `QT/RR^1/3` | — |
|12| `heart` | HEART Score | 0-10 | History+ECG+Age+Risk+Trop each 0-2 | ✅ |
|13| `timi` | TIMI Risk (UA/NSTEMI) | 0-7 | 7 binary criteria | — |
|14| `grace` | GRACE ACS Risk | score→% | `agePts+hrPts+sbpPts+crPts+Killip+arrest39+stdev28+enzymes14` + interpolation `graceMort` table | ✅ |
|15| `cha2ds2vasc` | CHA₂DS₂-VASc | 0-9 | CHF+HTN+Stroke2+Age +Sex+VASc+DM | ✅ |
|16| `hasbled` | HAS-BLED | 0-9 | 9×1pt | — |
|17| `orbit` | ORBIT Bleeding | 0-7 | O1+R2+B2+I1+T1 | — |
|18| `ascvd` | ASCVD PCE 10y | % | Goff 2014 Pooled Cohort `1 - S10^exp(sum-mean)` race/sex coeffs | ✅ |
|19| `framingham` | Framingham 10y CVD | % | PCE *1.3 (D’Agostino broader endpoint) | — |
|20| `killip` | Killip Classification | I-IV →6/17/38/81% | Killip & Kimball 1967 | — |

### Renal, Electrolytes & Acid–Base — 11

| # | ID | Name | Output | Formula |
|---|----|------|--------|---------|
|21| `crcl` | Creatinine Clearance (Cockcroft-Gault) | mL/min | `[(140-age)*w*(0.85F)]/(72*Scr)` |
|22| `egfr` | eGFR (CKD-EPI 2021) | mL/min/1.73m² | `142*min(Scr/k,1)^a*max(Scr/k,1)^-1.2*0.9938^age*1.012F` race-free |
|23| `fena` | Fractional Excretion Na | % | `(UNa*PCr)/(PNa*UCr)*100` |
|24| `corrna` | Corrected Sodium | mEq/L | `Na+1.6*(glu-100)/100` (+2.4 if >400) |
|25| `freewater` | Free Water Deficit | L | `TBW*(Na/target-1)` TBW 0.6M/0.5F |
|26| `corrca` | Corrected Calcium | mg/dL | `Ca+0.8*(4-alb)` |
|27| `agap` | Anion Gap | mEq/L | `Na-(Cl+HCO3)` + `+2.5*(4-alb)` |
|28| `winters` | Winter's Formula | mmHg | `1.5*HCO3+8 ±2` |
|29| `deltaratio` | Delta Ratio | ratio | `(AG-12)/(24-HCO3)` |
|30| `osmolality` | Serum Osmolality (Calc) | mOsm/kg | `2*Na+glu/18+BUN/2.8` |
|31| `osmolargap` | Osmolar Gap | mOsm/kg | `measured-(2*Na+glu/18+BUN/2.8+ethanol/3.7)` |

### Pulmonary & ID — 4

| # | ID | Name | Output | Scoring |
|---|----|------|--------|---------|
|32| `wellsdvt` | Wells DVT | score | 10 items + alt-2 → Low≤0 Mod1-2 High≥3 |
|33| `wellspe` | Wells PE | score | 7 items 1-3pts → <2 low 2-6 mod >6 high |
|34| `curb65` | CURB-65 | 0-5 | Confusion+Urea>7+RR≥30+BP low+Age≥65 |
|35| `centor` | Centor/McIsaac | 0-5 | Fever+nodes+tonsils+nocough+age 3-14+1 ≥45-1 |

### GI & Hepatology — 2

| # | ID | Name | Output | Formula |
|---|----|------|--------|---------|
|36| `meldna` | MELD-Na | score | `MELD=(0.957lnCr+0.378lnBili+1.12lnINR+0.643)*10` + `MELD+1.32*(137-Na)-0.033*MELD*(137-Na)` |
|37| `alvarado` | Alvarado Score | 0-10 | Migration1+Anorexia1+Nausea1+Tenderness2+Rebound1+Fever1+Leuko2+Shift1 |

### Emergency & Critical Care — 11

| # | ID | Name | Output | Notes |
|---|----|------|--------|-------|
|38| `gcs` | Glasgow Coma Scale | 3-15 | E1-4+V1-5+M1-6 | 
|39| `news2` | NEWS2 | 0-* | RR+SpO2+O2+Temp+SBP+HR+ACVPU |
|40| `qsofa` | qSOFA | 0-3 | RR≥22+SBP≤100+altered |
|41| `sofa` | SOFA | 0-24 | PF+PLT+Bili+Cardio+GCS+Creat 0-4 each |
|42| `sirs` | SIRS Criteria | 0-4 | Temp+HR+RR/WBC criteria |
|43| `shockindex` | Shock Index | ratio | `HR/SBP` |
|44| `rts` | Revised Trauma Score | 0-7.84 | `0.9368*GCScode+0.7326*SBPcode+0.2908*RRcode` |
|45| `parkland` | Parkland Burn Fluid | mL | `4*mL*kg*%TBSA` half first 8h |
|46| `tbsanines` | TBSA Rule of Nines | % | head9+arms9+trunks18+legs18+perineum1 |
|47| `lundbrowder` | Lund & Browder Chart | % | Age-interpolated `lbCoeffs(age)` lerp `lbAnchors:0,1,5,10,15,20` |
|48| `drip` | IV Infusion & Drip Rate | gtt/min+mL/hr | `gtt/min=(vol*dropFactor)/(hrs*60)` |

### Paediatrics — 3

| # | ID | Name | Output | Formula |
|---|----|------|--------|---------|
|49| `pedsweight` | Paediatric Weight Estimation | kg | `<1y (m+9)/2`, `1-12y 2*age+8`, `>12y 3*age+7` |
|50| `apgar` | APGAR Score | 0-10 | Appearance+Pulse+Grimace+Activity+Respiration |
|51| `pedsett` | Paediatric ETT Size & Depth | mm/cm | `cuffed age/4+3.5`, `uncuffed age/4+4`, `depth age/2+12`; <1y 3.0/3.5 |

> All names/descriptions/references taken verbatim from `lib/core/data/registry.dart`. Engines in `lib/core/logic/engine.dart:63-~600` plus shared helpers `lbAnchors`, `burnBands`, `grace*`, `RiskCoefs/pceCoefs`, `pceRisk`.

---

## 💊 Paediatric Dosing — 13 Drugs

Formulary: `lib/core/data/drugs.dart:15` — each `Drug` (`lib/core/models/types.dart:95`) carries `DrugDosing{minMgPerKgDose, maxMgPerKgDose, regimens, maxSingleMg, maxDailyMg, maxDailyMgPerKg, minAgeMonths, renalNote}` + `List<DrugFormulation{kind, route, strengthMg, concentrationMgPerMl, device, stepMl, minAgeMonths}}` + `indications/cautions/brandExamples`.

Engine: `lib/core/logic/dose_engine.dart:29` — `computeDose({drugId, formulationId, regimenId, weightKg, ageMonths, mgPerKg})`.

| # | Drug ID | Generic Name | Class | Category | Regimens (mg/kg) | Max Single / Daily | Forms | Min Age |
|---|---------|--------------|-------|----------|------------------|--------------------|-------|---------|
| 1 | `paracetamol` | Paracetamol (Acetaminophen) | Analgesic/antipyretic | Analgesic | `15 q6h ×4`, `15 q4-6h PRN` (10-15) | 1000 mg / 4000 mg (60/kg) | syrup120 24mg/mL, susp250 50mg/mL, drops100 100mg/mL, IV10 10mg/mL, tab500 | — |
| 2 | `ibuprofen` | Ibuprofen | NSAID | Analgesic | `10 q8h ×3`, `7.5 q6-8h PRN` (5-10) | 400 / 2400 (30/kg) | susp100 20mg/mL, susp200 40mg/mL, tab200 | 3 mo |
| 3 | `amoxicillin` | Amoxicillin | Aminopenicillin | Antibiotic | `15 TID (=45/d)`, `40 BID (=80/d)` (15-45) | 1000 / 3000 (90/kg) | susp125 25mg/mL, susp250 50mg/mL, cap250, cap500 | — |
| 4 | `azithromycin` | Azithromycin | Macrolide | Antibiotic | `10 OD×3`, `10×2→5×3` (5-12) | 500 / 500 (12/kg) | susp200 40mg/mL, tab250 | — |
| 5 | `cephalexin` | Cephalexin | 1st-gen ceph | Antibiotic | `15 BID`, `12.5 TDS` (12.5-25) | 500 / 2000 (50/kg) | susp125 25mg/mL, susp250 50mg/mL, cap500 | — |
| 6 | `cefixime` | Cefixime | 3rd-gen oral ceph | Antibiotic | `8 OD`, `4 BD` (4-8) | 200 / 400 (8/kg) | susp100 20mg/mL, tab100, tab200 | 6 mo |
| 7 | `ondansetron` | Ondansetron | 5-HT₃ antiemetic | Antiemetic | `0.15 PRN max3/d` (0.1-0.15) | 8 / 24 (0.45/kg) | sol4 0.8mg/mL, tab4, IV2 2mg/mL | 4 mo |
| 8 | `salbutamol-oral` | Salbutamol (oral) | β₂-agonist | Respiratory | `0.1 TDS` (0.1-0.15) | 4 / 12 (0.45/kg) | syrup2 0.4mg/mL | 6 mo |
| 9 | `prednisolone` | Prednisolone | Corticosteroid | Steroid | `1.5 OD asthma`, `2 OD nephrotic` (1-2) | 60 / 60 (2/kg) | sol15 3mg/mL, sol5 1mg/mL, tab5 | — |
|10| `dexamethasone` | Dexamethasone | Corticosteroid | Steroid | `0.6 once croup`, `0.15 mild` (0.15-0.6) | 12 / 16 (0.6/kg) | syr0.5 0.1mg/mL, IV4 4mg/mL | — |
|11| `cetirizine` | Cetirizine | 2nd-gen antihistamine | Antihistamine | `0.25 OD` (0.2-0.25) | 10 / 10 (0.25/kg) | syrup5 1mg/mL, drops 10mg/mL, tab10 | 6 mo |
|12| `domperidone` | Domperidone | Dopamine antagonist | GI | `0.25 TDS before food` (0.2-0.25) | 10 / 30 (0.75/kg) | susp5 1mg/mL | — |
|13| `adrenaline-im` | Adrenaline IM | Sympathomimetic (anaphylaxis) | Emergency | `0.01 IM q5-15m PRN` (0.008-0.01) | 0.5 / 2 (0.03/kg) | IM1 1mg/mL (1:1000) — auto 0.15/0.3 mg | — |

### Dose Engine Safeguards — `lib/core/logic/dose_engine.dart:29-80`

- **Weight gate** 0.5–120 kg; **age gate** `minAgeMonths` + formulation age; neonatal `<1mo` warning
- **Weight–age mismatch** vs expected `(m+9)/2` (<12mo) or `2*y+8` — warns if `<0.5×` or `>1.8×` expected → `warn: Weight–age mismatch`
- **mg/kg clamp** to `[min,max]` with warning; **max single cap** (`maxSingleMg`); **daily cap** min(`maxDailyMg`, `maxDailyMgPerKg*w`)
- **Liquid:** `volumeMl = doseMg/conc` rounded *down* to `stepMl` (floor if rounding exceeds), floor to `stepMl`, device advice (`1/5/10/20 mL oral syringe` per volume), flags `≤0.2 mL` dangerously small, `≥15 mL` large
- **Solid:** `tablets = doseMg/strength` quantized to `0.5` tablet (floor if over), `measuringAdvice` + fraction warnings
- Returns `DoseResult{ok, drug, formulation, regimen, computed{displayAmount, doseMg, dailyMg, mgPerKgActual, ...}, safeguards[level:ok/warn/danger], warnings, measuringAdvice}` — `lib/core/models/types.dart:104`

---

## 🚨 Resuscitation Card

`computeResus({weightKg, ageYears})` — `lib/core/logic/dose_engine.dart:82-103` + UI `lib/features/paeds/resus_card.dart`

**Triggered:** Embedded in `PaedsPage` below dosing result (`lib/features/paeds/paeds_page.dart`) — `ResusCard(weightKg, ageYears=age/12)`.

| Item | Detail | Dose | Notes |
|------|--------|------|-------|
| Adrenaline IV/IO — arrest | 0.01 mg/kg q3–5 min | `0.01*w` mg, cap 1 mg → `mL 1:10 000` | `capped` flag |
| Adrenaline IM — anaphylaxis | 0.01 mg/kg IM | cap 0.5 mg → `mL 1:1000` | anterolateral thigh |
| Defibrillation | 2 J/kg → 4 J/kg | `ceil(2*w) J` → `ceil(4*w) J` | |
| Fluid bolus | 20 mL/kg | `20*w mL` | |
| Amiodarone | 5 mg/kg max 300 | cap 300 | slow |
| Lidocaine | 1 mg/kg max 100 | cap 100 | IV/IO |
| Atropine | 0.02 mg/kg min0.1 max0.5 | `max(0.1,min(0.02*w,0.5))` | `0.1 mg/mL` |
| Dextrose 10% | 5 mL/kg | `5*w mL` | |
| Lorazepam | 0.1 mg/kg max 4 | cap 4 | over 2 min |

**ETT sizing** (`ageYears`):
- `2–18y`: cuffed `age/4+3.5`, uncuffed `age/4+4`, depth `age/2+12 cm`, suction `2*cuffed-2 Fr` (rounded to 0.5)
- `<2y`: cuffed `2.5–3.0 mm`, uncuffed `3.0–3.5 mm`
- Warnings: `<3 kg neonatal`, `>50 kg adult`

UI: `Colors.red.shade50` card with `Icons.sos` header `Resuscitation — X kg` (`lib/features/paeds/resus_card.dart:17`), value-capped indicators, `Print card` stub `onPressed:(){}`.

---

## 📸 Screenshots

> _No image assets are bundled (`pubspec.yaml:26-27` declares only `uses-material-design: true`). Add to `screenshots/` and reference here._

| Dashboard | Calculators | Peds Dose | Resus Card |
|-----------|-------------|-----------|------------|
| `lib/features/dashboard/dashboard_page.dart` | `lib/features/calculators/calculator_browser_page.dart` | `lib/features/paeds/paeds_page.dart` | `lib/features/paeds/resus_card.dart` |
| Gradient header + stats + favorites + recent | Search + category `ChoiceChip` + `GridView 2-col` + favorite ★ | Weight/age + drug/regimen/form + result + compare sheet | Red card + 9 items + ETT |

Placeholder paths: `screenshots/dashboard.png`, `screenshots/calculators.png`, `screenshots/paeds.png`, `screenshots/resus.png`.

---

## 🏗️ Architecture

```
MaterialApp (lib/main.dart:18)
 └─ ChangeNotifierProvider<AppStore> (provider 6.1.2)
     └─ AppShell StatefulWidget (lib/app_shell.dart:6)  tab=0..2
         ├─ AppBar: logo+title+subtitle + brightness snackbar
         ├─ Body: pages[tab]
         │   ├─ [0] DashboardPage(onNavigate) (lib/features/dashboard/dashboard_page.dart)
         │   ├─ [1] CalculatorBrowserPage   (lib/features/calculators/calculator_browser_page.dart)
         │   │     └─ showModalBottomSheet → CalculatorDialog (lib/features/calculators/calculator_dialog.dart)
         │   │           └─ runCalculator() → CalcOutput → addHistory()
         │   └─ [2] PaedsPage               (lib/features/paeds/paeds_page.dart)
         │         ├─ computeDose() → DoseResult → addDoseLog() + compare sheet
         │         └─ ResusCard → computeResus() (lib/features/paeds/resus_card.dart)
         ├─ NavigationBar (M3) 3 destinations (lib/app_shell.dart:14)
         └─ bottomSheet disclaimer (lib/app_shell.dart:19)
```

**Navigation:** `go_router 14.6.0` is in `pubspec.yaml:19` but **not used** — `lib/main.dart:18` uses vanilla `MaterialApp(home: AppShell)`. All navigation is local `setState(tab)` + `showModalBottomSheet`/`DraggableScrollableSheet 0.92`.

**State:** Single `AppStore extends ChangeNotifier` (`lib/core/store/app_store.dart:5`) — `favorites/history/doseLog/patient` + `SharedPreferences` + `notifyListeners()` consumed via `context.watch<AppStore>()`/`read<AppStore>()`.

**Logic isolation:** UI ↔ `core/models/types.dart` ↔ `core/logic/{engine,dose_engine}.dart` ↔ `core/data/{registry,drugs}.dart` ↔ `core/utils/calc_helpers.dart` (`numVal/optNum/strVal/boolVal`, `r1/r2`, `band()`, `normalizeSearchTerm`).

---

## 📁 Project Structure

```
CliniKit_App/
├── lib/
│   ├── main.dart                          # Hive.initFlutter() + AppStore.load() + Provider root
│   ├── app_shell.dart                     # 3-tab NavigationBar shell + disclaimer
│   ├── core/
│   │   ├── theme.dart                     # lightTheme/darkTheme M3 seed 0xFF059669
│   │   ├── models/types.dart              # Severity, CalculatorCategoryId, CalculatorMeta, Band, CalcOutput, Drug*, DoseResult, Resus*
│   │   ├── utils/calc_helpers.dart        # CalculationError, numVal, r1/r2, clamp, band, normalizeSearchTerm
│   │   ├── data/
│   │   │   ├── registry.dart              # 51 CalculatorMeta + 7 CategoryMeta (GENERATED)
│   │   │   └── drugs.dart                 # 13 Drug + 8 DrugCategoryMeta (GENERATED)
│   │   ├── logic/
│   │   │   ├── engine.dart                # runCalculator + 51 engines + lbCoeffs/burnBands/grace/pce helpers
│   │   │   └── dose_engine.dart           # computeDose + computeResus
│   │   └── store/app_store.dart           # AppStore ChangeNotifier + SharedPreferences (favorites/history/doseLog cap 50)
│   └── features/
│       ├── dashboard/dashboard_page.dart  # gradient header, _StatCard, favorites ActionChip, history ListView
│       ├── calculators/
│       │   ├── calculator_browser_page.dart # search TextField + ChoiceChip row + GridView cards +★
│       │   └── calculator_dialog.dart       # dynamic fields + Calculate → CalcOutput card + bands/notes
│       └── paeds/
│           ├── paeds_page.dart            # weight/age + drug/regimen/form + result + compare sheet + ResusCard
│           └── resus_card.dart            # 9-item red card + ETT sizing
├── android/                               # Gradle 7.6.3/8.7, namespace com.clinikit.clinikit_app, MainActivity.kt
├── linux/                                 # CMake/GTK flutter_linux
├── test/widget_test.dart                  # 51 smoke + dose + AppShell widget test
├── pubspec.yaml                           # flutter, provider, shared_preferences, hive*, intl, fl_chart*, go_router*
├── analysis_options.yaml                  # flutter_lints/flutter.yaml
├── .metadata                              # project_type: app, platforms android/linux
├── CliniKit.apk                           # prebuilt APK at repo root
└── README.md                              # ← this file (replaced 16-line boilerplate)
```

*No `assets/` folder — all data in-code.*

---

## 🛠️ Tech Stack

| Dependency | Version | Used | Purpose | File |
|------------|---------|------|---------|------|
| `flutter` | SDK `>=3.4.4 <4.0.0` | ✅ | Framework, M3, `MaterialApp`, `NavigationBar` | `pubspec.yaml:6` |
| `provider` | `^6.1.2` | ✅ | `ChangeNotifierProvider.value` + `watch/read` | `lib/main.dart:2`, `lib/core/store/app_store.dart:1` |
| `shared_preferences` | `^2.2.3` | ✅ | `favorites`/`patient`/`history`/`doseLog` persistence | `lib/core/store/app_store.dart:2` |
| `hive` + `hive_flutter` | `^2.2.3` / `^1.1.0` | ⚠️ Vestigial | `Hive.initFlutter()` called in `lib/main.dart:10` but no box opened | `pubspec.yaml:15-16` |
| `intl` | `^0.19.0` | ✅ | Date/number formatting (declared) | `pubspec.yaml:17` |
| `fl_chart` | `^0.68.0` | ⚠️ Reserved | Declared, zero imports — future growth/trend charts | `pubspec.yaml:18` |
| `go_router` | `^14.6.0` | ⚠️ Reserved | Declared, not used — shell uses `int tab` | `pubspec.yaml:19` |
| `cupertino_icons` | `^1.0.6` | ✅ | iOS icons | `pubspec.yaml:12` |
| `flutter_lints` | `^3.0.0` | ✅ | `analysis_options.yaml:1` includes `package:flutter_lints/flutter.yaml` | `pubspec.yaml:23` |

Platforms: `android` (Gradle 7.6.3/8.7, Kotlin, `com.clinikit.clinikit_app`), `linux` (CMake/GTK), `root` per `.metadata`.

---

## 🚀 Getting Started

### Prerequisites

- Flutter stable `>=3.4.4` (`b0850bee` per `.metadata`) — https://docs.flutter.dev/get-started/install
- Dart SDK `>=3.4.4 <4.0.0` (`pubspec.yaml:7`)
- Android SDK + NDK (via `flutter`) for APK; Linux: `cmake`, `gtk3`, `clang`

```bash
flutter --version
dart --version
```

### Install & Run

```bash
git clone <repo-url>
cd CliniKit_App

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
flutter test               # runs test/widget_test.dart (3 tests)
flutter analyze --fatal-infos
```

---

## 📦 Build & Release

Prebuilt: `CliniKit.apk` at repo root (no extra config).

```bash
# Debug APK
flutter build apk --debug
# → build/app/outputs/flutter-apk/app-debug.apk

# Release APK (signing via android/app/build.gradle debugSigningConfig unless configured)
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

Android config: `android/app/build.gradle` `namespace com.clinikit.clinikit_app`, `compileSdk`/`ndk` from Flutter, Java 1.8, `MainActivity` `FlutterActivity` singleTop `android:windowSoftInputMode="adjustResize"`.

---

## 📖 Usage Guide

### Dashboard — `lib/features/dashboard/dashboard_page.dart`

1. Gradient header shows `Fast, reliable answers at the point of care` + live counts `${calculators.length} calculators across ${categories.length} sections, plus ${drugs.length} drugs — 100% offline.`
2. `_StatCard` row: Calculators / Drugs / History counts from `watch<AppStore>()`.
3. Favorites card: `ActionChip`s from `favorites={'bmi','cha2ds2vasc','crcl','pedsfluids','corrna'}` defaults (`lib/core/store/app_store.dart:6`).
4. Recent 5 history entries with `Clear history` → `clearHistory()`.
5. CTA buttons `Open calculators` / `Paediatric dosing` → `onNavigate(1|2)` to `AppShell`.
6. Disclaimer card with `Icons.shield`.

### Calculators — `lib/features/calculators/calculator_browser_page.dart` + `calculator_dialog.dart`

1. Header `Clinical calculators` + count.
2. **Search** `TextField` → `normalizeSearchTerm()` (`lib/core/utils/calc_helpers.dart`) against `name/description/useCase/abbr/tags/searchAliases`.
3. Horizontal `ChoiceChip` row for 7 categories — `selectedCat` filter; sorting favorites first then `popular`.
4. `GridView.builder` 2 columns, `aspect 1.35`, card: `primaryContainer` icon, ★ favorite toggle `toggleFavorite(id)`, name/description, 2 tag chips.
5. Tap → `showModalBottomSheet → DraggableScrollableSheet 0.92` → `CalculatorDialog`:
   - Seeds `values` with first select option / `false` for checkbox (`initState`).
   - Maps `fields` → `TextFormField`/`DropdownButtonFormField`/`CheckboxListTile`.
   - **Calculate** → `runCalculator(calc.id, inputs)` coerces number `String→double.tryParse`, `validateAgainstFields`, throws `CalculationError` → red error container; on success `addHistory({calculatorId,calculatorName,category,primaryValue,primaryUnit,createdAt})` + result card.
   - Result card `primaryContainer`: `primary value+unit`, `interpretation`, `formula Chip`, `secondary` rows, `bands` (active highlighted primary), amber `notes`, `reference`, `followUp`.

### Peds Dose — `lib/features/paeds/paeds_page.dart`

1. **Patient card:** `weightCtrl=16kg`, `ageCtrl=48mo` + category `ChoiceChip`s (display filter).
2. **Drug card:** `DropdownButton<Drug>`, RadioList regimen `(mgPerKg • perDay)`, RadioList formulation `(route • strength • device/liquid)` — uses `getDrug()`/`getFormulation()` helpers (`lib/core/data/drugs.dart:31`).
3. **Calculate** → `computeDose(drugId, formulationId, regimenId, weightKg, ageMonths, mgPerKg)` → `addDoseLog()` + result card (primaryContainer): drug name, `doseMg` badge + `displayAmount`, `safeguards` Chips colored by `level` (`ok` green / `warn` amber / `danger` red), amber warnings, daily dose line.
4. **Compare all formulations** → bottom sheet iterates `drug.formulations`, calls `computeDose` per formulation, `Use this` button selects.
5. Embedded `ResusCard(weightKg, ageYears=age/12)` — see above.
6. Recent doses 5 from `doseLog`.

### Theming

- `ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:Color(0xFF059669)))` (`lib/core/theme.dart:2-3`), `scaffoldBackgroundColor #FAFAF9`.
- `AppBar` brightness button (`lib/app_shell.dart:12`) currently shows `SnackBar` `Light/Dark mode` placeholder — no actual toggle logic wired.

---

## 💾 Data Persistence & Offline-First

| Key | Type | Cap | Codec | Source |
|-----|------|-----|-------|--------|
| `favorites` | `StringList` | — | `setStringList` | `lib/core/store/app_store.dart:25` |
| `patient` | `String` | — | `jsonEncode(patient)` | `:26` |
| `history` | `String` | 50 | `jsonEncode(history.take(50))` | `:27` |
| `doseLog` | `String` | 50 | `jsonEncode(doseLog.take(50))` | `:28` |

- `load()` on `main() async { await store.load(); }` (`lib/main.dart:8-13`) restores via `SharedPreferences.getInstance()` + `jsonDecode` (`:11-22`).
- `_save()` after every `toggleFavorite/setPatient/addHistory/addDoseLog/clearHistory` + `notifyListeners()`.
- `Hive.initFlutter()` is called but **no Hive box is opened** — persistence is exclusively `SharedPreferences`.
- **Offline:** 100% local execution, no `INTERNET` permission, all in-code constants — stated in dashboard `100% offline`.
- No encryption, no cloud sync — local device only.

---

## 🎨 Theming & UI

- **Seed:** `Color(0xFF059669)` emerald/teal, auto dark variant `ColorScheme.fromSeed(brightness:dark)` (`lib/core/theme.dart:3`)
- **Light scaffold:** `#FAFAF9` warm stone
- **Primitives:** `Card`, `Chip`/`ChoiceChip`/`ActionChip`, `NavigationBar`, `FilledButton`/`OutlinedButton`, `ListTile`, `GridView`, `TextField`/`DropdownButtonFormField`/`CheckboxListTile`/`RadioListTile`, `Container` gradients, amber/red warning containers, amber ★ favorite
- **No custom fonts/assets** beyond `MaterialIcons-Regular.otf` + `CupertinoIcons.ttf` via `uses-material-design: true`

---

## 🧪 Testing

`test/widget_test.dart:9-32` — 3 tests, all offline (no mocking needed):

```dart
test('51 calculators smoke offline', () {
  // bmi/map/gcs/crcl via runCalculator() → expect primary['value'] != null
});
test('dose engine offline', () {
  // paracetamol 16kg/48mo syrup120 q6h → expect ok && doseMg>0
});
testWidgets('AppShell pumps offline', (t) async {
  // ChangeNotifierProvider.value(value: AppStore) → MaterialApp(home: AppShell)
  // → expect find.text('CliniKit')
});
```

Run:

```bash
flutter test                     # all 3
flutter test --verbose
flutter test --coverage          # gen lcov
```

Lints: `analysis_options.yaml:1` → `package:flutter_lints/flutter.yaml` — run `flutter analyze`.

---

## 📚 Calculation References

Selected (full per-calculator in `lib/core/data/registry.dart:reference`):

| Calculator | Reference |
|------------|-----------|
| BMI | WHO Expert Consultation, Lancet 2004 |
| BSA | Mosteller RD, NEJM 1987; Du Bois 1916; Haycock 1978 |
| IBW/AdjBW | Devine BJ, Clin Pharm 1974; Bauer & Blouin 1983 (0.4) |
| 4-2-1 / Holliday–Segar | Holliday & Segar, Pediatrics 1957; AAP 2018 |
| EBV/ABL | Nadler 1962; Gross 1983; Bourke 1992 |
| QTc | Bazett 1920; Fridericia 1920 |
| HEART | Six et al 2008; Backus 2013 |
| TIMI | Antman JAMA 2000 (TIMI 11B/ESSENCE) |
| GRACE | Granger Arch Intern Med 2003; ESC 2023 |
| CHA₂DS₂-VASc | Lip Chest 2010; ESC 2020 AF |
| HAS-BLED | Pisters Chest 2010 |
| ORBIT | O’Brien Eur Heart J 2016 |
| ASCVD PCE | Goff Circulation 2014 (ACC/AHA 2013) |
| Framingham | D’Agostino Circulation 2008 |
| Killip | Killip & Kimball Am J Cardiol 1967 |
| CrCl | Cockcroft & Gault Nephron 1976 |
| eGFR | Inker NEJM 2021 (CKD-EPI 2021) |
| MELD-Na | Kim NEJM 2008; OPTN |
| Wells DVT/PE | Wells Lancet 1997 / NEJM 2003 / Ann Intern Med 2001 |
| CURB-65 | Lim Thorax 2003 |
| Centor | McIsaac CMAJ 1998 |
| NEWS2/qSOFA/SOFA | RCP / Sepsis-3 / Vincent |
| Lund-Browder/Parkland | Lund & Browder 1944; Baxter 1968 |
| Free water deficit | Adrogué & Madias Am J Med 2000 |
| Osmolar gap | Smithline 1976; Purssell 2011 (3.7) |

Each result card shows `formula`, `interpretation`, `bands`, `notes`, `reference` (`lib/features/calculators/calculator_dialog.dart`).

---

## 🗺️ Roadmap

- [ ] **Wire theme toggle** — `lib/app_shell.dart:12` currently snackbar-only
- [ ] **Wire ResusCard `Print card`** — `lib/features/paeds/resus_card.dart` stub `onPressed:(){}` → `Printing`/`pdf` or share
- [ ] **fl_chart integration** — declared `^0.68.0` unused; add growth charts, fluid trends, history sparkline (`lib/features/dashboard/dashboard_page.dart`)
- [ ] **go_router** — migrate `AppShell int tab` to `MaterialApp.router` + deep links (`lib/main.dart:18`)
- [ ] **Hive persistence** — replace/augment `SharedPreferences` with typed Hive boxes (already `Hive.initFlutter()` in `lib/main.dart:10`)
- [ ] **Unit-per-field validation** — leverage `NumberField.min/max/step` already in registry
- [ ] **Localization** (Hindi, etc.) via `intl ^0.19.0` already declared
- [ ] **More calculators** — `types.dart:4-6` declares `respiratory, neuro, obg, surgery` unused enum values
- [ ] **More drugs** — expand beyond 13; add neonatal formulary + renal dose adjustment UI from `renalNote`
- [ ] **Screenshots + store listing** — generate `screenshots/` for README + Play Store

---

## 🤝 Contributing

```bash
# Fork & branch
git clone <fork-url> && cd CliniKit_App
git checkout -b feat/my-change

# Deps + checks
flutter pub get
flutter analyze
flutter test

# Commit — follow conventional commits
git commit -m "feat(calculators): add FEUrea calculator"
git push origin feat/my-change
# Open PR — include calculator reference + test
```

- Lints: `analysis_options.yaml:1` (`flutter_lints/flutter.yaml`) — `flutter analyze` must pass
- Style: Material 3, `CalculationError` for validation, `Band`/`CalcOutput` for results
- Adding a calculator: 1) Add `CalculatorMeta` to `registry.dart:15`, 2) Add engine to `engine.dart:63`, 3) Add test to `widget_test.dart`, 4) Update README table
- Adding a drug: 1) Append to `drugs.dart:15`, 2) Verify `dose_engine.dart` clamping, 3) Test `computeDose`

---

## ⚠️ Medical Disclaimer

- **CDS only.** CliniKit is a clinical decision support tool. All outputs are informational and must be verified against local formularies, guidelines and protocols. Verify critical doses and resuscitation values with a second checker.
- **Not a substitute** for professional judgment, laboratory confirmation, or senior review. The paediatric dosing engine flags safeguards but cannot detect all interactions, allergies, or comorbidities.
- **No warranty.** Formulas are implemented from cited references; local practice varies. The authors and contributors accept no liability for clinical decisions made using this software.
- Persistent banner: `lib/app_shell.dart:19` + dashboard disclaimer card.

---

## 📄 License

No `LICENSE` file currently in repo. Recommended: **MIT**. If you are the author, add:

```text
MIT License — Copyright (c) 2026 CliniKit contributors
```

Until a license is declared, all rights reserved to the repository owner.

---

## 🔗 Resources

- Flutter docs: https://docs.flutter.dev/ — [Write your first app](https://docs.flutter.dev/get-started/codelab), [Cookbook](https://docs.flutter.dev/cookbook)
- Dart: https://dart.dev
- Provider: https://pub.dev/packages/provider
- SharedPreferences: https://pub.dev/packages/shared_preferences
- Hive: https://pub.dev/packages/hive

---

<p align="center">
  <b>CliniKit</b> — 51 calculators · 13 drugs · 9-item resus card · 100% offline<br/>
  <code>lib/main.dart:8</code> → <code>AppStore.load()</code> → <code>AppShell</code> → point-of-care answers
</p>
