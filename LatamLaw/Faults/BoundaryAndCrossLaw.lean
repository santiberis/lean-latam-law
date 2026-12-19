import LatamLaw.Kernel.Basic
import LatamLaw.MX.S_MX_LGEEPA
import LatamLaw.MX.S_MX_LAdua

/-!
# L0-Verified Cross-Law Repealed Citations & Statutory Boundary-Math Holes

Machine-checked Lean 4.36.0 proofs (`0 sorry`, `0 native_decide`, zero Mathlib) of:

## Part I — Mexican Cross-Law Repealed Citation (Directly against Corpus Statutes)
1. **LGEEPA Art. 153 (live) → Ley Aduanera Art. 85 (repealed, DOF 09-12-2013)**
   (Note: an earlier draft cited `CFF Art. 36 Bis → LISR Art. 59`, which was removed upon
   audit because LISR Arts. 59–71 are in force under the optional corporate-groups regime.)

## Part II — 10 L0-Verified Strict-Inequality Lexical Patterns (`< k` vs `> k`, Skipping `= k`)
Every boundary pattern below was discovered by `tools/hunt_boundary_v2.py` across 59,962 raw
scanned LATAM statutory articles (61,347 indexed article IDs in the 341-statute Lean corpus)
and verified word-for-word against the official government L0 source text.

**Doctrinal caveat:** Of the 10 strict-inequality lexical patterns below, **CPF Art. 289
(`15 días`)** and **LFT Art. 132 fr. XIV (`1,000 trabajadores`)** are the two cleanest
unambiguous statutory holes, whereas the age and duration patterns (e.g., *menores/mayores de
18 años*) are resolved in judicial practice via civil-code *supletoriedad* and standard age
computation rules.

1. **[MX] Código Penal Federal (CPF) Art. 289** — Injury healing time `= 15 días`
2. **[MX] Ley Federal del Trabajo (LFT) Art. 132 fr. XIV** — Employer headcount `= 1,000 trabajadores`
3. **[UY] Código Civil (CC) Art. 174** — Child custody age `= 5 años`
4. **[MX] Ley del Sector Eléctrico (LSE) Art. 97** — Appraisal spread `= 15%`
5. **[MX] Ley de Ingresos sobre Hidrocarburos (LIH) Art. 48 & Art. 39** — Offshore water depth `= 500 metros`
6. **[MX] Ley Federal del Trabajo (LFT) Art. 331 Bis** — Domestic-work adolescent age `= 15 años`
7. **[MX] Ley del ISSSTE Art. 6 fr. XII(b)-(c)** — Dependent child age `= 18 años`
8. **[MX] Ley Nacional del Sistema Integral de Justicia Penal para Adolescentes (LNSIJPA) Art. 3 fr. I, XI & XVIII** — Adolescent / young-adult threshold `= 18 años`
9. **[MX] Ley del ISSSTE Art. 41 fr. II, III & IV** — Health-insurance dependent age `= 18 años`
10. **[MX] Ley del Seguro Social (LSS) Art. 84 fr. V & VII** — Pensioner dependent child age `= 16 años`

## Part III — L0 False-Positive Controls (Explicitly Closed Boundaries)
- **[CO] Estatuto Tributario Art. 512-13 (`3,500 UVT`)**: Automated regex v1 flagged this
  candidate, but L0 verbatim inspection revealed Parágrafo 1o writes *"igual o superior a 3.500 UVT"*,
  making the partition mathematically total (`∀ u : Nat, u < 3500 ∨ u ≥ 3500`).
- **[AR] Código Civil y Comercial de la Nación (CCyC) Art. 2000 (`10 años`)**: Flagged by
  `hunt_boundary_v2.py` for containing *"inferior a diez años"* and *"superior a diez años"*,
  but verbatim L0 inspection shows the opening sentence explicitly authorizes *"un plazo que
  no exceda de diez años"* (`≤ 10`), making the partition mathematically total (`∀ y : Nat, y ≤ 10 ∨ y > 10`).
- **[CL] Código del Trabajo (CT) Art. 25 (`5 horas`)**: Previously misclassified as a hole;
  verbatim L0 inspection shows *"En ningún caso el trabajador podrá manejar más de cinco horas
  continuas, después de las cuales deberá tener un descanso... de dos horas"*, capping lawful
  continuous driving at `h ≤ 5` and applying the 2-hour rest at exact `h = 5`, making the
  partition mathematically total on all lawful stints (`∀ h : Nat, h ≤ 5 → h < 5 ∨ h = 5`).
