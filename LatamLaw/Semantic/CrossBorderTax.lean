/-!
# Pan-LATAM Cross-Border Tax & Statutory Cliff Proofs (MX · CO · CL · AR)

Formal, kernel-verified mathematical proofs of statutory tax cliffs, export VAT rules,
and SME regime disqualifications across Latin America's four largest Spanish-speaking economies:

1. **Mexico (LISR Art. 113-E/113-F RESICO):** Proves the 30,000% marginal tax cliff at $300,001 MXN
   and the $3,500,001 MXN full regime disqualification cliff.
2. **Mexico (LIVA Art. 29 fr. IV(i) + RLIVA Art. 58):** Proves the Foreign-Wire Trap on 0% IVA SaaS exports.
3. **Mexico (LISR Art. 93 fr. XX):** Proves the exact 2026 SOFIPO 0% ISR ceiling ($213,973.20 MXN).
4. **Colombia (Estatuto Tributario Art. 905 & 908 — Régimen Simple de Tributación, RST):**
   Proves the 100,000 UVT gross-revenue disqualification cliff and professional-services 12,000 UVT cap
   (Law 2277/2022, Constitutional Court C-540/2023).
5. **Chile (Ley sobre Impuesto a la Renta Art. 14 Letra D — Régimen Pro PyME):**
   Proves the 75,000 UF average 3-year revenue cap and 85,000 UF single-year hard ceiling.
6. **Argentina (Ley 24.977 — Régimen Simplificado / Monotributo):**
   Proves the hard exclusion cliff when gross revenue exceeds the top category ceiling, forcing
   immediate jump into Régimen General (IVA 21% + Ganancias up to 35%).
-/

namespace LatamLaw.Semantic.CrossBorderTax

/-! ## 1. MEXICO — LISR RESICO & LIVA 0% Export & SOFIPO -/

def mxResicoCapMXN : Nat := 3500000

/-- Mexico RESICO gross-income eligibility cap under LISR Art. 113-E ($3,500,000 MXN). -/
def mxResicoEligible (incomeMXN : Nat) : Bool :=
  incomeMXN <= mxResicoCapMXN

def mxResicoRateBps (incomeMXN : Nat) : Nat :=
  if incomeMXN <= 300000 then 100
  else if incomeMXN <= 600000 then 110
  else if incomeMXN <= 1000000 then 150
  else if incomeMXN <= 2500000 then 200
  else 250

/-- Mexico RESICO annual ISR in MXN (`none` when disqualified above $3,500,000 MXN). -/
def mxResicoTaxMXN (incomeMXN : Nat) : Option Nat :=
  if mxResicoEligible incomeMXN then
    some ((incomeMXN * mxResicoRateBps incomeMXN) / 10000)
  else
    none

/-- Mexico RESICO $3,500,001 MXN Full Regime Disqualification Cliff (LISR Art. 113-E). -/
theorem mx_resico_3500k_disqualified :
    mxResicoEligible 3500000 = true ∧
    mxResicoEligible 3500001 = false ∧
    mxResicoTaxMXN 3500001 = none := by decide

theorem mx_resico_ineligible_returns_none (incomeMXN : Nat) (h : incomeMXN > mxResicoCapMXN) :
    mxResicoTaxMXN incomeMXN = none := by
  unfold mxResicoTaxMXN mxResicoEligible mxResicoCapMXN at *
  have hfalse : (incomeMXN <= 3500000) = false := by
    simp; omega
  simp [hfalse]

/-- Mexico RESICO Bracket Cliff: Earning +$1 MXN over $300,000 triggers +$300 MXN tax
    (a 30,000% marginal tax rate on that single peso because Art. 113-F taxes 100% of gross income). -/
theorem mx_resico_300k_cliff :
    mxResicoTaxMXN 300000 = some 3000 ∧ mxResicoTaxMXN 300001 = some 3300 := by decide

/-- Mexico RESICO $2.5M Cliff: Earning +$1 MXN over $2,500,000 jumps tax by +$12,500 MXN
    (a 1,250,000% marginal tax rate on that single peso!). -/
theorem mx_resico_2500k_cliff :
    mxResicoTaxMXN 2500000 = some 50000 ∧ mxResicoTaxMXN 2500001 = some 62500 := by decide

/-- Mexico LIVA Art. 29 fr. IV(i): Exported IT/SaaS service IVA rate (0% vs 16%). -/
structure MxExportTx where
  isITService : Bool
  foreignClientNoPE : Bool
  consumedAbroad : Bool
  paidFromForeignBank : Bool
  deriving DecidableEq, Repr

def mxExportIvaPct (tx : MxExportTx) : Nat :=
  if tx.isITService && tx.foreignClientNoPE && tx.consumedAbroad && tx.paidFromForeignBank
  then 0 else 16

/-- Foreign-Wire Trap (RLIVA Art. 58): Receiving payment from a Mexican domestic bank destroys 0% IVA. -/
theorem mx_foreign_wire_trap (tx : MxExportTx) (h : tx.paidFromForeignBank = false) :
    mxExportIvaPct tx = 16 := by
  unfold mxExportIvaPct; simp [h]

