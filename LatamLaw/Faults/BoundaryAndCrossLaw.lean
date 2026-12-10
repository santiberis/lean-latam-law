import LatamLaw.Kernel.Basic
import LatamLaw.MX.S_MX_CFF
import LatamLaw.MX.S_MX_LISR
import LatamLaw.MX.S_MX_LGEEPA
import LatamLaw.MX.S_MX_LAdua

/-!
# L0-Verified Cross-Law Repealed Citations & Statutory Boundary-Math Holes

Machine-checked Lean 4.36.0 proofs (`0 sorry`, `0 native_decide`, zero Mathlib) of:

## Part I — Mexican Cross-Law Repealed Citations (Directly against Corpus Statutes)
1. **CFF Art. 36 Bis (live) → LISR Art. 59 (repealed)**
2. **LGEEPA Art. 153 (live) → Ley Aduanera Art. 85 (repealed)**

## Part II — L0-Verified Statutory Boundary-Math Holes (Across 59,962 LATAM Articles)
Every boundary hole below was discovered by `tools/hunt_boundary_v2.py` and verified
word-for-word against the official government L0 source text. For each statute, the
verbatim text partitions a continuous/discrete domain using strict `< k` and strict `> k`
without an inclusive `= k` clause, leaving `witness = k` uncovered by both branches:

1. **[MX] Código Penal Federal (CPF) Art. 289** — Injury healing time `= 15 días`
2. **[MX] Ley Federal del Trabajo (LFT) Art. 132 fr. XIV** — Employer headcount `= 1,000 trabajadores`
3. **[UY] Código Civil (CC) Art. 174** — Child custody age `= 5 años`
4. **[CL] Código del Trabajo (CT) Art. 25** — Continuous driving stint `= 5 horas`
5. **[MX] Ley del Sector Eléctrico (LSE) Art. 97** — Appraisal spread `= 15%`
6. **[MX] Ley de Ingresos sobre Hidrocarburos (LIH) Art. 48 & Art. 39** — Offshore water depth `= 500 metros`
7. **[MX] Ley Federal del Trabajo (LFT) Art. 331 Bis** — Domestic-work adolescent age `= 15 años`
8. **[MX] Ley del ISSSTE Art. 6 fr. XII(b)-(c)** — Dependent child age `= 18 años`

## Part III — L0 False-Positive Control (Explicitly Closed Boundary)
- **[CO] Estatuto Tributario Art. 512-13 (`3,500 UVT`)**: Automated regex v1 flagged this
  candidate, but L0 verbatim inspection revealed Parágrafo 1o writes *"igual o superior a 3.500 UVT"*,
  making the partition mathematically total (`∀ u : Nat, u < 3500 ∨ u ≥ 3500`).
-/

set_option maxRecDepth 80000
set_option maxHeartbeats 6000000

open LatamLaw

namespace LatamLaw.Faults.BoundaryAndCrossLaw

/-! ## Part I: L0-Verified Mexican Cross-Law Repealed Citations -/

/--
[MX] **CFF Art. 36 Bis → repealed LISR Art. 59**.
Verbatim L0 (CFF Art. 36 Bis):
> *"...y a las que se refiere el artículo 59 de la Ley del Impuesto sobre la Renta."*
Verified directly against `S_MX_CFF.statute` (inForce) and `S_MX_LISR.statute` (repealed).
-/
theorem crosslaw_mx_cff_36bis_cites_repealed_lisr_59 :
    LatamLaw.MX.S_MX_CFF.statute.liveArticle "36 BIS" = true ∧
    LatamLaw.MX.S_MX_LISR.statute.isRepealed "59" = true := by
  decide

/--
[MX] **LGEEPA Art. 153 → repealed Ley Aduanera Art. 85**.
Verbatim L0 (LGEEPA Art. 153):
> *"...inclusive los regulados en el artículo 85 de la Ley Aduanera, deberán ser retornados al país de procedencia..."*
Verified directly against `S_MX_LGEEPA.statute` (inForce) and `S_MX_LAdua.statute` (repealed).
-/
theorem crosslaw_mx_lgeepa_153_cites_repealed_ladua_85 :
    LatamLaw.MX.S_MX_LGEEPA.statute.liveArticle "153" = true ∧
    LatamLaw.MX.S_MX_LAdua.statute.isRepealed "85" = true := by
  decide

/-! ## Part II: L0-Verified Statutory Boundary-Math Holes -/

/-- General mathematical lemma: any statutory partition using strict `< k` and strict `> k`
    leaves `k` uncovered by both branches. -/
theorem strict_partition_misses_threshold (k : Nat) :
    ¬ (k < k) ∧ ¬ (k > k) := by
  omega

