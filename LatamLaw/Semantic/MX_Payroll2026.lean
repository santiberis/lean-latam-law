/-!
# Mexico 2026 Monthly Payroll — Full L3 Executable Statutory Compilation (Centavos)

Machine-checked Lean 4.36.0 executable formalization (`0 sorry`, `0 native_decide`, zero Mathlib) of:
1. **RMF 2026 Anexo 8** (DOF 28-12-2025): Complete 11-bracket Monthly ISR Table in exact centavos.
2. **2026 Subsidio al Empleo** (Decreto DOF / UMA 2026): `$535.65` (`53565` centavos) monthly credit
   for monthly taxable income `≤ $11,492.66` (`1149266` centavos), non-refundable (`saturating sub`).
3. **LISR Art. 96, párrafo 1 (Exact-1-SMG Exemption):**
   > *"No se efectuará retención a las personas que en el mes únicamente perciban un salario mínimo
   > general correspondiente al área geográfica del contribuyente."*
   - 2026 Zone General (30 days × `$315.04`): `$9,451.20` (`945120` centavos) → **ISR = `$0.00`**.
   - 2026 Zone ZLFN (30 days × `$440.87`): `$13,226.10` (`1322610` centavos) → **ISR = `$0.00`**.
4. **LSS Art. 36 (Exact-1-SMG Worker IMSS Exemption):**
   > *"Corresponde al patrón pagar íntegramente la cuota señalada para los trabajadores, en los
   > casos en que éstos perciban como cuota diaria el salario mínimo."*
   - Exact 1 SMG → worker IMSS quota = **`$0.00`**; above SMG → standard statutory worker IMSS
     quota (`2.375%` base: Enfermedades y Maternidad `0.25%` + `0.375%`, Invalidez y Vida `0.625%`,
     Cesantía y Vejez `1.125%`, modeled as `2375 / 100000` of gross).

## Key Proven Results (Anti-Slop Audit Finding)
- Omitting **LISR Art. 96 párr. 1** at exact 2026 General SMG (`$9,451.20`) computes
  `rawISR = $669.30`, minus `subsidio = $535.65`, yielding a **spurious `$133.65` ISR withholding**
  — understating exact-SMG net pay by **`$133.65`** (`exact_smg_art96_omission_error_general`)!
- With Art. 96 párr. 1 + LSS Art. 36 properly enforced, earning **+$0.01** above 2026 General SMG
  (`$9,451.20 → $9,451.21`) triggers a **net-pay cliff of `-$358.10`** (`-$133.65` ISR + `-$224.46` IMSS
  minus `+$0.01` gross)!
- In the Northern Border Zone (ZLFN), earning **+$0.01** above 2026 ZLFN SMG
  (`$13,226.10 → $13,226.11`) triggers an **ISR cliff of `+$1,112.17`** (no Subsidio al Empleo above
  `$11,492.66`) and a **total net-pay drop of `-$1,426.28`**!
-/

namespace LatamLaw.Semantic.MX_Payroll2026

/-- Geographic minimum-wage zone in Mexico (CONASAMI 2026). -/
inductive WageZone where
  | general -- Rest of Mexico: $315.04/day × 30 = $9,451.20/month
  | zlfn    -- Zona Libre de la Frontera Norte: $440.87/day × 30 = $13,226.10/month
  deriving DecidableEq, Repr

/-- Exact 30-day monthly minimum wage in centavos (CONASAMI 2026). -/
def smgMonthlyCentavos : WageZone → Nat
  | .general => 945120   -- $9,451.20 (30 × $315.04)
  | .zlfn    => 1322610  -- $13,226.10 (30 × $440.87)

/-- 2026 Subsidio al Empleo monthly credit in centavos ($535.65). -/
def subsidioAmountCentavos : Nat := 53565

/-- 2026 Subsidio al Empleo monthly gross income ceiling in centavos ($11,492.66). -/
def subsidioCapCentavos : Nat := 1149266

/-- Subsidio al Empleo applicable to monthly taxable income `g` (centavos). -/
def subsidio2026 (g : Nat) : Nat :=
  if g ≤ subsidioCapCentavos then subsidioAmountCentavos else 0