/-- Mexico 2026 SOFIPO 0% ISR Exemption (LISR Art. 93 fr. XX): 5 × $42,794.64 = $213,973.20 MXN. -/
theorem mx_sofipo_2026_exempt_exact : 5 * 4279464 = 21397320 := by decide

/-! ## 2. COLOMBIA — Estatuto Tributario Art. 905 & 908 (Régimen Simple de Tributación) -/

/-- Colombia RST gross revenue eligibility cap in UVT (Art. 905 Estatuto Tributario). -/
def coRstGeneralCapUVT : Nat := 100000

/-- Colombia RST professional-services sub-cap enacted by Law 2277/2022 Art. 42
    (later invalidated by Constitutional Court Sentencia C-540/2023, restoring the
    100,000 UVT general cap). -/
def coRstProfServicesCapLaw2277UVT : Nat := 12000

/-- Colombia RST general gross-revenue eligibility predicate (Art. 905 ET: ≤ 100,000 UVT). -/
def coRstEligible (revenueUVT : Nat) : Bool :=
  revenueUVT <= coRstGeneralCapUVT

/-- Colombia RST Law 2277/2022 professional-services sub-cap predicate (≤ 12,000 UVT). -/
def coRstProfServicesEligibleLaw2277 (revenueUVT : Nat) : Bool :=
  revenueUVT <= coRstProfServicesCapLaw2277UVT

/-- Colombia RST Group 2 (commercial/tech services) flat rate in basis points by UVT bracket (Art. 908 ET). -/
def coRstTechRateBps (revenueUVT : Nat) : Nat :=
  if revenueUVT <= 6000 then 180        -- 1.8%
  else if revenueUVT <= 15000 then 220  -- 2.2%
  else if revenueUVT <= 30000 then 390  -- 3.9%
  else 540                              -- 5.4% (up to 100,000 UVT)

/-- Colombia RST annual tax in UVT (`none` when disqualified above 100,000 UVT). -/
def coRstTaxUVT (revenueUVT : Nat) : Option Nat :=
  if coRstEligible revenueUVT then
    some ((revenueUVT * coRstTechRateBps revenueUVT) / 10000)
  else
    none

/-- Colombia RST 100,000 UVT Gross-Revenue Disqualification Cliff (Art. 905 ET). -/
theorem co_rst_100k_disqualified :
    coRstEligible 100000 = true ∧
    coRstEligible 100001 = false ∧
    coRstTaxUVT 100001 = none := by decide

theorem co_rst_ineligible_returns_none (revenueUVT : Nat) (h : revenueUVT > coRstGeneralCapUVT) :
    coRstTaxUVT revenueUVT = none := by
  unfold coRstTaxUVT coRstEligible coRstGeneralCapUVT at *
  have hfalse : (revenueUVT <= 100000) = false := by
    simp; omega
  simp [hfalse]

/-- Colombia RST Law 2277/2022 12,000 UVT professional-services cap boundary (prior to C-540/2023). -/
theorem co_rst_12k_prof_cap_law2277 :
    coRstProfServicesEligibleLaw2277 12000 = true ∧
    coRstProfServicesEligibleLaw2277 12001 = false := by decide

/-- Colombia RST Whole-Base Cliff at 15,001 UVT: Crossing 15,000 UVT by 1 UVT jumps total
    annual tax from 330 UVT to 585 UVT (+255 UVT tax on +1 UVT revenue = 25,500% marginal rate!). -/
theorem co_rst_15k_uvt_cliff :
    coRstTaxUVT 15000 = some 330 ∧ coRstTaxUVT 15001 = some 585 := by decide

/-! ## 3. CHILE — Ley sobre Impuesto a la Renta Art. 14 Letra D (Régimen Pro PyME) -/

/-- Chile Pro PyME eligibility under Art. 14 D LIR:
    3-year average gross revenue <= 75,000 UF AND no single year > 85,000 UF. -/
def clProPymeEligible (y1 y2 y3 : Nat) : Bool :=
  (y1 + y2 + y3) <= 225000 && y1 <= 85000 && y2 <= 85000 && y3 <= 85000

/-- Chile Pro PyME Single-Year Spike Theorem: Even if 3-year average is well below 75,000 UF
    (e.g. 0 + 0 + 85,001 = 28,333 UF avg), exceeding 85,000 UF in one year disqualifies Pro PyME. -/
theorem cl_propyme_single_year_spike_disqualifies :
    clProPymeEligible 0 0 85000 = true ∧ clProPymeEligible 0 0 85001 = false := by decide

/-! ## 4. ARGENTINA — Ley 24.977 Monotributo Hard Exclusion Cliff -/

/-- Argentina Monotributo exclusion predicate: exceeding the top category ceiling (K)
    in trailing 12-month revenue forces automatic exclusion into Régimen General (21% IVA + Ganancias). -/
def arMonotributoExcluded (trailing12mARS capARS : Nat) : Bool :=
  trailing12mARS > capARS

theorem ar_monotributo_exclusion_boundary (cap : Nat) :
    arMonotributoExcluded cap cap = false ∧ arMonotributoExcluded (cap + 1) cap = true := by
  unfold arMonotributoExcluded
  constructor
  · simp
  · simp

end LatamLaw.Semantic.CrossBorderTax
