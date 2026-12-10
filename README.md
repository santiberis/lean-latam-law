# lean-latam-law

**The first Pan-LATAM formalization of Latin American statutory law in Lean 4.**

Formalizes **340 official statutes and 59,013 articles** across **5 Latin American countries** — **Mexico, Colombia, Chile, Argentina, and Uruguay** — in a single unified, machine-checked **Lean 4.36.0** monorepo (core Lean 4 only, zero Mathlib, zero `sorry`, zero `native_decide`), paired with **cross-border mathematical proofs of LATAM tax cliffs & export VAT traps**.

> **First on the [World Atlas of Law in Lean 4](https://lszoszk.github.io/lean-law-map/):** First formalization of **Colombia**, **Uruguay**, full **Argentina** core codes (`CCyC`, Constitution, Penal, Labor, IVA, Ganancias), and the **first Pan-LATAM unified legal verification engine**.

---

## Corpus Verified by Lean 4 (`700/700` targets green)

| Country | Official Source | Statutes | Articles | In Force | Repealed | Refs Checked | Faults Flagged |
|---|---|---:|---:|---:|---:|---:|---:|
| **Mexico (MX)** | Cámara de Diputados (`diputados.gob.mx`) | 319 | 42,078 | 38,550 | 3,528 | 5,630 | 788 |
| **Chile (CL)** | BCN LeyChile Official XML (`leychile.cl`) | 7 | 5,917 | 5,423 | 494 | 71 | 20 |
| **Argentina (AR)** | InfoLEG (`servicios.infoleg.gob.ar`) | 6 | 3,518 | 3,484 | 34 | 32 | 3 |
| **Uruguay (UY)** | IMPO (`impo.com.uy`) | 3 | 869 | 851 | 18 | 5 | 0 |
| **Colombia (CO)** | Secretaría del Senado (`secretariasenado.gov.co`) | 5 | 6,631 | 5,513 | 1,118 | 107 | 208 |
| **TOTAL (5 Countries)** | **Official Government Portals** | **340** | **59,013** | **53,821** | **5,192** | **5,845** | **1,019** |

---

## Highlighted Kernel-Verified Findings (`0 sorry`)

### 1. Cross-Border LATAM Tax Cliffs (`LatamLaw/Semantic/CrossBorderTax.lean`)
- **Mexico RESICO (LISR Arts. 113-E & 113-F):**
  - Earning **+$1 MXN** over `$300,000` jumps annual tax from `$3,000` to `$3,300` (**30,000% marginal tax rate** on that peso).
  - Earning **+$1 MXN** over `$2,500,000` jumps annual tax from `$50,000` to `$62,500` (**1,250,000% marginal tax rate** on that peso).
- **Mexico 0% IVA SaaS Export Foreign-Wire Trap (LIVA Art. 29 fr. IV(i) + RLIVA Art. 58):**
  - Proven theorem (`mx_foreign_wire_trap`): receiving payment from a Mexican domestic bank/SPEI instead of a foreign bank account automatically destroys `0%` IVA and triggers `16%` IVA.
- **Mexico 2026 SOFIPO 0% ISR Ceiling (LISR Art. 93 fr. XX):**
  - Proven exact: `5 × $42,794.64 = $213,973.20 MXN`.
- **Colombia Régimen Simple de Tributación (Estatuto Tributario Arts. 905 & 908):**
  - Proven cliff (`co_rst_15k_uvt_cliff`): crossing `15,000 UVT` by **+1 UVT** jumps annual tax from `330 UVT` to `585 UVT` (**25,500% marginal rate**).
- **Chile Régimen Pro PyME (LIR Art. 14 Letra D):**
  - Proven spike disqualification (`cl_propyme_single_year_spike_disqualifies`): even with a 3-year average under `30,000 UF`, a single year at `85,001 UF` disqualifies Pro PyME.
- **Argentina Monotributo (Ley 24.977):**
  - Proven hard exclusion boundary (`ar_monotributo_exclusion_boundary`) forcing immediate jump into 21% IVA + Ganancias.

### 2. Live Structural & Institutional Defects Caught Across LATAM (`LatamLaw/Faults/Verified.lean`)
- **30 kernel-verified fault theorems (`by decide`)** proving live statutes cite explicitly repealed (`derogado`) or non-existent articles across Mexico, Colombia, Chile, and Argentina.
- **Mexico:** `12` live articles citing explicitly repealed articles (including **LISR Art. 215 -> repealed Art. 61**, **LIEPS Art. 20 -> repealed Art. 29**, **CCF Art. 23 -> repealed Art. 435**, **CCom Art. 1466 -> repealed Art. 1444**), **`646`** live articles still naming *"Distrito Federal"* (10+ years post-CDMX reform), **`120`** still indexing fines to *"salario mínimo general vigente"* (10+ years post-UMA reform), **`7`** still granting criminal/wiretap powers to abolished **PGR** (including **CNPP Arts. 3, 291, 437**), and **LFD Art. 61-F** still carrying a chapter for **SECOFI** (dissolved 26 years ago in 2000).
- **Chile:** `13` dangling intra-law references + `7` live references to obsolete currencies (*escudos* / *sueldos vitales*).
- **Argentina:** `1` dangling intra-law reference + `2` outdated currency/entity references.

---

## Reproduce

```bash
python3 tools/build_latam.py   # Fetch official government XML/HTML/PDFs & generate Lean 4
lake build                     # Kernel-verify all 5 countries, 340 statutes & all proofs
```

## Context & Prior Art
Inspired by [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (US) and the global movement tracked on [lszoszk/lean-law-map](https://lszoszk.github.io/lean-law-map/). Built 100% from scratch under MIT license.

## Disclaimer
Formal proofs check statutory structure, cross-references, and explicit mathematical tax rules against official government texts. They are not legal advice.