/--
RMF 2026 Anexo 8 — Full 11-bracket Monthly ISR Table (centavos).
Formula: `cuotaFija + ((g - limInf) * rateBps) / 10000`, where `rateBps` is percentage × 100
(e.g. `10.88% = 1088`).
-/
def rawIsr2026 (g : Nat) : Nat :=
  if g == 0 then 0
  else if g ≤ 84459 then
    ((g - 1) * 192) / 10000
  else if g ≤ 716851 then
    1622 + ((g - 84460) * 640) / 10000
  else if g ≤ 1259802 then
    42095 + ((g - 716852) * 1088) / 10000
  else if g ≤ 1464464 then
    101168 + ((g - 1259803) * 1600) / 10000
  else if g ≤ 1753364 then
    133914 + ((g - 1464465) * 1792) / 10000
  else if g ≤ 3536283 then
    185684 + ((g - 1753365) * 2136) / 10000
  else if g ≤ 5573668 then
    566516 + ((g - 3536284) * 2352) / 10000
  else if g ≤ 10641050 then
    1045709 + ((g - 5573669) * 3000) / 10000
  else if g ≤ 14188066 then
    2565923 + ((g - 10641051) * 3200) / 10000
  else if g ≤ 42564199 then
    3700969 + ((g - 14188067) * 3400) / 10000
  else
    13348854 + ((g - 42564200) * 3500) / 10000

/-- Naive ISR withholding WITHOUT LISR Art. 96 párr. 1 exact-SMG exemption
    (common payroll bug that understates exact-SMG net pay by $133.65). -/
def isrWithoutArt96 (g : Nat) : Nat :=
  rawIsr2026 g - subsidio2026 g

/-- Exact statutory ISR withholding WITH LISR Art. 96 párr. 1 exact-1-SMG exemption.
    When `g == smgMonthlyCentavos z`, withholding is strictly `0`. -/
def isrWithholding2026 (z : WageZone) (g : Nat) : Nat :=
  if g == smgMonthlyCentavos z then 0
  else rawIsr2026 g - subsidio2026 g

/-- Worker IMSS monthly quota with LSS Art. 36 exact-1-SMG exemption.
    Exact 1 SMG: `0` (employer absorbs quota under LSS Art. 36).
    Above SMG: base worker quota `2.375%` (`2375 / 100000`) of monthly gross. -/
def workerImss2026 (z : WageZone) (g : Nat) : Nat :=
  if g == smgMonthlyCentavos z then 0
  else (g * 2375) / 100000

/-- Monthly net take-home pay in centavos (LISR Art. 96 + Subsidio 2026 + LSS Art. 36). -/
def netPay2026 (z : WageZone) (g : Nat) : Nat :=
  g - isrWithholding2026 z g - workerImss2026 z g

/-! ## Universal Arithmetic & Legal Invariants (`∀ g : Nat`) -/

/-- Exact 1 SMG in General Zone (`$9,451.20`) has strictly `0` ISR withholding (LISR Art. 96 párr. 1). -/
theorem exact_smg_zero_isr_general :
    isrWithholding2026 .general 945120 = 0 := by decide

/-- Exact 1 SMG in ZLFN (`$13,226.10`) has strictly `0` ISR withholding (LISR Art. 96 párr. 1). -/
theorem exact_smg_zero_isr_zlfn :
    isrWithholding2026 .zlfn 1322610 = 0 := by decide

/-- Exact 1 SMG in either zone has `0` ISR, `0` worker IMSS, and `netPay = gross`. -/
theorem exact_smg_full_takehome (z : WageZone) :
    isrWithholding2026 z (smgMonthlyCentavos z) = 0 ∧
    workerImss2026 z (smgMonthlyCentavos z) = 0 ∧
    netPay2026 z (smgMonthlyCentavos z) = smgMonthlyCentavos z := by
  cases z <;> decide

/-- Universal non-negativity & upper bound: ISR withholding never exceeds raw table ISR. -/
theorem isr_le_raw (z : WageZone) (g : Nat) :
    isrWithholding2026 z g ≤ rawIsr2026 g := by
  unfold isrWithholding2026
  split <;> omega

/-- Universal net-pay bound: net pay never exceeds gross pay for any income `g : Nat`. -/
theorem net_pay_le_gross (z : WageZone) (g : Nat) :
    netPay2026 z g ≤ g := by
  unfold netPay2026
  omega