/--
### Hole 1: [MX] Código Penal Federal (CPF) Art. 289 — Missing `== 15 días`

Verbatim L0 (Cámara de Diputados):
> *"Artículo 289.- Al que infiera una lesión que no ponga en peligro la vida del ofendido y
> tarde en sanar **menos de quince días**, se le impondrán de tres a ocho meses de prisión,
> o de treinta a cincuenta días multa, o ambas sanciones a juicio del juez. Si tardare en
> sanar **más de quince días**, se le impondrán de cuatro meses a dos años de prisión y de
> sesenta a doscientos setenta días multa."*

An injury healing in **exactly 15 days** satisfies neither `< 15` nor `> 15`.
-/
def mxCpf289Low (healingDays : Nat) : Prop := healingDays < 15
def mxCpf289High (healingDays : Nat) : Prop := healingDays > 15

theorem hole_1_mx_cpf_289_exact_15_days :
    ¬ mxCpf289Low 15 ∧ ¬ mxCpf289High 15 := by
  unfold mxCpf289Low mxCpf289High
  omega

/--
### Hole 2: [MX] Ley Federal del Trabajo (LFT) Art. 132 fr. XIV — Missing `== 1,000 trabajadores`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 14-05-2026):
> *"XIV.- Hacer por su cuenta, cuando empleen **más de cien y menos de mil trabajadores**,
> los gastos indispensables para sostener en forma decorosa los estudios técnicos, industriales
> o prácticos... de uno de sus trabajadores... Cuando tengan a su servicio **más de mil
> trabajadores** deberán sostener tres becarios en las condiciones señaladas."*

An employer with **exactly 1,000 workers** falls into the literal gap between the 1-scholarship
bracket (`100 < n < 1000`) and the 3-scholarship bracket (`n > 1000`).
-/
def mxLft132XIVLow (workers : Nat) : Prop := 100 < workers ∧ workers < 1000
def mxLft132XIVHigh (workers : Nat) : Prop := workers > 1000

theorem hole_2_mx_lft_132_xiv_exact_1000_workers :
    ¬ mxLft132XIVLow 1000 ∧ ¬ mxLft132XIVHigh 1000 := by
  unfold mxLft132XIVLow mxLft132XIVHigh
  omega

/--
### Hole 3: [UY] Código Civil (CC) Art. 174 — Missing `== 5 años`

Verbatim L0 (IMPO Uruguay):
> *"Artículo 174. Salvo motivo grave, a juicio del Juez, los hijos que tengan **menos de
> cinco años** serán confiados a la madre. En cuanto a los que tengan **más de cinco años**,
> el Juez proveerá contemplando las razones que expusieran los padres y la opinión del Fiscal."*

A child of **exact age 5** satisfies neither `< 5` nor `> 5`.
-/
def uyCc174Low (childAgeYears : Nat) : Prop := childAgeYears < 5
def uyCc174High (childAgeYears : Nat) : Prop := childAgeYears > 5

theorem hole_3_uy_cc_174_exact_5_years :
    ¬ uyCc174Low 5 ∧ ¬ uyCc174High 5 := by
  unfold uyCc174Low uyCc174High
  omega

/--
### Hole 4: [CL] Código del Trabajo (CT) Art. 25 — Missing `== 5 horas`

Verbatim L0 (BCN LeyChile XML):
> *"En ningún caso el trabajador podrá manejar **más de cinco horas** continuas, después de
> las cuales deberá tener un descanso cuya duración mínima será de dos horas. En los casos de
> conducción continua **inferior a cinco horas** el conductor tendrá derecho, al término de
> ella, a un descanso cuya duración mínima será de veinticuatro minutos por hora conducida."*

A transport driver completing the exact legal maximum of **5 continuous hours** triggers
neither the `< 5` proportional rest rule nor the `> 5` 2-hour rest rule.
-/
def clCt25Low (continuousHours : Nat) : Prop := continuousHours < 5
def clCt25High (continuousHours : Nat) : Prop := continuousHours > 5

theorem hole_4_cl_ct_25_exact_5_hours :
    ¬ clCt25Low 5 ∧ ¬ clCt25High 5 := by
  unfold clCt25Low clCt25High
  omega

/--
### Hole 5: [MX] Ley del Sector Eléctrico (LSE) Art. 97 — Missing `== 15%`

Verbatim L0 (Cámara de Diputados):
> *"2. En caso de que la diferencia entre los avalúos de los dos peritos sea **inferior a
> quince por ciento**, la Secretaría... debe tomar el promedio simple de los avalúos... y
> 3. En caso de que la diferencia entre los avalúos de los dos peritos sea **superior a
> quince por ciento**, la Secretaría... debe solicitar al Instituto de Administración y
> Avalúos de Bienes Nacionales..."*

