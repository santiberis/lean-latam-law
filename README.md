# lean-latam-law `v2.0`

**The first Pan-LATAM formalization of Latin American statutory law in Lean 4 — with a Live Daily DOF Reform Linter, 11 L0-verified statutory boundary-math holes, cross-law repealed-citation proofs, and a full L3 executable 2026 Mexican Payroll engine.**

Formalizes **341 official statutes and 61,347 indexed article IDs** (`59,013` across the initial 340 statutes + `2,334` in Uruguay's `S_UY_CC.lean`; `59,962` raw text-scanned articles in `hunt_boundary_v2.py`) across **5 Latin American countries** — **Mexico, Colombia, Chile, Argentina, and Uruguay** — in a single unified, machine-checked **Lean 4.36.0** monorepo (**100% original MIT**, core Lean 4 only, **zero Mathlib**, **zero `sorry`**, **zero `native_decide`**, **65 theorems**).

> **Interactive Showcase:** [santiberis.github.io/lean-latam-law](https://santiberis.github.io/lean-latam-law/) · **World Atlas:** First formalization of **Colombia**, **Uruguay**, full **Argentina** core codes (`CCyC`, Constitution, Penal, Labor, IVA, Ganancias), and the **first Pan-LATAM unified legal verification engine**.

---

## Formalization Scope: L0–L4 Ladder & Anti-Slop Guarantee

Evaluated against Michael Bommarito's **L0–L4 legal formalization taxonomy** (`compiling-the-law`), this compendium separates verifiable statutory structure and executable rules from judicial interpretation:

- **L0 (Official Source Provenance):** Verbatim verification against official government gazettes and portals, paired with formal negative controls rejecting regex false positives.
- **L1 (Statutory Graph & Live CI):** Cross-law citation auditing and a live daily DOF Reform Linter watching 321 Mexican federal statutes (`lean-latam-law`).
- **L2 (Typed Thresholds & Comparators):** 11 L0-verified strict-inequality statutory boundary holes (`< k` vs `> k`, omitting `== k`) (`lean-latam-law`).
- **L3 (Executable Statutory Rules & State Machines):** Executable 2026 MX Payroll (`lean-latam-law`), SAT RMF 2026 vs. LISR/CFF normative hierarchy (`lean-rmf-sat-mx`), 6-chapter USMCA/T-MEC trade rules (`lean-usmca`), 35-state OAS constitutional amendment and term-limit state machines (`godel-americas`), and a Paraconsistent + Bitemporal + Defeasible Legal DSL (`lean-lex` — Belnap-Dunn 4-valued `non_explosion`, two-clock `ex tunc`/`ex nunc` + retrospective cures, `lex superior` / `specialis` / `posterior`).
- **L4 (Disputed Facts & Judicial Weight — Explicit Non-Claim):** No compiler settles L4. None of these repositories claim to formalize ambiguous natural-language prose, resolve evidentiary disputes, or replace courts; every theorem proves properties of an explicit, inspectable mathematical specification.

**Zero-Red-Flag Kernel Guarantee:** Core Lean `4.36.0`, zero Mathlib, `0 sorry`, `0 native_decide`, and `0` custom axioms.

### 5-Repo Formal Law Compendium

| Repository | Bommarito Levels | Scope | Status |
| --- | --- | --- | --- |
| [`lean-latam-law`](https://github.com/santiberis/lean-latam-law) | L0, L1, L2, L3 | 341 LATAM statutes (61,347 indexed article IDs), live daily DOF Reform Linter, 11 L0 boundary patterns, 2026 MX Payroll | Public (this repo) |
| [`godel-americas`](https://github.com/santiberis/godel-americas) | L3 | 35-state OAS constitutional amendment, supermajority quorums & term-limit state machines | Public |
| [`lean-usmca`](https://github.com/santiberis/lean-usmca) | L3 | 6-chapter USMCA / T-MEC trade treaty enforcement engine | Public |
| `lean-rmf-sat-mx` | L3 | SAT RMF 2026 vs. LISR/LIVA/CFF ultra-vires hierarchy, RESICO lumpiness & CSD/CFDI state machines | Companion module |
| `lean-lex` | L3 (Meta-Logic) | Paraconsistent (Belnap-Dunn `non_explosion`), bitemporal (`ex tunc`/`ex nunc`), defeasible legal DSL | Companion module |

---

## Corpus Verified by Lean 4 (`65` theorems · `0 sorry`)

| Country | Official Source | Statutes | Indexed Article IDs | In Force | Repealed | Refs Checked | Faults Flagged |
|---|---|---:|---:|---:|---:|---:|---:|
| **Mexico (MX)** | Cámara de Diputados (`diputados.gob.mx`) | 319 | 42,078 | 38,550 | 3,528 | 5,630 | 790 |
| **Colombia (CO)** | Secretaría del Senado (`secretariasenado.gov.co`) | 5 | 6,631 | 5,513 | 1,118 | 107 | 208 |
| **Chile (CL)** | BCN LeyChile Official XML (`leychile.cl`) | 7 | 5,917 | 5,423 | 494 | 71 | 20 |
| **Argentina (AR)** | InfoLEG (`servicios.infoleg.gob.ar`) | 6 | 3,518 | 3,484 | 34 | 32 | 3 |
| **Uruguay (UY)** | IMPO (`impo.com.uy`) | 4 | 3,203 | 3,108 | 95 | 5 | 0 |
| **TOTAL (5 Countries)** | **Official Government Portals** | **341** | **61,347** | **56,078** | **5,269** | **5,845 + 897 cross-law** | **1,021** |

*Count reconciliation:* `61,347` is the exact total of indexed `{ id := ... }` article entries across all 341 Lean statute modules (`59,013` across the initial 340 modules + `2,334` in `LatamLaw/UY/S_UY_CC.lean`); `59,962` is the raw text-scanned article count reported by `tools/hunt_boundary_v2.py` over the downloaded source texts.

---

## v2.0 Highlights (`65` Machine-Checked Theorems + Live Daily DOF Reform Linter)

### 0. Live Daily DOF Reform Linter (`.github/workflows/dof-daily-linter.yml` + `tools/dof_daily_lint.py`)
Automated daily CI watchdog (`13:00 UTC` / `07:00 CST` + `workflow_dispatch`) monitoring all **321 Mexican federal statutes** on `diputados.gob.mx/LeyesBiblio/index.htm` against `data/mx_reform_snapshot.json`:
- Detects any federal statute whose `Última Reforma` DOF date changed overnight.
- Downloads the official updated PDF, extracts text via `pdftotext`, and checks for **intra-law broken references** (`danglingArticle` / `refToRepealed`), **outdated entities/currency** (`Distrito Federal`, PGR, SECOFI, SMG), and **strict-inequality boundary holes** (`< X` vs `> X`, skipping `== X`).
- Writes a Markdown audit report (`results/dof_lint_report.md`) and **automatically opens a GitHub Issue** whenever a newly reformed Mexican federal statute contains a broken reference or boundary-math hole.
- Dry-run on any statute anytime: `python3 tools/dof_daily_lint.py --test-slug LISR` (live `LISR DOF 13/11/2026`: `242` articles, `354` refs checked, `1` `refToRepealed` (`Art. 215 -> Art. 61`), `3` `Distrito Federal` entities).

### 1. L3 Executable 2026 Mexican Monthly Payroll (`LatamLaw/Semantic/MX_Payroll2026.lean`)
Full centavo-exact compilation of **RMF 2026 Anexo 8** (all 11 brackets) + **2026 Subsidio al Empleo** (`$535.65` up to `$11,492.66/mo`) + **LISR Art. 96 párr. 1 exact-1-SMG withholding exemption** + **LSS Art. 36 exact-1-SMG worker IMSS exemption**:
- **Anti-Slop Proof (`exact_smg_art96_omission_error_general`):** Omitting LISR Art. 96 párr. 1 at 2026 General SMG (`$9,451.20/mo`) computes `rawISR = $669.30` minus `subsidio = $535.65` = **`$133.65` spurious tax**, understating exact-SMG net pay by `$133.65`.
- **True General SMG → SMG + `$0.01` Net-Pay Cliff (`smg_plus_one_cent_cliff_general`):** Earning `+$0.01` over `$9,451.20` drops monthly take-home pay from `$9,451.20` to `$9,093.10` (**`-$358.10` cliff**).
- **True ZLFN SMG → SMG + `$0.01` Net-Pay Cliff (`smg_plus_one_cent_cliff_zlfn`):** Earning `+$0.01` over `$13,226.10` drops monthly take-home pay from `$13,226.10` to `$11,799.82` (**`-$1,426.28` cliff**).
- **Subsidio al Empleo Cliff (`subsidio_cap_cliff_2026`):** Crossing `$11,492.66` by `+$0.01` jumps ISR by **`+$535.65`** (`5,356,500%` marginal rate).
- **Universal Invariants (`∀ g : Nat`):** `isr_le_raw`, `net_pay_le_gross`, `subsidio_zero_above_cap`, `art96_never_increases_isr`, `exact_smg_full_takehome`.

### 2. L0-Verified Boundary-Math Holes & Cross-Law Repealed Citation (`LatamLaw/Faults/BoundaryAndCrossLaw.lean`)
Scanned **59,962** raw LATAM statutory articles (`tools/hunt_boundary_v2.py`; `61,347` indexed article IDs across the 341 Lean statute modules) and audited every candidate word-for-word against the official L0 government text:
- **Verified Mexican Cross-Law Repealed Citation (`by decide` directly against corpus statutes):**
  - `crosslaw_mx_lgeepa_153_cites_repealed_ladua_85`: **LGEEPA Art. 153 (live) → Ley Aduanera Art. 85 (repealed, DOF 09-12-2013)**
- **11 L0-Verified Strict-Inequality Boundary Patterns (`< k` vs `> k`, missing `== k`, proven `¬ low k ∧ ¬ high k`):**
  > **Doctrinal nuance:** Of these 11 lexical strict-inequality patterns, **CPF Art. 289 (`15 días`)** and **LFT Art. 132 fr. XIV (`1,000 trabajadores`)** are the two cleanest unambiguous statutory holes; the age and duration patterns below are resolved in practice by civil-code *supletoriedad* and standard age/time computation rules.
  1. **[MX] Código Penal Federal Art. 289** — Injury healing time `== 15 días` (*menos de quince días* vs *más de quince días*)
  2. **[MX] Ley Federal del Trabajo Art. 132 fr. XIV** — Employer headcount `== 1,000 trabajadores` (*más de cien y menos de mil* vs *más de mil*)
  3. **[UY] Código Civil Art. 174** — Child custody age `== 5 años` (*menos de cinco años* vs *más de cinco años*)
  4. **[CL] Código del Trabajo Art. 25** — Continuous driving stint `== 5 horas` (*inferior a cinco horas* vs *más de cinco horas*)
  5. **[MX] Ley del Sector Eléctrico Art. 97** — Appraisal spread `== 15%` (*inferior a quince por ciento* vs *superior a quince por ciento*)
  6. **[MX] Ley de Ingresos sobre Hidrocarburos Arts. 48 & 39** — Offshore water depth `== 500 metros` (*inferior a quinientos metros* vs *superior a quinientos metros*)
  7. **[MX] Ley Federal del Trabajo Art. 331 Bis** — Domestic-work adolescent age `== 15 años` (*menores de quince años* vs *mayores de quince años*)
  8. **[MX] Ley del ISSSTE Art. 6 fr. XII(b)-(c)** — Dependent child age `== 18 años` (*menores de dieciocho años* vs *mayores de dieciocho años*)
  9. **[MX] LNSIJPA Art. 3 fr. I, XI & XVIII** — Adolescent / young-adult age `== 18 años` (*menos de dieciocho años* vs *mayores de dieciocho años*)
  10. **[MX] Ley del ISSSTE Art. 41 fr. II, III & IV** — Health-insurance dependent age `== 18 años` (*menores de dieciocho años* vs *mayores de dieciocho años*)
  11. **[MX] Ley del Seguro Social Art. 84 fr. V & VII** — Pensioner dependent child age `== 16 años` (*menores de dieciséis años* vs *mayores de dieciséis años*)
- **2 L0 False-Positive Controls:**
  - `control_co_et_512_13_is_total`: Colombia **ET Art. 512-13** (`3,500 UVT`) — flagged by v1 regex, proven closed at L0 (*"igual o superior a 3.500 UVT"*, `∀ u : Nat, u < 3500 ∨ u ≥ 3500`).
  - `control_ar_ccyc_2000_is_total`: Argentina **CCyC Art. 2000** (`10 años`) — flagged by v2 regex, proven closed at L0 (*"un plazo que no exceda de diez años"*, `∀ y : Nat, y ≤ 10 ∨ y > 10`).

### 3. Cross-Border LATAM Tax Cliffs (`LatamLaw/Semantic/CrossBorderTax.lean`)
- **Mexico RESICO (LISR Arts. 113-E & 113-F):** `+$1` over `$300,000` triggers `+$300` tax (`30,000%`); `+$1` over `$2,500,000` triggers `+$12,500` tax (`1,250,000%`).
- **Mexico 0% IVA SaaS Export Foreign-Wire Trap (LIVA Art. 29 fr. IV(i) + RLIVA Art. 58):** Domestic SPEI payment automatically triggers `16%` IVA (`mx_foreign_wire_trap`).
- **Mexico 2026 SOFIPO 0% ISR Ceiling (LISR Art. 93 fr. XX):** Exact `5 × $42,794.64 = $213,973.20 MXN`.
- **Colombia RST (ET Arts. 905 & 908):** Crossing `15,000 UVT` by `+1 UVT` jumps tax from `330` to `585 UVT` (`25,500%` marginal rate).
- **Chile Pro PyME (LIR Art. 14 Letra D):** Single-year spike to `85,001 UF` disqualifies even with `< 30,000 UF` 3-year average.
- **Argentina Monotributo (Ley 24.977):** Hard exclusion cliff into Régimen General (`21%` IVA + Ganancias).

### 4. Intra-Law Structural & Institutional Faults (`LatamLaw/Faults/Verified.lean`)
- **30 kernel-verified fault theorems (`by decide`)** proving live statutes cite explicitly repealed (`derogado`) or non-existent articles across Mexico, Colombia, Chile, and Argentina.

---

## Kernel TCB Audit (`#print axioms`)

Running `lake env lean LatamLaw/VerifyAxioms.lean` produces the following verbatim Lean 4.36.0 kernel output — **zero `sorryAx`, zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`, zero custom axioms**:

```text
'LatamLaw.Faults.BoundaryAndCrossLaw.crosslaw_mx_lgeepa_153_cites_repealed_ladua_85' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'LatamLaw.Faults.BoundaryAndCrossLaw.strict_partition_misses_threshold' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'LatamLaw.Faults.BoundaryAndCrossLaw.hole_1_mx_cpf_289_exact_15_days' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'LatamLaw.Faults.BoundaryAndCrossLaw.hole_2_mx_lft_132_xiv_exact_1000_workers' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'LatamLaw.Faults.BoundaryAndCrossLaw.control_co_et_512_13_is_total' depends on axioms: [propext, Quot.sound]
'LatamLaw.Faults.BoundaryAndCrossLaw.control_ar_ccyc_2000_is_total' depends on axioms: [propext, Quot.sound]
'LatamLaw.Semantic.MX_Payroll2026.exact_smg_art96_omission_error_general' does not depend on any axioms
'LatamLaw.Semantic.MX_Payroll2026.smg_plus_one_cent_cliff_general' does not depend on any axioms
'LatamLaw.Semantic.MX_Payroll2026.smg_plus_one_cent_cliff_zlfn' does not depend on any axioms
'LatamLaw.Semantic.MX_Payroll2026.subsidio_cap_cliff_2026' does not depend on any axioms
'LatamLaw.Semantic.MX_Payroll2026.net_pay_le_gross' depends on axioms: [propext, Quot.sound]
'LatamLaw.Semantic.CrossBorderTax.mx_foreign_wire_trap' depends on axioms: [propext]
```

## Reproduce

```bash
python3 tools/build_latam.py                      # Fetch official government XML/HTML/PDFs & generate Lean 4
python3 tools/hunt_boundary_v2.py                 # Scan all 59,962 LATAM articles for boundary-math holes
python3 tools/hunt_crosslaw_mx.py                 # Verify Mexican cross-law citation graph
python3 tools/dof_daily_lint.py --test-slug LISR  # Live DOF Reform Linter dry-run on diputados.gob.mx
lake build                                        # Kernel-verify all 5 countries, 341 statutes & 65 proofs
lake env lean LatamLaw/VerifyAxioms.lean          # Machine-checked #print axioms TCB audit
```

## Context & Prior Art
Inspired by [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (US) and the global movement tracked on [lszoszk/lean-law-map](https://lszoszk.github.io/lean-law-map/). Built 100% from scratch under MIT license.

## Disclaimer
Formal proofs check statutory structure, cross-references, and explicit mathematical tax/payroll rules against official government texts. They are not legal advice.