/-- Universal Subsidio al Empleo ceiling: any income strictly above `$11,492.66` receives `0` subsidy. -/
theorem subsidio_zero_above_cap (g : Nat) (h : g > subsidioCapCentavos) :
    subsidio2026 g = 0 := by
  unfold subsidio2026
  split
  · omega
  · rfl

/-- Universal Art. 96 benefit: for every income `g : Nat`, enforcing LISR Art. 96 párr. 1
    never increases ISR compared to the naive formula. -/
theorem art96_never_increases_isr (z : WageZone) (g : Nat) :
    isrWithholding2026 z g ≤ isrWithoutArt96 g := by
  unfold isrWithholding2026 isrWithoutArt96
  split <;> omega

/-! ## Exact Centavo Proofs of the Art. 96 Omission Bug & Statutory Net-Pay Cliffs -/

/--
**Anti-Slop Proof (Art. 96 párr. 1 Omission Error):**
Omitting LISR Art. 96 párr. 1 at exact 2026 General SMG (`$9,451.20`) yields:
- `rawIsr2026 945120 = 66930` (`$669.30`)
- `subsidio2026 945120 = 53565` (`$535.65`)
- `isrWithoutArt96 945120 = 13365` (**`$133.65` spurious tax!**)
- `isrWithholding2026 .general 945120 = 0` (**`$0.00` statutory tax!**)
Thus omitting Art. 96 párr. 1 understates exact-SMG net pay by exactly **`$133.65`**.
-/
theorem exact_smg_art96_omission_error_general :
    rawIsr2026 945120 = 66930 ∧
    subsidio2026 945120 = 53565 ∧
    isrWithoutArt96 945120 = 13365 ∧
    isrWithholding2026 .general 945120 = 0 := by decide

/--
**True Corrected 2026 General SMG → SMG + $0.01 Net-Pay Cliff:**
- At exact SMG (`$9,451.20`): ISR = `$0.00`, IMSS = `$0.00`, Net = **`$9,451.20`**.
- At SMG + `$0.01` (`$9,451.21`): ISR = `$133.65`, IMSS = `$224.46`, Net = **`$9,093.10`**.
- A `+$0.01` raise causes take-home pay to DROP by **`$358.10`** (`945120 - 909310 = 35810`)!
-/
theorem smg_plus_one_cent_cliff_general :
    netPay2026 .general 945120 = 945120 ∧
    isrWithholding2026 .general 945121 = 13365 ∧
    workerImss2026 .general 945121 = 22446 ∧
    netPay2026 .general 945121 = 909310 ∧
    netPay2026 .general 945120 - netPay2026 .general 945121 = 35810 := by decide

/--
**True Corrected 2026 ZLFN SMG → SMG + $0.01 Net-Pay Cliff:**
- At exact ZLFN SMG (`$13,226.10`): ISR = `$0.00`, IMSS = `$0.00`, Net = **`$13,226.10`**.
- At ZLFN SMG + `$0.01` (`$13,226.11`): ISR = `$1,112.17` (no Subsidio above `$11,492.66`),
  IMSS = `$314.12`, Net = **`$11,799.82`**.
- A `+$0.01` raise in the Northern Border Zone causes take-home pay to DROP by **`$1,426.28`**!
-/
theorem smg_plus_one_cent_cliff_zlfn :
    netPay2026 .zlfn 1322610 = 1322610 ∧
    isrWithholding2026 .zlfn 1322611 = 111217 ∧
    workerImss2026 .zlfn 1322611 = 31412 ∧
    netPay2026 .zlfn 1322611 = 1179982 ∧
    netPay2026 .zlfn 1322610 - netPay2026 .zlfn 1322611 = 142628 := by decide

/--
**2026 Subsidio al Empleo Cliff (`$11,492.66 → $11,492.67`):**
Crossing the `$11,492.66` monthly cap by **+$0.01** eliminates the entire `$535.65` subsidy,
jumping ISR from `$355.76` to `$891.41` (**5,356,500% marginal tax rate** on that centavo!).
-/
theorem subsidio_cap_cliff_2026 :
    isrWithholding2026 .general 1149266 = 35576 ∧
    isrWithholding2026 .general 1149267 = 89141 ∧
    isrWithholding2026 .general 1149267 - isrWithholding2026 .general 1149266 = 53565 := by decide

end LatamLaw.Semantic.MX_Payroll2026