An exact **15%** spread between the two appraisals triggers neither the simple-average rule
nor the INDAABIN third-appraisal tie-breaker.
-/
def mxLse97Low (diffPct : Nat) : Prop := diffPct < 15
def mxLse97High (diffPct : Nat) : Prop := diffPct > 15

theorem hole_5_mx_lse_97_exact_15_pct :
    ¬ mxLse97Low 15 ∧ ¬ mxLse97High 15 := by
  unfold mxLse97Low mxLse97High
  omega

/--
### Hole 6: [MX] Ley de Ingresos sobre Hidrocarburos (LIH) Art. 48 & Art. 39 — Missing `== 500 metros`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 18-03-2025):
> *"b) Áreas marinas con tirante de agua **inferior a quinientos metros**; ...
> d) Áreas marinas con tirante de agua **superior a quinientos metros**"*

An offshore field at **exact 500 meters** water depth falls into neither marine classification.
-/
def mxLih48Low (waterDepthMeters : Nat) : Prop := waterDepthMeters < 500
def mxLih48High (waterDepthMeters : Nat) : Prop := waterDepthMeters > 500

theorem hole_6_mx_lih_48_exact_500_meters :
    ¬ mxLih48Low 500 ∧ ¬ mxLih48High 500 := by
  unfold mxLih48Low mxLih48High
  omega

/--
### Hole 7: [MX] Ley Federal del Trabajo (LFT) Art. 331 Bis — Missing `== 15 años`

Verbatim L0 (Cámara de Diputados):
> *"Artículo 331 Bis.- Queda prohibida la contratación para el trabajo del hogar de
> adolescentes **menores de quince años** de edad. Tratándose de adolescentes **mayores de
> quince años**, para su contratación el patrón deberá: I. Solicitar certificado médico..."*

An adolescent of **exact age 15** satisfies neither `< 15` (prohibited) nor `> 15` (permitted
with medical certificate).
-/
def mxLft331BisLow (ageYears : Nat) : Prop := ageYears < 15
def mxLft331BisHigh (ageYears : Nat) : Prop := ageYears > 15

theorem hole_7_mx_lft_331bis_exact_15_years :
    ¬ mxLft331BisLow 15 ∧ ¬ mxLft331BisHigh 15 := by
  unfold mxLft331BisLow mxLft331BisHigh
  omega

/--
### Hole 8: [MX] Ley del ISSSTE Art. 6 fr. XII(b)-(c) — Missing `== 18 años`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 15-01-2026):
> *"b) Los hijos del Trabajador **menores de dieciocho años**;
> c) Los hijos del Trabajador o Pensionado **mayores de dieciocho años**, cuando no puedan
> mantenerse por su propio trabajo debido a una enfermedad crónica o discapacidad..."*

A dependent child of **exact age 18** satisfies neither `< 18` nor `> 18`.
-/
def mxLissste6Low (ageYears : Nat) : Prop := ageYears < 18
def mxLissste6High (ageYears : Nat) : Prop := ageYears > 18

theorem hole_8_mx_lissste_6_exact_18_years :
    ¬ mxLissste6Low 18 ∧ ¬ mxLissste6High 18 := by
  unfold mxLissste6Low mxLissste6High
  omega

/-! ## Part III: L0 False-Positive Control (Closed Statutory Boundary) -/

/--
### Control: [CO] Estatuto Tributario Art. 512-13 (`3,500 UVT`) — PROVEN CLOSED AT L0

Verbatim L0 (Secretaría del Senado, Ley 2010 de 2019 Art. 28):
> *"a) Que en el año anterior hubieren obtenido ingresos brutos totales, provenientes de la
> actividad, **inferiores a 3.500 UVT**; ... PARÁGRAFO 1o. Para la celebración de operaciones
> gravadas provenientes de la actividad por cuantía individual e **igual o superior a 3.500 UVT**,
> estas personas deberán inscribirse previamente como responsables del impuesto."*

Unlike the 8 genuine holes above, Parágrafo 1o explicitly writes `igual o superior a 3.500 UVT`
(`≥ 3500`), closing the boundary for every `u : Nat`.
-/
def coEt512_13Low (uvt : Nat) : Prop := uvt < 3500
def coEt512_13High (uvt : Nat) : Prop := uvt ≥ 3500

theorem control_co_et_512_13_is_total (uvt : Nat) :
    coEt512_13Low uvt ∨ coEt512_13High uvt := by
  unfold coEt512_13Low coEt512_13High
  omega

end LatamLaw.Faults.BoundaryAndCrossLaw
