import '../models/types.dart';
import '../utils/calc_helpers.dart';
List<CategoryMeta> get calculatorCategories => [
  CategoryMeta(id: CalculatorCategoryId.general, label: "General & Bedside Essentials", icon: "stethoscope", blurb: "Ward, weight, dose & fluid essentials"),
  CategoryMeta(id: CalculatorCategoryId.renal, label: "Renal, Electrolytes & Acid–Base", icon: "droplets", blurb: "Renal function, electrolytes & acid–base"),
  CategoryMeta(id: CalculatorCategoryId.emergency, label: "Emergency & Critical Care", icon: "zap", blurb: "Sepsis, trauma, burns & resus scores"),
  CategoryMeta(id: CalculatorCategoryId.cardiology, label: "Cardiology", icon: "heart-pulse", blurb: "Stroke, QT & haemodynamics"),
  CategoryMeta(id: CalculatorCategoryId.pulmonary, label: "Pulmonary & ID", icon: "wind", blurb: "PE, DVT, pneumonia & strep"),
  CategoryMeta(id: CalculatorCategoryId.gastro, label: "GI & Hepatology", icon: "activity", blurb: "Liver severity & appendicitis"),
  CategoryMeta(id: CalculatorCategoryId.paediatrics, label: "Paediatrics", icon: "baby", blurb: "Fluids, tubes & weight"),
];

// GENERATED - 51 calculators