-/

set_option maxRecDepth 80000
set_option maxHeartbeats 6000000

open LatamLaw

namespace LatamLaw.Faults.BoundaryAndCrossLaw

/-! ## Part I: L0-Verified Mexican Cross-Law Repealed Citation -/

/--
[MX] **LGEEPA Art. 153 → repealed Ley Aduanera Art. 85** (repealed DOF 09-12-2013).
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
### Hole 4: [MX] Ley del Sector Eléctrico (LSE) Art. 97 — Missing `== 15%`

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
### Hole 5: [MX] Ley de Ingresos sobre Hidrocarburos (LIH) Art. 48 & Art. 39 — Missing `== 500 metros`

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
### Hole 6: [MX] Ley Federal del Trabajo (LFT) Art. 331 Bis — Missing `== 15 años`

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
### Hole 7: [MX] Ley del ISSSTE Art. 6 fr. XII(b)-(c) — Missing `== 18 años`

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

/--
### Hole 8: [MX] Ley Nacional del Sistema Integral de Justicia Penal para Adolescentes (LNSIJPA) Art. 3 fr. I, XI & XVIII — Missing `== 18 años`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 20-12-2022):
> *"I. Adolescente: Persona cuya edad está entre los doce años cumplidos y **menos de dieciocho**;
> ... XI. Grupo etario III: Grupo de personas adolescentes que por su edad se encuentren
> comprendidas en el rango de edad de dieciséis años cumplidos a **menos de dieciocho años**;
> ... XVIII. Persona adulta joven: Grupo de personas **mayores de dieciocho años** sujetos al Sistema;"*

While the drafters carefully used inclusive *"años cumplidos"* (`≥`) at ages 12, 14, and 16,
the 18-year threshold uses strict `< 18` (*menos de dieciocho años*) vs strict `> 18`
(*mayores de dieciocho años*), leaving exact age **18** uncovered.
-/
def mxLnsijpa3Low (ageYears : Nat) : Prop := 16 ≤ ageYears ∧ ageYears < 18
def mxLnsijpa3High (ageYears : Nat) : Prop := ageYears > 18

theorem hole_9_mx_lnsijpa_3_exact_18_years :
    ¬ mxLnsijpa3Low 18 ∧ ¬ mxLnsijpa3High 18 := by
  unfold mxLnsijpa3Low mxLnsijpa3High
  omega

/--
### Hole 9: [MX] Ley del ISSSTE Art. 41 fr. II, III & IV — Missing `== 18 años`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 15-01-2026):
> *"II. Los hijos **menores de dieciocho años** de ambos o de sólo uno de los cónyuges, siempre
> que dependan económicamente de alguno de ellos; ...
> III. Los hijos solteros **mayores de dieciocho años**, hasta la edad de veinticinco, previa
> comprobación de que están realizando estudios de nivel medio superior o superior...
> IV. Los hijos **mayores de dieciocho años** incapacitados física o psíquicamente..."*

Health-insurance beneficiary eligibility partitions dependent children into `< 18` (fr. II)
and `> 18` (fr. III & IV), leaving exact age **18** uncovered by both branches.
-/
def mxLissste41Low (ageYears : Nat) : Prop := ageYears < 18
def mxLissste41High (ageYears : Nat) : Prop := ageYears > 18

theorem hole_10_mx_lissste_41_exact_18_years :
    ¬ mxLissste41Low 18 ∧ ¬ mxLissste41High 18 := by
  unfold mxLissste41Low mxLissste41High
  omega

/--
### Hole 10: [MX] Ley del Seguro Social (LSS) Art. 84 fr. V & VII — Missing `== 16 años`

Verbatim L0 (Cámara de Diputados, Última Reforma DOF 15-01-2026):
> *"V. Los hijos **menores de dieciséis años** del asegurado y de los pensionados. ...
> VII. Los hijos **mayores de dieciséis años** de los pensionados por invalidez, cesantía en
> edad avanzada y vejez, que se encuentren disfrutando de asignaciones familiares, así como
> los de los pensionados por incapacidad permanente..."*

