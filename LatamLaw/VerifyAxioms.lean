import LatamLaw.Faults.BoundaryAndCrossLaw
import LatamLaw.Semantic.MX_Payroll2026
import LatamLaw.Semantic.CrossBorderTax

/-!
# Trusted Computing Base (TCB) Axiom Audit

Runs Lean's kernel `#print axioms` command on headline boundary-hole,
negative-control, cross-law citation, cross-border tax, and `MX_Payroll2026`
theorems in `lean-latam-law` to certify that NO theorem depends on `sorryAx`,
`Lean.ofReduceBool`, `Lean.trustCompiler`, or any custom axioms.

Run via:
```bash
lake env lean LatamLaw/VerifyAxioms.lean
```
-/

#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.crosslaw_mx_cff_36bis_cites_repealed_lisr_59
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.crosslaw_mx_lgeepa_153_cites_repealed_ladua_85
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.strict_partition_misses_threshold
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.hole_1_mx_cpf_289_exact_15_days
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.hole_2_mx_lft_132_xiv_exact_1000_workers
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.control_co_et_512_13_is_total
#print axioms LatamLaw.Faults.BoundaryAndCrossLaw.control_ar_ccyc_2000_is_total
#print axioms LatamLaw.Semantic.MX_Payroll2026.exact_smg_art96_omission_error_general
#print axioms LatamLaw.Semantic.MX_Payroll2026.smg_plus_one_cent_cliff_general
#print axioms LatamLaw.Semantic.MX_Payroll2026.smg_plus_one_cent_cliff_zlfn
#print axioms LatamLaw.Semantic.MX_Payroll2026.subsidio_cap_cliff_2026
#print axioms LatamLaw.Semantic.MX_Payroll2026.net_pay_le_gross
#print axioms LatamLaw.Semantic.CrossBorderTax.mx_foreign_wire_trap