List<CalculatorMeta> get calculators => [
  CalculatorMeta(id: "bmi", name: "Body Mass Index (BMI)",  category: CalculatorCategoryId.general, description: """Weight-for-height index with WHO classification and healthy weight range.""", useCase: """Nutritional screening, metabolic risk assessment.""", tags: ["nutrition", "obesity", "screening"],  fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 20,
    "max": 400,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "height",
    "label": "Height",
    "unit": "cm",
    "min": 80,
    "max": 250,
    "step": 0.1,
    "placeholder": "170"
  }
], outputLabel: "BMI", outputUnit: "kg/m²", reference: """WHO Expert Consultation, Lancet 2004""", popular: true),
  CalculatorMeta(id: "map", name: "Mean Arterial Pressure (MAP)",  category: CalculatorCategoryId.general, description: """Perfusion pressure estimate from systolic and diastolic BP, with shock thresholds.""", useCase: """Sepsis/shock resuscitation targets, perfusion assessment.""", tags: ["bp", "haemodynamics", "shock", "vitals"],  fields: [
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 50,
    "max": 300,
    "placeholder": "120"
  },
  {
    "kind": "number",
    "id": "dbp",
    "label": "Diastolic BP",
    "unit": "mmHg",
    "min": 20,
    "max": 200,
    "placeholder": "80"
  }
], outputLabel: "MAP", outputUnit: "mmHg",  popular: true),
  CalculatorMeta(id: "bsa", name: "Body Surface Area (Mosteller)", abbr: "BSA", category: CalculatorCategoryId.general, description: """Mosteller BSA with Du Bois and Haycock cross-checks — the normalisation index for dosing.""", useCase: """Chemotherapy dosing, cardiac index, scaling renal function.""", tags: ["dosing", "bsa", "chemotherapy", "normalisation"], searchAliases: ["mosteller", "du bois", "dubois", "haycock", "surface area", "chemo dosing", "cardiac index"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "height",
    "label": "Height",
    "unit": "cm",
    "min": 50,
    "max": 250,
    "step": 0.1,
    "placeholder": "170"
  }
], outputLabel: "BSA (Mosteller)", outputUnit: "m²", reference: """Mosteller RD, N Engl J Med 1987; Du Bois & Du Bois 1916; Haycock 1978""", popular: true),
  CalculatorMeta(id: "ibw", name: "Ideal Body Weight (Devine)", abbr: "IBW", category: CalculatorCategoryId.general, description: """Devine ideal weight from sex and height, with %IBW classification when actual weight is entered.""", useCase: """Aminoglycoside/theophylline dosing weight; nutritional classification.""", tags: ["weight", "dosing", "nutrition"], searchAliases: ["devine", "ideal weight", "percent ibw", "lean body weight", "lbw"], fields: [
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female"
      }
    ]
  },
  {
    "kind": "number",
    "id": "height",
    "label": "Height",
    "unit": "cm",
    "min": 120,
    "max": 230,
    "step": 0.1,
    "placeholder": "170"
  },
  {
    "kind": "number",
    "id": "weight",
    "label": "Actual weight (optional)",
    "unit": "kg",
    "min": 25,
    "max": 400,
    "step": 0.1,
    "required": false,
    "placeholder": "70",
    "helpText": "Enter to see %IBW and weight classification."
  }
], outputLabel: "IBW (Devine)", outputUnit: "kg", reference: """Devine BJ, Drug Intell Clin Pharm 1974""", popular: true),
  CalculatorMeta(id: "abw", name: "Adjusted Body Weight", abbr: "AdjBW", category: CalculatorCategoryId.general, description: """Obesity dosing weight: IBW + 0.4 × (actual − ideal) — the aminoglycoside standard.""", useCase: """Gentamicin/tobramycin/amikacin dosing in obesity; some protocol weights.""", tags: ["weight", "dosing", "obesity", "aminoglycoside"], searchAliases: ["adjusted weight", "dosing weight", "correction factor", "aminoglycoside weight", "obesity dosing"], fields: [
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female"
      }
    ]
  },
  {
    "kind": "number",
    "id": "height",
    "label": "Height",
    "unit": "cm",
    "min": 120,
    "max": 230,
    "step": 0.1,
    "placeholder": "170"
  },
  {
    "kind": "number",
    "id": "weight",
    "label": "Actual body weight",
    "unit": "kg",
    "min": 25,
    "max": 400,
    "step": 0.1,
    "placeholder": "100"
  }
], outputLabel: "Adjusted body weight", outputUnit: "kg", reference: """Devine 1974; Bauer & Blouin 1983 (factor 0.4)""", popular: false),
  CalculatorMeta(id: "weightdose", name: "Weight-Based Dosing",  category: CalculatorCategoryId.general, description: """mg/kg dose → mg per administration and per 24 h, with an optional single-dose cap.""", useCase: """Any weight-based drug order in adults or children.""", tags: ["dosing", "prescribing", "mg/kg"], searchAliases: ["mg per kg", "mg kg", "dose mg", "mg/kg", "drug dose", "dose calculation"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "mgkg",
    "label": "Dose",
    "unit": "mg/kg",
    "min": 0.01,
    "max": 200,
    "step": 0.05,
    "placeholder": "15"
  },
  {
    "kind": "select",
    "id": "freq",
    "label": "Frequency",
    "options": [
      {
        "value": "0",
        "label": "Single / PRN dose"
      },
      {
        "value": "1",
        "label": "Once daily"
      },
      {
        "value": "2",
        "label": "Twice daily"
      },
      {
        "value": "3",
        "label": "3 × daily"
      },
      {
        "value": "4",
        "label": "4 × daily"
      },
      {
        "value": "6",
        "label": "Every 4 h (6 × daily)"
      }
    ]
  },
  {
    "kind": "number",
    "id": "maxSingle",
    "label": "Max single dose (optional)",
    "unit": "mg",
    "min": 1,
    "max": 20000,
    "required": false,
    "helpText": "Adult or formulary ceiling — the dose is capped at this value."
  }
], outputLabel: "Dose per administration", outputUnit: "mg",  popular: true),
  CalculatorMeta(id: "ebv", name: "Estimated Blood Volume (EBV)", abbr: "EBV", category: CalculatorCategoryId.general, description: """Circulating blood volume from weight and patient class (100–65 mL/kg), with personalised ATLS haemorrhage tiers.""", useCase: """Transfusion planning, haemorrhage classification, dilution maths.""", tags: ["blood", "volume", "transfusion", "haemorrhage"], searchAliases: ["blood volume", "circulating volume", "total blood volume"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "select",
    "id": "class",
    "label": "Patient class",
    "options": [
      {
        "value": "m",
        "label": "Adult male — 70 mL/kg"
      },
      {
        "value": "f",
        "label": "Adult female — 65 mL/kg"
      },
      {
        "value": "child",
        "label": "Child (1–12 y) — 75 mL/kg"
      },
      {
        "value": "infant",
        "label": "Infant (1–12 mo) — 80 mL/kg"
      },
      {
        "value": "neonate",
        "label": "Term neonate — 85 mL/kg"
      },
      {
        "value": "preterm",
        "label": "Preterm neonate — 100 mL/kg"
      }
    ],
    "helpText": "Volume-per-kilogram falls with body size; these are bedside approximations."
  }
], outputLabel: "Estimated blood volume", outputUnit: "mL", reference: """Nadler et al 1962 (basis); standard mL/kg approximations""", popular: false),
  CalculatorMeta(id: "abl", name: "Allowable Blood Loss", abbr: "ABL", category: CalculatorCategoryId.general, description: """Maximum blood loss to a target haematocrit under isovolemic dilution, with replacement volumes.""", useCase: """Pre-operative anaesthesia planning; paediatric MABL; transfusion triggers.""", tags: ["anaesthesia", "surgery", "transfusion", "haematocrit"], searchAliases: ["mabl", "maximum allowable blood loss", "blood loss", "surgical blood loss", "transfusion trigger"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "select",
    "id": "class",
    "label": "Patient class",
    "options": [
      {
        "value": "m",
        "label": "Adult male — 70 mL/kg"
      },
      {
        "value": "f",
        "label": "Adult female — 65 mL/kg"
      },
      {
        "value": "child",
        "label": "Child (1–12 y) — 75 mL/kg"
      },
      {
        "value": "infant",
        "label": "Infant (1–12 mo) — 80 mL/kg"
      },
      {
        "value": "neonate",
        "label": "Term neonate — 85 mL/kg"
      },
      {
        "value": "preterm",
        "label": "Preterm neonate — 100 mL/kg"
      }
    ]
  },
  {
    "kind": "number",
    "id": "hct0",
    "label": "Initial haematocrit",
    "unit": "%",
    "min": 20,
    "max": 70,
    "step": 0.5,
    "placeholder": "40"
  },
  {
    "kind": "number",
    "id": "hctt",
    "label": "Lowest acceptable haematocrit",
    "unit": "%",
    "min": 15,
    "max": 65,
    "step": 0.5,
    "placeholder": "25",
    "helpText": "Target (transfusion trigger) Hct — commonly 21–30% depending on patient and protocol."
  }
], outputLabel: "Allowable blood loss", outputUnit: "mL", reference: """Gross 1983 (linear); Bourke et al 1992 (dilution-corrected)""", popular: false),
  CalculatorMeta(id: "pedsfluids", name: "Maintenance Fluids (4-2-1 Rule)",  category: CalculatorCategoryId.general, description: """Bedside hourly maintenance rate for any patient: 4 / 2 / 1 mL/kg/h tiers with 24-h total.""", useCase: """NPO or maintenance IV fluids — adults and children ≥ 1 month.""", tags: ["fluids", "4-2-1", "maintenance", "ward", "iv"], searchAliases: ["4 2 1", "421", "maintenance rate", "fluid rate", "hourly fluids", "maintenance iv"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 2,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  }
], outputLabel: "Hourly rate", outputUnit: "mL/hr", reference: """Holliday & Segar 1957; AAP 2018 isotonic fluids policy""", popular: true),
  CalculatorMeta(id: "holliday", name: "Paediatric Maintenance Fluids (Holliday–Segar)", abbr: "Holliday–Segar", category: CalculatorCategoryId.general, description: """Classic 24-hour maintenance volume: 100 / 50 / 20 mL/kg/day tiers, with electrolyte composition.""", useCase: """Daily paediatric fluid prescription and ward fluid charts.""", tags: ["fluids", "holliday-segar", "maintenance", "paediatrics", "prescription"], searchAliases: ["holliday segar", "holliday", "100 50 20", "daily maintenance", "maintenance volume", "24 hour fluids"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 2,
    "max": 100,
    "step": 0.1,
    "placeholder": "16"
  }
], outputLabel: "24-hour maintenance", outputUnit: "mL/day", reference: """Holliday MA, Segar WE, Pediatrics 1957""", popular: false),
  CalculatorMeta(id: "qtc", name: "Corrected QT Interval (QTc)", abbr: "QTc", category: CalculatorCategoryId.cardiology, description: """Bazett and Fridericia rate-corrected QT with Torsades de Pointes risk bands.""", useCase: """QT-prolonging drug monitoring, electrolyte disturbance, syncope work-up.""", tags: ["ecg", "arrhythmia", "torsades", "qt"],  fields: [
  {
    "kind": "number",
    "id": "qt",
    "label": "Measured QT interval",
    "unit": "ms",
    "min": 200,
    "max": 600,
    "step": 10,
    "placeholder": "400"
  },
  {
    "kind": "number",
    "id": "hr",
    "label": "Heart rate",
    "unit": "bpm",
    "min": 30,
    "max": 220,
    "placeholder": "70"
  }
], outputLabel: "QTc (Bazett)", outputUnit: "ms", reference: """Bazett 1920; Fridericia 1920; ESC/AHA prolongation thresholds""", popular: false),
  CalculatorMeta(id: "heart", name: "HEART Score (Chest Pain)", abbr: "HEART", category: CalculatorCategoryId.cardiology, description: """Six-week major adverse cardiac event risk for emergency-department chest pain.""", useCase: """Chest-pain triage: safe discharge, observation, or early invasive management.""", tags: ["chest pain", "acs", "mace", "emergency"], searchAliases: ["heart score", "chest pain score", "mace risk", "ed chest pain", "chest pain triage"], fields: [
  {
    "kind": "select",
    "id": "history",
    "label": "History (pain character)",
    "helpText": "How suspicious is the story for ACS?",
    "options": [
      {
        "value": "slight",
        "label": "Slightly / non-anginal (0)"
      },
      {
        "value": "moderate",
        "label": "Moderately suspicious (1)"
      },
      {
        "value": "high",
        "label": "Highly suspicious (2)"
      }
    ]
  },
  {
    "kind": "select",
    "id": "ecg",
    "label": "ECG",
    "options": [
      {
        "value": "normal",
        "label": "Normal (0)"
      },
      {
        "value": "nonspecific",
        "label": "Non-specific repolarisation (1)"
      },
      {
        "value": "stdev",
        "label": "Significant ST deviation (2)"
      }
    ]
  },
  {
    "kind": "select",
    "id": "ageBand",
    "label": "Age",
    "options": [
      {
        "value": "lt45",
        "label": "< 45 years (0)"
      },
      {
        "value": "45_64",
        "label": "45 – 64 years (1)"
      },
      {
        "value": "ge65",
        "label": "≥ 65 years (2)"
      }
    ]
  },
  {
    "kind": "select",
    "id": "riskFactors",
    "label": "Cardiac risk factors",
    "helpText": "HTN, hypercholesterolaemia, diabetes, family history, smoking, obesity.",
    "options": [
      {
        "value": "none",
        "label": "No risk factors (0)"
      },
      {
        "value": "1_2",
        "label": "1 – 2 risk factors (1)"
      },
      {
        "value": "ge3",
        "label": "≥ 3 risk factors or known CAD (2)"
      }
    ]
  },
  {
    "kind": "select",
    "id": "troponin",
    "label": "Troponin",
    "helpText": "Relative to the local upper limit of normal.",
    "options": [
      {
        "value": "normal",
        "label": "≤ Normal limit (0)"
      },
      {
        "value": "1_3",
        "label": "1 – 3 × normal (1)"
      },
      {
        "value": "gt3",
        "label": "> 3 × normal (2)"
      }
    ]
  }
], outputLabel: "HEART score",  reference: """Sixth et al 2008; Backus et al, Int J Cardiol 2013 (prospective validation)""", popular: true),
  CalculatorMeta(id: "timi", name: "TIMI Risk Score (UA/NSTEMI)", abbr: "TIMI", category: CalculatorCategoryId.cardiology, description: """14-day risk of death, myocardial infarction or urgent revascularisation in UA/NSTEMI.""", useCase: """Prognostication at ACS presentation; intensity of antithrombotic therapy.""", tags: ["nstemi", "acs", "unstable angina", "risk score"], searchAliases: ["timi score", "nstemi risk", "unstable angina risk", "timi risk score"], fields: [
  {
    "kind": "checkbox",
    "id": "age65",
    "label": "Age ≥ 65 years",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "riskf",
    "label": "≥ 3 CAD risk factors",
    "points": 1,
    "helpText": "Hypertension, hypercholesterolaemia, diabetes, family history, current smoker."
  },
  {
    "kind": "checkbox",
    "id": "cad",
    "label": "Known CAD (stenosis ≥ 50%)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "asa",
    "label": "Aspirin use in past 7 days",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "angina",
    "label": "Severe angina (≥ 2 episodes in 24 h)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "stdev",
    "label": "ST deviation ≥ 0.5 mm",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "enzymes",
    "label": "Elevated cardiac biomarkers",
    "points": 1
  }
], outputLabel: "TIMI score",  reference: """Antman et al, JAMA 2000 (TIMI 11B / ESSENCE pooled)""", popular: false),
  CalculatorMeta(id: "grace", name: "GRACE ACS Risk Score", abbr: "GRACE", category: CalculatorCategoryId.cardiology, description: """In-hospital mortality risk in acute coronary syndrome — drives the timing of angiography.""", useCase: """NSTE-ACS triage: selective, ≤ 72 h or ≤ 24 h invasive strategy.""", tags: ["acs", "nstemi", "mortality", "angiography"], searchAliases: ["grace score", "acs mortality", "angiography timing", "invasive strategy", "nste acs"], fields: [
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 18,
    "max": 120,
    "placeholder": "68"
  },
  {
    "kind": "number",
    "id": "hr",
    "label": "Heart rate",
    "unit": "bpm",
    "min": 20,
    "max": 250,
    "placeholder": "88"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic blood pressure",
    "unit": "mmHg",
    "min": 40,
    "max": 260,
    "placeholder": "130"
  },
  {
    "kind": "number",
    "id": "scr",
    "label": "Serum creatinine",
    "min": 0.1,
    "max": 1400,
    "step": 0.01,
    "helpText": "0.1 – 15 mg/dL (µmol/L also accepted).",
    "placeholder": "1.1"
  },
  {
    "kind": "select",
    "id": "scrUnit",
    "label": "Creatinine units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "umol",
        "label": "µmol/L"
      }
    ]
  },
  {
    "kind": "select",
    "id": "killip",
    "label": "Killip class",
    "helpText": "I no failure · II rales/S3 · III pulmonary oedema · IV cardiogenic shock.",
    "options": [
      {
        "value": "I",
        "label": "I — no heart failure (0)"
      },
      {
        "value": "II",
        "label": "II — rales / S3 (+20)"
      },
      {
        "value": "III",
        "label": "III — pulmonary oedema (+39)"
      },
      {
        "value": "IV",
        "label": "IV — cardiogenic shock (+59)"
      }
    ]
  },
  {
    "kind": "checkbox",
    "id": "arrest",
    "label": "Cardiac arrest at admission (+39)",
    "points": 39
  },
  {
    "kind": "checkbox",
    "id": "stdev",
    "label": "ST-segment deviation on ECG (+28)",
    "points": 28
  },
  {
    "kind": "checkbox",
    "id": "enzymes",
    "label": "Elevated cardiac enzymes / troponin (+14)",
    "points": 14
  }
], outputLabel: "GRACE score",  reference: """Granger et al, Arch Intern Med 2003; ESC 2023 ACS guideline""", popular: true),
  CalculatorMeta(id: "cha2ds2vasc", name: "CHA₂DS₂-VASc Score", abbr: "CHA₂DS₂-VASc", category: CalculatorCategoryId.cardiology, description: """Stroke risk in non-valvular atrial fibrillation guiding anticoagulation decisions.""", useCase: """Atrial fibrillation / flutter thromboprophylaxis.""", tags: ["af", "stroke", "anticoagulation", "afib"], searchAliases: ["cha2ds2", "cha2", "chads", "chadsvasc", "chads vasc", "af stroke", "anticoagulation decision", "thromboprophylaxis"], fields: [
  {
    "kind": "select",
    "id": "ageBand",
    "label": "Age band",
    "options": [
      {
        "value": "lt65",
        "label": "< 65 years"
      },
      {
        "value": "65_74",
        "label": "65 – 74 years (+1)"
      },
      {
        "value": "ge75",
        "label": "≥ 75 years (+2)"
      }
    ]
  },
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female (+1)"
      }
    ]
  },
  {
    "kind": "checkbox",
    "id": "chf",
    "label": "Congestive heart failure / LV dysfunction",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "htn",
    "label": "Hypertension (treated or >140/90)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "stroke",
    "label": "Prior stroke / TIA / thromboembolism",
    "points": 2
  },
  {
    "kind": "checkbox",
    "id": "vasc",
    "label": "Vascular disease (MI, PAD, aortic plaque)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "dm",
    "label": "Diabetes mellitus",
    "points": 1
  }
], outputLabel: "CHA₂DS₂-VASc",  reference: """Lip et al, Chest 2010; ESC 2020 AF guidelines""", popular: true),
  CalculatorMeta(id: "hasbled", name: "HAS-BLED Score",  category: CalculatorCategoryId.cardiology, description: """Major bleeding risk score for patients on (or considering) oral anticoagulation.""", useCase: """Bleeding-risk assessment before starting OAC in AF.""", tags: ["bleeding", "anticoagulation", "af"], searchAliases: ["has bled", "hasbled", "bleeding risk", "anticoagulation risk"], fields: [
  {
    "kind": "checkbox",
    "id": "htn",
    "label": "Hypertension, uncontrolled (SBP > 160 mmHg)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "renal",
    "label": "Abnormal renal function (dialysis, transplant, Cr > 2.26 mg/dL)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "liver",
    "label": "Abnormal liver function (cirrhosis, bilirubin >2×, AST/ALT >3×)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "stroke",
    "label": "Previous stroke",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "bleeding",
    "label": "Prior major bleeding / predisposition / anaemia",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "inr",
    "label": "Labile INR (time in therapeutic range < 60%)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "elderly",
    "label": "Age > 65 years",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "drugs",
    "label": "Antiplatelet or NSAID use",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "alcohol",
    "label": "Alcohol ≥ 8 units/week",
    "points": 1
  }
], outputLabel: "HAS-BLED",  reference: """Pisters et al, Chest 2010""", popular: false),
  CalculatorMeta(id: "orbit", name: "ORBIT Bleeding Score", abbr: "ORBIT", category: CalculatorCategoryId.cardiology, description: """Major bleeding risk on oral anticoagulation in AF — outperforms HAS-BLED for prediction.""", useCase: """Bleeding-risk assessment when starting or continuing anticoagulation in AF.""", tags: ["bleeding", "anticoagulation", "af", "doac"], searchAliases: ["orbit score", "orbit bleeding", "bleeding risk anticoagulation", "af bleeding"], fields: [
  {
    "kind": "checkbox",
    "id": "age74",
    "label": "Age ≥ 74 years (O — old age)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "hgb",
    "label": "Reduced haemoglobin / anaemia (R)",
    "points": 2,
    "helpText": "Hgb < 12 g/dL (≈ Hct < 36 %)."
  },
  {
    "kind": "checkbox",
    "id": "bleed",
    "label": "Bleeding history (B)",
    "points": 2
  },
  {
    "kind": "checkbox",
    "id": "kidney",
    "label": "Insufficient kidney function (I)",
    "points": 1,
    "helpText": "eGFR < 60 mL/min/1.73 m²."
  },
  {
    "kind": "checkbox",
    "id": "antiplatelet",
    "label": "Treatment with antiplatelet (T)",
    "points": 1
  }
], outputLabel: "ORBIT score",  reference: """O'Brien et al, Eur Heart J 2016 (ORBIT-AF, derivation & validation)""", popular: false),
  CalculatorMeta(id: "ascvd", name: "ASCVD Risk — Pooled Cohort Equations", abbr: "ASCVD PCE", category: CalculatorCategoryId.cardiology, description: """10-year risk of first heart attack or stroke — the ACC/AHA statin-decision calculator.""", useCase: """Primary prevention: statin eligibility and blood-pressure treatment thresholds.""", tags: ["prevention", "statin", "stroke", "risk"], searchAliases: ["ascvd", "pooled cohort", "pce", "10 year risk", "statin decision", "cardiovascular risk calculator"], fields: [
  {
    "kind": "select",
    "id": "race",
    "label": "Race",
    "helpText": "Equations were derived in white and African-American cohorts.",
    "options": [
      {
        "value": "white",
        "label": "White"
      },
      {
        "value": "aa",
        "label": "African American"
      },
      {
        "value": "other",
        "label": "Other / Hispanic / Asian"
      }
    ]
  },
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female"
      }
    ]
  },
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 40,
    "max": 79,
    "placeholder": "55"
  },
  {
    "kind": "number",
    "id": "tc",
    "label": "Total cholesterol",
    "unit": "mg/dL",
    "min": 130,
    "max": 320,
    "placeholder": "213"
  },
  {
    "kind": "number",
    "id": "hdl",
    "label": "HDL cholesterol",
    "unit": "mg/dL",
    "min": 20,
    "max": 100,
    "placeholder": "50"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic blood pressure",
    "unit": "mmHg",
    "min": 90,
    "max": 200,
    "placeholder": "120"
  },
  {
    "kind": "checkbox",
    "id": "bpTx",
    "label": "On blood-pressure treatment"
  },
  {
    "kind": "checkbox",
    "id": "smoker",
    "label": "Current smoker"
  },
  {
    "kind": "checkbox",
    "id": "dm",
    "label": "Diabetes"
  }
], outputLabel: "10-year ASCVD risk", outputUnit: "%", reference: """Goff et al, Circulation 2014 (2013 ACC/AHA risk guideline)""", popular: true),
  CalculatorMeta(id: "framingham", name: "Framingham 10-Year CVD Risk", abbr: "FHS CVD", category: CalculatorCategoryId.cardiology, description: """10-year risk of any major cardiovascular event — broader endpoint than the ASCVD PCE.""", useCase: """Total-CVD risk communication (MI, stroke, HF, PAD, angina, CVD death).""", tags: ["prevention", "risk", "cvd", "primary care"], searchAliases: ["framingham", "framingham score", "general cvd risk", "dagostino", "cvd risk"], fields: [
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female"
      }
    ]
  },
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 30,
    "max": 74,
    "placeholder": "55"
  },
  {
    "kind": "number",
    "id": "tc",
    "label": "Total cholesterol",
    "unit": "mg/dL",
    "min": 100,
    "max": 400,
    "placeholder": "213"
  },
  {
    "kind": "number",
    "id": "hdl",
    "label": "HDL cholesterol",
    "unit": "mg/dL",
    "min": 20,
    "max": 100,
    "placeholder": "50"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic blood pressure",
    "unit": "mmHg",
    "min": 90,
    "max": 220,
    "placeholder": "120"
  },
  {
    "kind": "checkbox",
    "id": "bpTx",
    "label": "On blood-pressure treatment"
  },
  {
    "kind": "checkbox",
    "id": "smoker",
    "label": "Current smoker"
  },
  {
    "kind": "checkbox",
    "id": "dm",
    "label": "Diabetes"
  }
], outputLabel: "10-year CVD risk", outputUnit: "%", reference: """D'Agostino et al, Circulation 2008 (general CVD profile)""", popular: false),
  CalculatorMeta(id: "killip", name: "Killip Classification (AMI)", abbr: "Killip", category: CalculatorCategoryId.cardiology, description: """Bedside heart-failure severity grading in acute myocardial infarction, with mortality bands.""", useCase: """First assessment of every AMI; the heaviest-weighted categorical GRACE input.""", tags: ["mi", "heart failure", "ami", "classification"], searchAliases: ["killip class", "killip kimball", "heart failure ami", "mi classification"], fields: [
  {
    "kind": "select",
    "id": "class",
    "label": "Killip class",
    "helpText": "Assess at first contact, before diuretics mask the findings.",
    "options": [
      {
        "value": "I",
        "label": "I — no heart failure"
      },
      {
        "value": "II",
        "label": "II — rales / S3, ≤ 50 % of lung fields"
      },
      {
        "value": "III",
        "label": "III — pulmonary oedema, > 50 % of lung fields"
      },
      {
        "value": "IV",
        "label": "IV — cardiogenic shock"
      }
    ]
  }
], outputLabel: "Killip class",  reference: """Killip & Kimball, Am J Cardiol 1967""", popular: false),
  CalculatorMeta(id: "crcl", name: "Creatinine Clearance (Cockcroft-Gault)", abbr: "CrCl", category: CalculatorCategoryId.renal, description: """Estimated creatinine clearance for renal drug dosing (DOACs, vancomycin, etc.).""", useCase: """Weight-based renal dose adjustment of medications.""", tags: ["renal", "dosing", "gfr", "cockcroft"], searchAliases: ["cockcroft gault", "cockcroft", "crcl", "renal drug dosing", "vancomycin dosing", "doac dosing"], fields: [
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 18,
    "max": 110,
    "placeholder": "65"
  },
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female (−15%)"
      }
    ]
  },
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 25,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "scr",
    "label": "Serum creatinine",
    "min": 0.1,
    "max": 2000,
    "step": 0.01,
    "placeholder": "1.0"
  },
  {
    "kind": "select",
    "id": "scrUnit",
    "label": "Creatinine units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "umol",
        "label": "µmol/L"
      }
    ]
  }
], outputLabel: "CrCl", outputUnit: "mL/min", reference: """Cockcroft & Gault, Nephron 1976""", popular: true),
  CalculatorMeta(id: "egfr", name: "eGFR (CKD-EPI 2021)",  category: CalculatorCategoryId.renal, description: """Race-free 2021 CKD-EPI creatinine equation with full CKD staging.""", useCase: """CKD diagnosis, staging and monitoring.""", tags: ["ckd", "renal", "gfr", "staging"], searchAliases: ["gfr", "ckd epi", "ckd staging", "kidney function", "race free"], fields: [
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 18,
    "max": 110,
    "placeholder": "60"
  },
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male"
      },
      {
        "value": "f",
        "label": "Female"
      }
    ]
  },
  {
    "kind": "number",
    "id": "scr",
    "label": "Serum creatinine",
    "min": 0.1,
    "max": 2000,
    "step": 0.01,
    "placeholder": "1.0"
  },
  {
    "kind": "select",
    "id": "scrUnit",
    "label": "Creatinine units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "umol",
        "label": "µmol/L"
      }
    ]
  }
], outputLabel: "eGFR", outputUnit: "mL/min/1.73 m²", reference: """Inker et al, NEJM 2021 (CKD-EPI 2021 creatinine)""", popular: false),
  CalculatorMeta(id: "fena", name: "Fractional Excretion of Sodium", abbr: "FENa", category: CalculatorCategoryId.renal, description: """Distinguishes pre-renal azotaemia from intrinsic renal (ATN) injury.""", useCase: """Acute kidney injury work-up with oliguria.""", tags: ["aki", "atn", "prerenal"], searchAliases: ["fena", "fe na", "pre renal", "prerenal", "atn", "acute kidney injury"], fields: [
  {
    "kind": "number",
    "id": "una",
    "label": "Urine sodium",
    "unit": "mEq/L",
    "min": 1,
    "max": 300,
    "placeholder": "15"
  },
  {
    "kind": "number",
    "id": "pna",
    "label": "Plasma sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "140"
  },
  {
    "kind": "number",
    "id": "ucr",
    "label": "Urine creatinine",
    "unit": "mg/dL",
    "min": 1,
    "max": 2000,
    "placeholder": "80"
  },
  {
    "kind": "number",
    "id": "pcr",
    "label": "Plasma creatinine",
    "unit": "mg/dL",
    "min": 0.1,
    "max": 30,
    "step": 0.1,
    "placeholder": "1.5"
  }
], outputLabel: "FENa", outputUnit: "%",  popular: false),
  CalculatorMeta(id: "corrna", name: "Corrected Sodium (Hyperglycaemia)",  category: CalculatorCategoryId.renal, description: """Sodium corrected for serum glucose in hyperglycaemic states.""", useCase: """DKA/HHS evaluation, dysnatraemia assessment.""", tags: ["sodium", "dka", "hhs", "electrolytes"],  fields: [
  {
    "kind": "number",
    "id": "na",
    "label": "Measured sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "130"
  },
  {
    "kind": "number",
    "id": "glucose",
    "label": "Glucose",
    "min": 40,
    "max": 2000,
    "step": 1,
    "placeholder": "500"
  },
  {
    "kind": "select",
    "id": "gluUnit",
    "label": "Glucose units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "mmol",
        "label": "mmol/L"
      }
    ]
  }
], outputLabel: "Corrected Na", outputUnit: "mEq/L",  popular: true),
  CalculatorMeta(id: "freewater", name: "Free Water Deficit", abbr: "FWD", category: CalculatorCategoryId.renal, description: """Total body water deficit in hypernatraemia, with a staged correction-rate plan.""", useCase: """Hypernatraemia correction planning; HHS free-water replacement.""", tags: ["sodium", "hypernatraemia", "water", "hhs", "fluids"], searchAliases: ["water deficit", "hypernatraemia", "hypernatremia correction", "water replacement", "hhs fluids", "water deficit formula"], fields: [
  {
    "kind": "select",
    "id": "sex",
    "label": "Sex",
    "options": [
      {
        "value": "m",
        "label": "Male — TBW 60% of weight"
      },
      {
        "value": "f",
        "label": "Female — TBW 50% of weight"
      }
    ],
    "helpText": "Total body water fraction: ~0.6 (men) / ~0.5 (women & elderly)."
  },
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 2,
    "max": 300,
    "step": 0.1,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "na",
    "label": "Measured sodium",
    "unit": "mEq/L",
    "min": 120,
    "max": 200,
    "placeholder": "160"
  },
  {
    "kind": "number",
    "id": "target",
    "label": "Target sodium (optional)",
    "unit": "mEq/L",
    "min": 120,
    "max": 160,
    "required": false,
    "placeholder": "140",
    "helpText": "Default 140 — use an intermediate target for staged correction."
  }
], outputLabel: "Free water deficit", outputUnit: "L", reference: """Adrogué & Madias, Am J Med 2000""", popular: true),
  CalculatorMeta(id: "corrca", name: "Corrected Calcium (Albumin)",  category: CalculatorCategoryId.renal, description: """Albumin-adjusted total calcium for hypoalbuminaemic patients.""", useCase: """ICU hypoalbuminaemia, calcium disorder work-up.""", tags: ["calcium", "albumin", "electrolytes"],  fields: [
  {
    "kind": "number",
    "id": "ca",
    "label": "Total calcium",
    "unit": "mg/dL",
    "min": 1,
    "max": 20,
    "step": 0.1,
    "placeholder": "8.0"
  },
  {
    "kind": "number",
    "id": "alb",
    "label": "Albumin",
    "unit": "g/dL",
    "min": 0.5,
    "max": 6,
    "step": 0.1,
    "placeholder": "2.5"
  }
], outputLabel: "Corrected Ca", outputUnit: "mg/dL",  popular: false),
  CalculatorMeta(id: "agap", name: "Anion Gap (± albumin-corrected)", abbr: "AG", category: CalculatorCategoryId.renal, description: """Serum anion gap with optional albumin correction and gap-interpretation.""", useCase: """Metabolic acidosis classification (MUDPILES vs non-gap).""", tags: ["acidosis", "mudpiles", "gas"], searchAliases: ["anion gap", "mudpiles", "metabolic acidosis"], fields: [
  {
    "kind": "number",
    "id": "na",
    "label": "Sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "140"
  },
  {
    "kind": "number",
    "id": "cl",
    "label": "Chloride",
    "unit": "mEq/L",
    "min": 60,
    "max": 140,
    "placeholder": "100"
  },
  {
    "kind": "number",
    "id": "hco3",
    "label": "Bicarbonate",
    "unit": "mEq/L",
    "min": 2,
    "max": 45,
    "placeholder": "12"
  },
  {
    "kind": "number",
    "id": "albumin",
    "label": "Albumin (optional)",
    "unit": "g/dL",
    "min": 0.5,
    "max": 6,
    "step": 0.1,
    "required": false,
    "helpText": "Leave blank to skip albumin correction"
  }
], outputLabel: "Anion Gap", outputUnit: "mEq/L",  popular: true),
  CalculatorMeta(id: "winters", name: "Winter's Formula",  category: CalculatorCategoryId.renal, description: """Expected pCO₂ compensation in metabolic acidosis — detects mixed disorders.""", useCase: """Acid-base interpretation, ventilator assessment.""", tags: ["abg", "acidosis", "compensation", "ventilation"], searchAliases: ["winters", "expected pco2", "acidosis compensation", "mixed disorder"], fields: [
  {
    "kind": "number",
    "id": "hco3",
    "label": "Bicarbonate (HCO₃⁻)",
    "unit": "mEq/L",
    "min": 2,
    "max": 40,
    "placeholder": "12"
  },
  {
    "kind": "number",
    "id": "pco2",
    "label": "Measured pCO₂",
    "unit": "mmHg",
    "min": 10,
    "max": 120,
    "placeholder": "26"
  }
], outputLabel: "Expected pCO₂", outputUnit: "mmHg",  popular: false),
  CalculatorMeta(id: "deltaratio", name: "Delta Ratio (ΔAG / ΔHCO₃)", abbr: "Δ ratio", category: CalculatorCategoryId.renal, description: """ΔAG/ΔHCO₃ — unmasks mixed metabolic acidoses behind a high anion gap.""", useCase: """Metabolic acidosis interpretation when one mechanism may hide another.""", tags: ["acidosis", "anion gap", "mixed disorder", "abg", "delta"], searchAliases: ["delta delta", "delta ratio", "delta gap", "dd ratio", "mixed acidosis", "deltaratio"], fields: [
  {
    "kind": "number",
    "id": "na",
    "label": "Sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "140"
  },
  {
    "kind": "number",
    "id": "cl",
    "label": "Chloride",
    "unit": "mEq/L",
    "min": 60,
    "max": 140,
    "placeholder": "104"
  },
  {
    "kind": "number",
    "id": "hco3",
    "label": "Bicarbonate",
    "unit": "mEq/L",
    "min": 2,
    "max": 40,
    "placeholder": "16"
  }
], outputLabel: "Delta ratio",  reference: """Emmett & Narins; Wrenn — the delta ratio""", popular: false),
  CalculatorMeta(id: "osmolality", name: "Serum Osmolality (Calculated)",  category: CalculatorCategoryId.renal, description: """Calculated serum osmolality (2Na + glu/18 + BUN/2.8) with an optional gap preview.""", useCase: """Toxic ingestions, DKA/HHS, hyponatraemia work-up.""", tags: ["osm", "toxicology", "dkal"], searchAliases: ["osm gap", "osmolar gap", "toxic alcohol", "ethylene glycol", "calculated osmolality"], fields: [
  {
    "kind": "number",
    "id": "na",
    "label": "Sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "140"
  },
  {
    "kind": "number",
    "id": "glucose",
    "label": "Glucose",
    "min": 20,
    "max": 2000,
    "step": 1,
    "placeholder": "90"
  },
  {
    "kind": "select",
    "id": "gluUnit",
    "label": "Glucose units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "mmol",
        "label": "mmol/L"
      }
    ]
  },
  {
    "kind": "number",
    "id": "bun",
    "label": "Urea / BUN",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "18"
  },
  {
    "kind": "select",
    "id": "bunUnit",
    "label": "Urea units",
    "options": [
      {
        "value": "mgdl",
        "label": "BUN mg/dL"
      },
      {
        "value": "mmol",
        "label": "Urea mmol/L"
      }
    ]
  },
  {
    "kind": "number",
    "id": "measuredOsm",
    "label": "Measured osmolality (optional)",
    "unit": "mOsm/kg",
    "min": 200,
    "max": 400,
    "required": false,
    "helpText": "Leave blank if not measured"
  }
], outputLabel: "Calculated osmolality", outputUnit: "mOsm/kg",  popular: false),
  CalculatorMeta(id: "osmolargap", name: "Osmolar Gap", abbr: "Osm gap", category: CalculatorCategoryId.renal, description: """Measured − calculated osmolality, with ethanol adjustment and toxic-alcohol thresholds.""", useCase: """Toxic alcohol ingestion screening (methanol / ethylene glycol).""", tags: ["toxicology", "osm", "ingestion", "methanol"], searchAliases: ["osm gap", "osmgap", "osmolar gap", "toxic alcohol", "methanol", "ethylene glycol", "measured osmolality"], fields: [
  {
    "kind": "number",
    "id": "measuredOsm",
    "label": "Measured osmolality",
    "unit": "mOsm/kg",
    "min": 200,
    "max": 500,
    "placeholder": "310",
    "helpText": "Freezing-point osmometer — vapour-pressure methods miss alcohols."
  },
  {
    "kind": "number",
    "id": "na",
    "label": "Sodium",
    "unit": "mEq/L",
    "min": 100,
    "max": 180,
    "placeholder": "140"
  },
  {
    "kind": "number",
    "id": "glucose",
    "label": "Glucose",
    "min": 20,
    "max": 2000,
    "step": 1,
    "placeholder": "90"
  },
  {
    "kind": "select",
    "id": "gluUnit",
    "label": "Glucose units",
    "options": [
      {
        "value": "mgdl",
        "label": "mg/dL"
      },
      {
        "value": "mmol",
        "label": "mmol/L"
      }
    ]
  },
  {
    "kind": "number",
    "id": "bun",
    "label": "Urea / BUN",
    "min": 1,
    "max": 300,
    "step": 0.1,
    "placeholder": "14"
  },
  {
    "kind": "select",
    "id": "bunUnit",
    "label": "Urea units",
    "options": [
      {
        "value": "mgdl",
        "label": "BUN mg/dL"
      },
      {
        "value": "mmol",
        "label": "Urea mmol/L"
      }
    ]
  },
  {
    "kind": "number",
    "id": "ethanol",
    "label": "Ethanol (optional)",
    "unit": "mg/dL",
    "min": 0,
    "max": 500,
    "required": false,
    "placeholder": "0",
    "helpText": "Enter if measured — adjusts the expected osmolality (÷ 3.7)."
  }
], outputLabel: "Osmolar gap", outputUnit: "mOsm/kg", reference: """Smithline & Gardner 1976; Purssell 2011 (ethanol coefficient 3.7)""", popular: true),
  CalculatorMeta(id: "wellsdvt", name: "Wells Score — DVT",  category: CalculatorCategoryId.pulmonary, description: """Pre-test probability of lower-limb deep vein thrombosis.""", useCase: """Suspected DVT — decide D-dimer vs duplex ultrasound.""", tags: ["dvt", "thrombosis", "vte"],  fields: [
  {
    "kind": "checkbox",
    "id": "cancer",
    "label": "Active cancer (treatment within 6 months or palliation)",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "paralysis",
    "label": "Paralysis / recent lower-limb cast immobilisation",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "bedridden",
    "label": "Bedridden ≥ 3 days or major surgery within 12 weeks",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "tenderness",
    "label": "Localised tenderness along deep venous system",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "swollenleg",
    "label": "Entire leg swollen",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "calf",
    "label": "Calf swelling > 3 cm compared with other leg",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "edema",
    "label": "Pitting oedema confined to symptomatic leg",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "veins",
    "label": "Collateral (non-varicose) superficial veins",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "prevdvt",
    "label": "Previously documented DVT",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "altdx",
    "label": "Alternative diagnosis at least as likely (−2)",
    "points": -2
  }
], outputLabel: "Wells DVT",  reference: """Wells et al, Lancet 1997 / NEJM 2003""", popular: false),
  CalculatorMeta(id: "wellspe", name: "Wells Score — PE",  category: CalculatorCategoryId.pulmonary, description: """Pre-test probability of pulmonary embolism (3-tier model).""", useCase: """Suspected PE — guides D-dimer vs CT pulmonary angiography.""", tags: ["pe", "embolism", "vte"],  fields: [
  {
    "kind": "checkbox",
    "id": "dvtSigns",
    "label": "Clinical signs/symptoms of DVT",
    "points": 3
  },
  {
    "kind": "checkbox",
    "id": "peLikely",
    "label": "PE is #1 diagnosis or equally likely",
    "points": 3
  },
  {
    "kind": "checkbox",
    "id": "hr",
    "label": "Heart rate > 100 bpm",
    "points": 1.5
  },
  {
    "kind": "checkbox",
    "id": "immobil",
    "label": "Immobilisation ≥ 3 days or surgery within 4 weeks",
    "points": 1.5
  },
  {
    "kind": "checkbox",
    "id": "prevvte",
    "label": "Previous objectively diagnosed DVT / PE",
    "points": 1.5
  },
  {
    "kind": "checkbox",
    "id": "hemoptysis",
    "label": "Haemoptysis",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "malignancy",
    "label": "Malignancy (receiving treatment, treated < 6 months, or palliative)",
    "points": 1
  }
], outputLabel: "Wells PE",  reference: """Wells et al, Ann Intern Med 2001""", popular: true),
  CalculatorMeta(id: "curb65", name: "CURB-65 Score",  category: CalculatorCategoryId.pulmonary, description: """Community-acquired pneumonia severity — site-of-care and mortality risk.""", useCase: """CAP admission vs outpatient management decision.""", tags: ["cap", "pneumonia", "severity"], searchAliases: ["curb", "curb 65", "cap severity", "community acquired pneumonia"], fields: [
  {
    "kind": "checkbox",
    "id": "confusion",
    "label": "Confusion (new disorientation)",
    "points": 1
  },
  {
    "kind": "number",
    "id": "urea",
    "label": "Blood urea / BUN",
    "min": 0.1,
    "max": 400,
    "step": 0.1,
    "placeholder": "6"
  },
  {
    "kind": "select",
    "id": "ureaUnit",
    "label": "Urea units",
    "options": [
      {
        "value": "mmol",
        "label": "Urea mmol/L"
      },
      {
        "value": "mgdl",
        "label": "BUN mg/dL"
      }
    ]
  },
  {
    "kind": "number",
    "id": "rr",
    "label": "Respiratory rate",
    "unit": "/min",
    "min": 8,
    "max": 80,
    "placeholder": "24"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 50,
    "max": 250,
    "placeholder": "95"
  },
  {
    "kind": "number",
    "id": "dbp",
    "label": "Diastolic BP",
    "unit": "mmHg",
    "min": 20,
    "max": 150,
    "placeholder": "55"
  },
  {
    "kind": "checkbox",
    "id": "age65",
    "label": "Age ≥ 65 years",
    "points": 1
  }
], outputLabel: "CURB-65",  reference: """Lim et al, Thorax 2003""", popular: false),
  CalculatorMeta(id: "centor", name: "Centor / McIsaac Score",  category: CalculatorCategoryId.pulmonary, description: """Probability of Group A Streptococcal pharyngitis — guides testing and empiric therapy.""", useCase: """Sore throat triage in adults and children.""", tags: ["strep", "pharyngitis", "sore throat", "gas"],  fields: [
  {
    "kind": "checkbox",
    "id": "fever",
    "label": "Fever > 38 °C",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "nodes",
    "label": "Tender anterior cervical lymphadenopathy",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "tonsils",
    "label": "Tonsillar swelling or exudate",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "nocough",
    "label": "Absence of cough",
    "points": 1
  },
  {
    "kind": "select",
    "id": "age",
    "label": "Age band (McIsaac modification)",
    "options": [
      {
        "value": "3_14",
        "label": "3 – 14 years (+1)"
      },
      {
        "value": "15_44",
        "label": "15 – 44 years (0)"
      },
      {
        "value": "ge45",
        "label": "≥ 45 years (−1)"
      }
    ]
  }
], outputLabel: "Centor/McIsaac",  reference: """McIsaac et al, CMAJ 1998""", popular: false),
  CalculatorMeta(id: "meldna", name: "MELD-Na Score",  category: CalculatorCategoryId.gastro, description: """Liver transplant priority & 3-month mortality in end-stage liver disease.""", useCase: """Cirrhosis severity, transplant listing, TIPS decisions.""", tags: ["cirrhosis", "liver", "transplant", "meld"], searchAliases: ["meld", "meld na", "liver transplant priority", "cirrhosis mortality"], fields: [
  {
    "kind": "number",
    "id": "bili",
    "label": "Total bilirubin",
    "unit": "mg/dL",
    "min": 0.1,
    "max": 60,
    "step": 0.1,
    "placeholder": "2.0"
  },
  {
    "kind": "number",
    "id": "inr",
    "label": "INR",
    "min": 0.5,
    "max": 10,
    "step": 0.01,
    "placeholder": "1.4"
  },
  {
    "kind": "number",
    "id": "cr",
    "label": "Creatinine",
    "unit": "mg/dL",
    "min": 0.1,
    "max": 12,
    "step": 0.1,
    "placeholder": "1.2"
  },
  {
    "kind": "number",
    "id": "na",
    "label": "Sodium",
    "unit": "mEq/L",
    "min": 110,
    "max": 150,
    "placeholder": "134"
  },
  {
    "kind": "checkbox",
    "id": "dialysis",
    "label": "Dialysis ≥ 2 sessions or CRRT ≥ 24 h in past week (Cr = 4.0)"
  }
], outputLabel: "MELD-Na",  reference: """Kim et al, NEJM 2008; OPTN policy""", popular: false),
  CalculatorMeta(id: "alvarado", name: "Alvarado Score",  category: CalculatorCategoryId.gastro, description: """Probability of acute appendicitis from history, exam and laboratory findings.""", useCase: """Right lower quadrant pain triage — imaging vs surgical referral.""", tags: ["appendicitis", "surgery", "rlq"],  fields: [
  {
    "kind": "checkbox",
    "id": "migration",
    "label": "Pain migrated to right lower quadrant",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "anorexia",
    "label": "Anorexia",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "nausea",
    "label": "Nausea / vomiting",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "tenderness",
    "label": "Tenderness in right lower quadrant",
    "points": 2
  },
  {
    "kind": "checkbox",
    "id": "rebound",
    "label": "Rebound tenderness",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "fever",
    "label": "Fever ≥ 37.3 °C",
    "points": 1
  },
  {
    "kind": "checkbox",
    "id": "leuko",
    "label": "Leucocytosis ≥ 10 ×10⁹/L",
    "points": 2
  },
  {
    "kind": "checkbox",
    "id": "shift",
    "label": "Neutrophil left shift > 75%",
    "points": 1
  }
], outputLabel: "Alvarado",  reference: """Alvarado, Ann Emerg Med 1986""", popular: false),
  CalculatorMeta(id: "gcs", name: "Glasgow Coma Scale (GCS)", abbr: "GCS", category: CalculatorCategoryId.emergency, description: """Consciousness level from eye, verbal and motor responses — with coma severity bands and airway guidance.""", useCase: """Head injury triage, poisoning, encephalopathy monitoring — serial scores beat single values.""", tags: ["neuro", "coma", "head injury", "consciousness"],  fields: [
  {
    "kind": "select",
    "id": "eye",
    "label": "Eye opening (E)",
    "options": [
      {
        "value": "4",
        "label": "4 — Spontaneous"
      },
      {
        "value": "3",
        "label": "3 — To speech"
      },
      {
        "value": "2",
        "label": "2 — To pain"
      },
      {
        "value": "1",
        "label": "1 — None"
      }
    ]
  },
  {
    "kind": "select",
    "id": "verbal",
    "label": "Verbal response (V)",
    "options": [
      {
        "value": "5",
        "label": "5 — Oriented"
      },
      {
        "value": "4",
        "label": "4 — Confused conversation"
      },
      {
        "value": "3",
        "label": "3 — Inappropriate words"
      },
      {
        "value": "2",
        "label": "2 — Incomprehensible sounds"
      },
      {
        "value": "1",
        "label": "1 — None"
      }
    ]
  },
  {
    "kind": "select",
    "id": "motor",
    "label": "Motor response (M)",
    "options": [
      {
        "value": "6",
        "label": "6 — Obeys commands"
      },
      {
        "value": "5",
        "label": "5 — Localises to pain"
      },
      {
        "value": "4",
        "label": "4 — Withdraws from pain"
      },
      {
        "value": "3",
        "label": "3 — Abnormal flexion (decorticate)"
      },
      {
        "value": "2",
        "label": "2 — Abnormal extension (decerebrate)"
      },
      {
        "value": "1",
        "label": "1 — None"
      }
    ]
  }
], outputLabel: "GCS",  reference: """Teasdale & Jennett, Lancet 1974""", popular: true),
  CalculatorMeta(id: "news2", name: "NEWS2 (National Early Warning Score 2)", abbr: "NEWS2", category: CalculatorCategoryId.emergency, description: """Seven-parameter early-warning score with the RCP escalation ladder — from routine ward monitoring to emergency critical-care review.""", useCase: """Ward track-and-trigger monitoring; spotting deterioration before the arrest call.""", tags: ["early warning", "deterioration", "vitals", "monitoring", "triage"], searchAliases: ["news", "early warning", "track and trigger", "deterioration score"], fields: [
  {
    "kind": "number",
    "id": "rr",
    "label": "Respiratory rate",
    "unit": "/min",
    "min": 4,
    "max": 60,
    "placeholder": "16"
  },
  {
    "kind": "number",
    "id": "spo2",
    "label": "SpO₂ (Scale 1)",
    "unit": "%",
    "min": 50,
    "max": 100,
    "placeholder": "97"
  },
  {
    "kind": "select",
    "id": "o2",
    "label": "Supplemental oxygen",
    "options": [
      {
        "value": "no",
        "label": "No"
      },
      {
        "value": "yes",
        "label": "Yes — on O₂"
      }
    ]
  },
  {
    "kind": "number",
    "id": "temp",
    "label": "Temperature",
    "unit": "°C",
    "min": 30,
    "max": 43,
    "step": 0.1,
    "placeholder": "36.8"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 40,
    "max": 260,
    "placeholder": "118"
  },
  {
    "kind": "number",
    "id": "hr",
    "label": "Heart rate",
    "unit": "bpm",
    "min": 20,
    "max": 220,
    "placeholder": "78"
  },
  {
    "kind": "select",
    "id": "cons",
    "label": "Consciousness level (ACVPU)",
    "options": [
      {
        "value": "A",
        "label": "A — Alert"
      },
      {
        "value": "C",
        "label": "C — New confusion / delirium"
      },
      {
        "value": "V",
        "label": "V — Responds to voice"
      },
      {
        "value": "P",
        "label": "P — Responds to pain"
      },
      {
        "value": "U",
        "label": "U — Unresponsive"
      }
    ]
  }
], outputLabel: "NEWS2",  reference: """Royal College of Physicians — NEWS2, 2017""", popular: true),
  CalculatorMeta(id: "qsofa", name: "qSOFA",  category: CalculatorCategoryId.emergency, description: """Rapid bedside sepsis risk screen (respiratory rate, BP, mentation).""", useCase: """Suspected infection — escalation and lactate/culture trigger.""", tags: ["sepsis", "screening", "quick"], searchAliases: ["sofa", "sepsis screen", "bedside sepsis"], fields: [
  {
    "kind": "number",
    "id": "rr",
    "label": "Respiratory rate",
    "unit": "/min",
    "min": 4,
    "max": 80,
    "placeholder": "26"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 40,
    "max": 250,
    "placeholder": "92"
  },
  {
    "kind": "checkbox",
    "id": "altered",
    "label": "Altered mentation (GCS < 15)",
    "points": 1
  }
], outputLabel: "qSOFA",  reference: """Singer et al, JAMA 2016 (Sepsis-3)""", popular: false),
  CalculatorMeta(id: "sofa", name: "SOFA Score (Sequential Organ Failure Assessment)", abbr: "SOFA", category: CalculatorCategoryId.emergency, description: """Six-organ dysfunction score (0–24): an acute rise ≥ 2 with infection defines sepsis (Sepsis-3) and tracks ICU mortality risk.""", useCase: """ICU severity staging, sepsis definition, day-by-day trajectory monitoring.""", tags: ["icu", "sepsis", "organ failure", "mortality", "critical care"], searchAliases: ["sofa", "organ failure", "sepsis-3", "icu mortality", "organ dysfunction"], fields: [
  {
    "kind": "number",
    "id": "pfr",
    "label": "PaO₂ / FiO₂ ratio",
    "unit": "mmHg",
    "min": 20,
    "max": 600,
    "helpText": "e.g. PaO₂ 100 mmHg on FiO₂ 0.5 → 200",
    "placeholder": "400"
  },
  {
    "kind": "checkbox",
    "id": "mv",
    "label": "Mechanical ventilation / respiratory support"
  },
  {
    "kind": "number",
    "id": "plt",
    "label": "Platelets",
    "unit": "×10⁹/L",
    "min": 1,
    "max": 800,
    "placeholder": "180"
  },
  {
    "kind": "number",
    "id": "bili",
    "label": "Bilirubin",
    "unit": "mg/dL",
    "min": 0.1,
    "max": 60,
    "step": 0.1,
    "placeholder": "1.0"
  },
  {
    "kind": "select",
    "id": "cardio",
    "label": "Cardiovascular (worst support state)",
    "options": [
      {
        "value": "0",
        "label": "0 — MAP ≥ 70 mmHg, no vasoactive support"
      },
      {
        "value": "1",
        "label": "1 — MAP < 70 mmHg"
      },
      {
        "value": "2",
        "label": "2 — Dopamine ≤ 5 µg/kg/min or dobutamine (any dose)"
      },
      {
        "value": "3",
        "label": "3 — Dopamine > 5, or epi/norepi ≤ 0.1 µg/kg/min"
      },
      {
        "value": "4",
        "label": "4 — Dopamine > 15, or epi/norepi > 0.1 µg/kg/min"
      }
    ]
  },
  {
    "kind": "number",
    "id": "gcs",
    "label": "Glasgow Coma Scale",
    "min": 3,
    "max": 15,
    "placeholder": "15"
  },
  {
    "kind": "number",
    "id": "creat",
    "label": "Creatinine",
    "unit": "mg/dL",
    "min": 0.1,
    "max": 20,
    "step": 0.1,
    "placeholder": "1.0"
  }
], outputLabel: "SOFA",  reference: """Vincent et al, Intensive Care Med 1996; Sepsis-3 (Singer 2016)""", popular: true),
  CalculatorMeta(id: "sirs", name: "SIRS Criteria",  category: CalculatorCategoryId.emergency, description: """Classic four-criterion inflammatory screen — two or more meets SIRS; pair with infection suspicion and qSOFA/SOFA for sepsis staging.""", useCase: """Sepsis screening in ED/ward; inflammatory response monitoring.""", tags: ["sepsis", "inflammation", "screening", "infection"], searchAliases: ["sirs", "systemic inflammatory response", "sirs score"], fields: [
  {
    "kind": "number",
    "id": "temp",
    "label": "Temperature",
    "unit": "°C",
    "min": 30,
    "max": 43,
    "step": 0.1,
    "placeholder": "38.5"
  },
  {
    "kind": "number",
    "id": "hr",
    "label": "Heart rate",
    "unit": "bpm",
    "min": 20,
    "max": 220,
    "placeholder": "96"
  },
  {
    "kind": "number",
    "id": "rr",
    "label": "Respiratory rate",
    "unit": "/min",
    "min": 4,
    "max": 60,
    "placeholder": "22"
  },
  {
    "kind": "number",
    "id": "paco2",
    "label": "PaCO₂",
    "unit": "mmHg",
    "min": 10,
    "max": 120,
    "required": false,
    "placeholder": "optional"
  },
  {
    "kind": "number",
    "id": "wbc",
    "label": "White cell count",
    "unit": "×10⁹/L",
    "min": 0.1,
    "max": 100,
    "step": 0.1,
    "required": false,
    "placeholder": "optional"
  },
  {
    "kind": "checkbox",
    "id": "bandForms",
    "label": "> 10 % immature band forms"
  }
], outputLabel: "SIRS criteria met", outputUnit: "of 4", reference: """Bone et al, Chest 1992 (ACCP/SCCM consensus)""", popular: false),
  CalculatorMeta(id: "shockindex", name: "Shock Index",  category: CalculatorCategoryId.emergency, description: """Heart rate ÷ systolic BP — a sensitive early flag for occult hypovolaemic shock, transfusion triggers and trauma triage.""", useCase: """Haemorrhage and trauma triage; GI bleeding and septic shock monitoring.""", tags: ["shock", "trauma", "haemorrhage", "triage", "vitals"], searchAliases: ["shock index", "hr sbp ratio", "occult shock", "si score"], fields: [
  {
    "kind": "number",
    "id": "hr",
    "label": "Heart rate",
    "unit": "bpm",
    "min": 20,
    "max": 220,
    "placeholder": "112"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 40,
    "max": 250,
    "placeholder": "98"
  }
], outputLabel: "Shock index",  reference: """Allgöwer & Buri, 1967""", popular: false),
  CalculatorMeta(id: "rts", name: "Revised Trauma Score (RTS)",  category: CalculatorCategoryId.emergency, description: """Physiological trauma severity score combining coded GCS, systolic BP and respiratory rate — field triage and outcome prediction.""", useCase: """Prehospital and ED trauma triage; benchmarking against TRISS methodology.""", tags: ["trauma", "triage", "physiology", "scoring"], searchAliases: ["revised trauma score", "trauma triage score", "rts trauma"], fields: [
  {
    "kind": "number",
    "id": "gcs",
    "label": "GCS total",
    "min": 3,
    "max": 15,
    "placeholder": "14"
  },
  {
    "kind": "number",
    "id": "sbp",
    "label": "Systolic BP",
    "unit": "mmHg",
    "min": 0,
    "max": 250,
    "placeholder": "102"
  },
  {
    "kind": "number",
    "id": "rr",
    "label": "Respiratory rate",
    "unit": "/min",
    "min": 0,
    "max": 60,
    "placeholder": "18"
  }
], outputLabel: "RTS",  reference: """Champion et al, J Trauma 1989""", popular: false),
  CalculatorMeta(id: "parkland", name: "Parkland Formula (Burn Fluid Resuscitation)",  category: CalculatorCategoryId.emergency, description: """24-hour burn resuscitation volume (4 mL × kg × %TBSA) with the half-in-first-8-hours split and hourly rates.""", useCase: """Fluid planning for major burns — adults ≥ 20 % TBSA, children ≥ 10 %.""", tags: ["burns", "fluids", "resuscitation", "trauma"], searchAliases: ["parkland", "burn fluids", "burn resuscitation", "burn fluid calculator", "lactated ringers burn"], fields: [
  {
    "kind": "number",
    "id": "weight",
    "label": "Weight",
    "unit": "kg",
    "min": 1,
    "max": 300,
    "placeholder": "70"
  },
  {
    "kind": "number",
    "id": "tbsa",
    "label": "Burn surface area (TBSA)",
    "unit": "%",
    "min": 1,
    "max": 100,
    "placeholder": "25"
  },
  {
    "kind": "number",
    "id": "hoursSince",
    "label": "Hours since burn",
    "unit": "h",
    "min": 0,
    "max": 8,
    "required": false,
    "step": 0.5,
    "placeholder": "0",
    "helpText": "0 = just occurred. The 8-hour clock starts at the time of injury, not at hospital arrival."
  }
], outputLabel: "24-h fluid volume", outputUnit: "mL", reference: """Baxter, J Trauma 1974 (Parkland formula)""", popular: true),
  CalculatorMeta(id: "tbsanines", name: "TBSA — Rule of Nines",  category: CalculatorCategoryId.emergency, description: """Adult or paediatric burn surface area from body-region checkboxes (Wallace rule of nines) with severity bands and resuscitation triggers.""", useCase: """Rapid burn-size estimation at first assessment, before a formal chart.""", tags: ["burns", "tbsa", "rule of nines", "trauma", "assessment"], searchAliases: ["rule of nines", "tbsa", "burn percentage", "wallace rule", "burn area"], fields: [
  {
    "kind": "select",
    "id": "patient",
    "label": "Patient",
    "options": [
      {
        "value": "adult",
        "label": "Adult"
      },
      {
        "value": "child",
        "label": "Child / infant"
      }
    ]
  },
  {
    "kind": "checkbox",
    "id": "head",
    "label": "Head & neck"
  },
  {
    "kind": "checkbox",
    "id": "armR",
    "label": "Right arm"
  },
  {
    "kind": "checkbox",
    "id": "armL",
    "label": "Left arm"
  },
  {
    "kind": "checkbox",
    "id": "antTrunk",
    "label": "Anterior trunk"
  },
  {
    "kind": "checkbox",
    "id": "postTrunk",
    "label": "Posterior trunk"
  },
  {
    "kind": "checkbox",
    "id": "legR",
    "label": "Right leg"
  },
  {
    "kind": "checkbox",
    "id": "legL",
    "label": "Left leg"
  },
  {
    "kind": "checkbox",
    "id": "perineum",
    "label": "Perineum / genitalia"
  }
], outputLabel: "Burn TBSA", outputUnit: "%", reference: """Wallace, Lancet 1951""", popular: false),
  CalculatorMeta(id: "lundbrowder", name: "Lund & Browder Burn Chart",  category: CalculatorCategoryId.emergency, description: """Age-adjusted burn surface area chart — the head shrinks and the legs grow with age, giving more accurate TBSA than the rule of nines in children.""", useCase: """Definitive burn-size estimation, especially in children under 15 y.""", tags: ["burns", "tbsa", "lund browder", "paediatric", "chart"], searchAliases: ["lund browder", "lund and browder", "burn chart", "paediatric burn tbsa", "age adjusted tbsa"], fields: [
  {
    "kind": "number",
    "id": "age",
    "label": "Age",
    "unit": "years",
    "min": 0,
    "max": 100,
    "placeholder": "4"
  },
  {
    "kind": "checkbox",
    "id": "head",
    "label": "Head"
  },
  {
    "kind": "checkbox",
    "id": "neck",
    "label": "Neck"
  },
  {
    "kind": "checkbox",
    "id": "antTrunk",
    "label": "Anterior trunk"
  },
  {
    "kind": "checkbox",
    "id": "postTrunk",
    "label": "Posterior trunk"
  },
  {
    "kind": "checkbox",
    "id": "armR",
    "label": "Right arm (whole)"
  },
  {
    "kind": "checkbox",
    "id": "armL",
    "label": "Left arm (whole)"
  },
  {
    "kind": "checkbox",
    "id": "legR",
    "label": "Right leg (whole)"
  },
  {
    "kind": "checkbox",
    "id": "legL",
    "label": "Left leg (whole)"
  },
  {
    "kind": "checkbox",
    "id": "buttocks",
    "label": "Buttocks (both)"
  },
  {
    "kind": "checkbox",
    "id": "perineum",
    "label": "Perineum / genitalia"
  }
], outputLabel: "Burn TBSA", outputUnit: "%", reference: """Lund & Browder, Surg Gynecol Obstet 1944""", popular: false),
  CalculatorMeta(id: "drip", name: "IV Infusion & Drip Rate",  category: CalculatorCategoryId.emergency, description: """Converts volume, time and drop factor into mL/hr and drops/min for gravity sets.""", useCase: """Ward fluid administration, drug infusions without pumps.""", tags: ["infusion", "iv", "fluids", "drip"], searchAliases: ["drip rate", "infusion rate", "ml per hour", "drops per minute", "gravity set"], fields: [
  {
    "kind": "number",
    "id": "volume",
    "label": "Volume to infuse",
    "unit": "mL",
    "min": 1,
    "max": 5000,
    "placeholder": "1000"
  },
  {
    "kind": "number",
    "id": "hours",
    "label": "Infusion time",
    "unit": "hours",
    "min": 0.25,
    "max": 72,
    "step": 0.25,
    "placeholder": "8"
  },
  {
    "kind": "select",
    "id": "dropFactor",
    "label": "Drop factor (macrodrip sets)",
    "options": [
      {
        "value": "10",
        "label": "10 gtt/mL"
      },
      {
        "value": "15",
        "label": "15 gtt/mL"
      },
      {
        "value": "20",
        "label": "20 gtt/mL"
      },
      {
        "value": "60",
        "label": "60 gtt/mL (microdrip)"
      }
    ]
  }
], outputLabel: "Rate", outputUnit: "mL/hr",  popular: true),
  CalculatorMeta(id: "pedsweight", name: "Paediatric Weight Estimation",  category: CalculatorCategoryId.paediatrics, description: """Estimated weight from age using APLS, Luscombe-Owens and infant formulas.""", useCase: """Emergency weight estimation when actual weight unavailable.""", tags: ["weight", "estimation", "apls", "resus"],  fields: [
  {
    "kind": "number",
    "id": "years",
    "label": "Age (whole years)",
    "unit": "years",
    "min": 0,
    "max": 16,
    "placeholder": "4"
  },
  {
    "kind": "number",
    "id": "months",
    "label": "Extra months",
    "unit": "months (0–11)",
    "min": 0,
    "max": 11,
    "required": false,
    "placeholder": "0"
  }
], outputLabel: "Estimated weight", outputUnit: "kg",  popular: false),
  CalculatorMeta(id: "apgar", name: "APGAR Score",  category: CalculatorCategoryId.paediatrics, description: """Newborn condition at 1 / 5 / 10 minutes — resuscitation guidance from five signs.""", useCase: """Routine newborn assessment; repeat at 5 min when 1-min score is low.""", tags: ["neonate", "newborn", "delivery", "resuscitation"],  fields: [
  {
    "kind": "select",
    "id": "appearance",
    "label": "Appearance (colour)",
    "options": [
      {
        "value": "2",
        "label": "2 — Completely pink"
      },
      {
        "value": "1",
        "label": "1 — Blue extremities (acrocyanosis)"
      },
      {
        "value": "0",
        "label": "0 — Pale or blue all over"
      }
    ]
  },
  {
    "kind": "select",
    "id": "pulse",
    "label": "Pulse",
    "options": [
      {
        "value": "2",
        "label": "2 — ≥ 100 bpm"
      },
      {
        "value": "1",
        "label": "1 — < 100 bpm"
      },
      {
        "value": "0",
        "label": "0 — Absent"
      }
    ]
  },
  {
    "kind": "select",
    "id": "grimace",
    "label": "Grimace (reflex irritability)",
    "options": [
      {
        "value": "2",
        "label": "2 — Cry, cough or sneeze"
      },
      {
        "value": "1",
        "label": "1 — Grimace only"
      },
      {
        "value": "0",
        "label": "0 — No response"
      }
    ]
  },
  {
    "kind": "select",
    "id": "activity",
    "label": "Activity (muscle tone)",
    "options": [
      {
        "value": "2",
        "label": "2 — Active movement"
      },
      {
        "value": "1",
        "label": "1 — Some flexion"
      },
      {
        "value": "0",
        "label": "0 — Limp / floppy"
      }
    ]
  },
  {
    "kind": "select",
    "id": "respiration",
    "label": "Respiration",
    "options": [
      {
        "value": "2",
        "label": "2 — Strong cry, regular breathing"
      },
      {
        "value": "1",
        "label": "1 — Slow, irregular, weak cry"
      },
      {
        "value": "0",
        "label": "0 — Absent breathing"
      }
    ]
  }
], outputLabel: "APGAR",  reference: """Apgar, Curr Res Anesth Analg 1953""", popular: true),
  CalculatorMeta(id: "pedsett", name: "Paediatric ETT Size & Depth",  category: CalculatorCategoryId.paediatrics, description: """Cuffed/uncuffed endotracheal tube ID, oral insertion depth and suction catheter size.""", useCase: """Paediatric intubation preparation and bed-side checks.""", tags: ["airway", "ett", "intubation", "resus"], searchAliases: ["ett size", "endotracheal tube", "tube depth", "airway sizing", "cuffed uncuffed"], fields: [
  {
    "kind": "number",
    "id": "years",
    "label": "Age",
    "unit": "years",
    "min": 0,
    "max": 18,
    "step": 0.5,
    "placeholder": "4"
  }
], outputLabel: "Uncuffed ETT (ID)", outputUnit: "mm", reference: """APLS / PALS age-based formulas""", popular: false),
];