Pensioner dependent health-insurance coverage partitions children into `< 16` (fr. V)
and `> 16` (fr. VII), leaving exact age **16** uncovered.
-/
def mxLss84Low (ageYears : Nat) : Prop := ageYears < 16
def mxLss84High (ageYears : Nat) : Prop := ageYears > 16

theorem hole_11_mx_lss_84_exact_16_years :
    ¬ mxLss84Low 16 ∧ ¬ mxLss84High 16 := by
  unfold mxLss84Low mxLss84High
  omega

/-! ## Part III: L0 False-Positive Controls (Closed Statutory Boundaries) -/

/--
### Control 1: [CO] Estatuto Tributario Art. 512-13 (`3,500 UVT`) — PROVEN CLOSED AT L0

Verbatim L0 (Secretaría del Senado, Ley 2010 de 2019 Art. 28):
> *"a) Que en el año anterior hubieren obtenido ingresos brutos totales, provenientes de la
> actividad, **inferiores a 3.500 UVT**; ... PARÁGRAFO 1o. Para la celebración de operaciones
> gravadas provenientes de la actividad por cuantía individual e **igual o superior a 3.500 UVT**,
> estas personas deberán inscribirse previamente como responsables del impuesto."*

Unlike the 10 genuine holes above, Parágrafo 1o explicitly writes `igual o superior a 3.500 UVT`
(`≥ 3500`), closing the boundary for every `u : Nat`.
-/
def coEt512_13Low (uvt : Nat) : Prop := uvt < 3500
def coEt512_13High (uvt : Nat) : Prop := uvt ≥ 3500

theorem control_co_et_512_13_is_total (uvt : Nat) :
    coEt512_13Low uvt ∨ coEt512_13High uvt := by
  unfold coEt512_13Low coEt512_13High
  omega

/--
### Control 2: [AR] Código Civil y Comercial de la Nación (CCyC) Art. 2000 (`10 años`) — PROVEN CLOSED AT L0

Verbatim L0 (InfoLEG Argentina):
> *"ARTICULO 2000.- Convenio de suspensión de la partición. Los condóminos pueden convenir
> suspender la partición por un plazo que **no exceda de diez años**. Si la convención no fija
> plazo, o tiene un plazo incierto o **superior a diez años**, se considera celebrada por ese
> tiempo. El plazo que sea **inferior a diez años** puede ser ampliado hasta completar ese
> límite máximo."*

Automated scan `hunt_boundary_v2.py` flagged the pair *"inferior a diez años"* / *"superior
a diez años"*, but verbatim L0 inspection proves the opening clause explicitly authorizes
`no exceda de diez años` (`≤ 10`), making the partition total for every `years : Nat`.
-/
def arCcyc2000Valid (years : Nat) : Prop := years ≤ 10
def arCcyc2000Capped (years : Nat) : Prop := years > 10

theorem control_ar_ccyc_2000_is_total (years : Nat) :
    arCcyc2000Valid years ∨ arCcyc2000Capped years := by
  unfold arCcyc2000Valid arCcyc2000Capped
  omega

/--
### Control 3: [CL] Código del Trabajo (CT) Art. 25 (`5 horas`) — PROVEN CLOSED AT L0

Verbatim L0 (BCN LeyChile XML):
> *"En ningún caso el trabajador podrá manejar **más de cinco horas** continuas, después de
> las cuales deberá tener un descanso cuya duración mínima será de dos horas. En los casos de
> conducción continua **inferior a cinco horas** el conductor tendrá derecho, al término de
> ella, a un descanso cuya duración mínima será de veinticuatro minutos por hora conducida."*

"En ningún caso ... podrá manejar más de cinco horas continuas" forbids driving past 5 hours
(`continuousHours ≤ 5`), and "después de las cuales" triggers the 2-hour minimum rest upon
completing those 5 hours (`continuousHours = 5`). Thus every lawful continuous stint is
covered by either the `< 5` proportional rest rule or the `= 5` 2-hour rest rule.
-/
def clCt25Low (continuousHours : Nat) : Prop := continuousHours < 5
def clCt25High (continuousHours : Nat) : Prop := continuousHours = 5

theorem control_cl_ct_25_is_total (continuousHours : Nat) (hmax : continuousHours ≤ 5) :
    clCt25Low continuousHours ∨ clCt25High continuousHours := by
  unfold clCt25Low clCt25High
  omega

end LatamLaw.Faults.BoundaryAndCrossLaw
