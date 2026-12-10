import LatamLaw.Kernel.Basic
import LatamLaw.AR.S_AR_LCT
import LatamLaw.CL.S_CL_CC
import LatamLaw.CL.S_CL_CT
import LatamLaw.CL.S_CL_LIR
import LatamLaw.CO.S_CO_CC
import LatamLaw.MX.S_MX_CCF
import LatamLaw.MX.S_MX_CCom
import LatamLaw.MX.S_MX_CJM
import LatamLaw.MX.S_MX_LACP
import LatamLaw.MX.S_MX_LFCE
import LatamLaw.MX.S_MX_LFD
import LatamLaw.MX.S_MX_LFPCA
import LatamLaw.MX.S_MX_LFT
import LatamLaw.MX.S_MX_LGCS
import LatamLaw.MX.S_MX_LGDNNA
import LatamLaw.MX.S_MX_LGOAAC
import LatamLaw.MX.S_MX_LIC
import LatamLaw.MX.S_MX_LIEPS
import LatamLaw.MX.S_MX_LISR
import LatamLaw.MX.S_MX_LPAB
import LatamLaw.MX.S_MX_LSAR
import LatamLaw.MX.S_MX_LVGC

set_option maxRecDepth 80000
set_option maxHeartbeats 6000000

open LatamLaw

namespace LatamLaw.Faults.Verified

/-- [MX] CCF Art. 23 cites repealed Art. 435: s efectos a que se refiere el artículo 435 de este Código. Párrafo adicionado DOF 27-03-20 -/
theorem fault_1_MX_CCF_23_to_435 : LatamLaw.MX.S_MX_CCF.statute.isRepealed "435" = true := by decide

/-- [MX] CCF Art. 2447 cites non-existent Art. 2448-J: preferido en los términos del artículo 2448-J de este Código. Artículo reformado DOF 21-07 -/
theorem fault_2_MX_CCF_2447_to_2448_J : LatamLaw.MX.S_MX_CCF.statute.hasArticle "2448-J" = false := by decide

/-- [MX] CCom Art. 1466 cites repealed Art. 1444: ogo de pruebas prevista en el artículo 1444 de este Código. III. La consulta sobre los hon -/
theorem fault_3_MX_CCom_1466_to_1444 : LatamLaw.MX.S_MX_CCom.statute.isRepealed "1444" = true := by decide

/-- [MX] CJM Art. 201 cites repealed Art. 176: se refiere la fracción V del artículo 176 de este Código. Párrafo adicionado DOF 24-06-199 -/
theorem fault_4_MX_CJM_201_to_176 : LatamLaw.MX.S_MX_CJM.statute.isRepealed "176" = true := by decide

/-- [MX] LACP Art. 69 cites repealed Art. 77: conforme a lo señalado en el Artículo 77 de esta Ley; VII. Informar al Comité de Protecció -/
theorem fault_5_MX_LACP_69_to_77 : LatamLaw.MX.S_MX_LACP.statute.isRepealed "77" = true := by decide

/-- [MX] LIC Art. 108 cites non-existent Art. 99-A: lan con lo preceptuado por el artículo 99-A de esta Ley. Multa de 30,000 a 100,000 días de -/
theorem fault_6_MX_LIC_108_to_99_A : LatamLaw.MX.S_MX_LIC.statute.hasArticle "99-A" = false := by decide

/-- [MX] LSAR Art. 18 cites non-existent Art. 37-A: conforme a lo dispuesto en el artículo 37-A de esta Ley. Asimismo, se deberán establecer s -/
theorem fault_7_MX_LSAR_18_to_37_A : LatamLaw.MX.S_MX_LSAR.statute.hasArticle "37-A" = false := by decide

/-- [MX] LPAB Art. 80 cites repealed Art. 50: en el supuesto previsto en el artículo 50 de la presente Ley, así como aprobar la liquidac -/
theorem fault_8_MX_LPAB_80_to_50 : LatamLaw.MX.S_MX_LPAB.statute.isRepealed "50" = true := by decide

/-- [MX] LVGC Art. 59 cites repealed Art. 102: amente por lo dispuesto en el artículo 102 de esta ley. -/
theorem fault_9_MX_LVGC_59_to_102 : LatamLaw.MX.S_MX_LVGC.statute.isRepealed "102" = true := by decide

/-- [MX] LIEPS Art. 20 cites repealed Art. 29: ibuyentes a que se refiere el artículo 29 de esta Ley. Las autoridades fiscales para efect -/
theorem fault_10_MX_LIEPS_20_to_29 : LatamLaw.MX.S_MX_LIEPS.statute.isRepealed "29" = true := by decide

/-- [MX] LISR Art. 215 cites repealed Art. 61: rticipación establecida en el artículo 61 de esta Ley en sus sociedades integradas, podrá  -/
theorem fault_11_MX_LISR_215_to_61 : LatamLaw.MX.S_MX_LISR.statute.isRepealed "61" = true := by decide

/-- [MX] LFCE Art. 131 cites repealed Art. 101: onforme a lo dispuesto por el artículo 101 de esta Ley. Los Agentes Económicos tendrán der -/
theorem fault_12_MX_LFCE_131_to_101 : LatamLaw.MX.S_MX_LFCE.statute.isRepealed "101" = true := by decide

/-- [MX] LFD Art. 49 cites repealed Art. 50: adicional a que se refiere el artículo 50 de esta Ley, se destinará a la Secretaría de Hac -/
theorem fault_13_MX_LFD_49_to_50 : LatamLaw.MX.S_MX_LFD.statute.isRepealed "50" = true := by decide

/-- [MX] LFPCA Art. 52 cites non-existent Art. 5814: ormidad con lo previsto en el artículo 5814 de la presente Ley, contados a partir de que l -/
theorem fault_14_MX_LFPCA_52_to_5814 : LatamLaw.MX.S_MX_LFPCA.statute.hasArticle "5814" = false := by decide

/-- [MX] LFT Art. 811 cites repealed Art. 884: e pruebas a que se refiere el artículo 884 de esta Ley. Artículo reformado DOF 04-01-1980 -/
theorem fault_15_MX_LFT_811_to_884 : LatamLaw.MX.S_MX_LFT.statute.isRepealed "884" = true := by decide

/-- [MX] LFT Art. 899-F cites repealed Art. 707: Observar lo dispuesto por el artículo 707 de esta Ley, así como las disposiciones de la Le -/
theorem fault_16_MX_LFT_899_F_to_707 : LatamLaw.MX.S_MX_LFT.statute.isRepealed "707" = true := by decide

/-- [MX] LGCS Art. 26 cites non-existent Art. 5 BIS: os principios previstos en el artículo 5 Bis de esta Ley. Párrafo cuarto adicionado DOF 27 -/
theorem fault_17_MX_LGCS_26_to_5_BIS : LatamLaw.MX.S_MX_LGCS.statute.hasArticle "5 BIS" = false := by decide

/-- [MX] LGDNNA Art. 135 TER cites non-existent Art. 157: términos establecidos por el artículo 157 de esta Ley y responderá solidariamente para el  -/
theorem fault_18_MX_LGDNNA_135_TER_to_157 : LatamLaw.MX.S_MX_LGDNNA.statute.hasArticle "157" = false := by decide

/-- [MX] LGOAAC Art. 64 cites non-existent Art. 81-B: registro a que se refiere el artículo 81-B de esta Ley, notificará a la persona física o a -/
theorem fault_19_MX_LGOAAC_64_to_81_B : LatamLaw.MX.S_MX_LGOAAC.statute.hasArticle "81-B" = false := by decide

/-- [MX] LGOAAC Art. 81 cites non-existent Art. 81-B: onforme a lo dispuesto por el artículo 81-B de esta Ley. Para los efectos de la presente L -/
theorem fault_20_MX_LGOAAC_81_to_81_B : LatamLaw.MX.S_MX_LGOAAC.statute.hasArticle "81-B" = false := by decide

/-- [CL] CC Art. 40 TER (DEL ART. 3) cites non-existent Art. 39: º, 9º 10º, 11º, 12º y 13º del artículo 39 de esta ley; 7º El hecho de haberse cumplido con -/
theorem fault_21_CL_CC_40_TER__DEL_ART__3__to_39 : LatamLaw.CL.S_CL_CC.statute.hasArticle "39" = false := by decide

/-- [CL] CC Art. 29 (DEL ART. 8) cites non-existent Art. 70: con la multa dispuesta en el artículo 70 de esta ley. -/
theorem fault_22_CL_CC_29__DEL_ART__8__to_70 : LatamLaw.CL.S_CL_CC.statute.hasArticle "70" = false := by decide

/-- [CL] CT Art. 152 BIS J cites non-existent Art. 183-C: cida en el inciso segundo del artículo 183-C de este Código. -/
theorem fault_23_CL_CT_152_BIS_J_to_183_C : LatamLaw.CL.S_CL_CT.statute.hasArticle "183-C" = false := by decide

/-- [CL] LIR Art. 15 (DEL ART 1) cites non-existent Art. 41: da, determinado de acuerdo al artículo 41 de esta ley, la diferencia que se produzca deber -/
theorem fault_24_CL_LIR_15__DEL_ART_1__to_41 : LatamLaw.CL.S_CL_LIR.statute.hasArticle "41" = false := by decide

/-- [CL] LIR Art. 31 (DEL ART 1) cites non-existent Art. 41: da, determinado de acuerdo al artículo 41 de esta ley, la diferencia que se produzca deber -/
theorem fault_25_CL_LIR_31__DEL_ART_1__to_41 : LatamLaw.CL.S_CL_LIR.statute.hasArticle "41" = false := by decide

/-- [CL] LIR Art. 31 (DEL ART 1) cites non-existent Art. 59: ados en el inciso primero del artículo 59 de esta ley, hasta por un máximo de 4% de los in -/
theorem fault_26_CL_LIR_31__DEL_ART_1__to_59 : LatamLaw.CL.S_CL_LIR.statute.hasArticle "59" = false := by decide

/-- [CL] LIR Art. 31 (DEL ART 1) cites non-existent Art. 21: el impuesto establecido en el artículo 21 de esta ley. Asimismo, pendientes las acciones d -/
theorem fault_27_CL_LIR_31__DEL_ART_1__to_21 : LatamLaw.CL.S_CL_LIR.statute.hasArticle "21" = false := by decide

/-- [CL] LIR Art. 31 (DEL ART 1) cites non-existent Art. 21: el impuesto establecido en el artículo 21 de esta ley. Las mismas reglas anteriores se apl -/
theorem fault_28_CL_LIR_31__DEL_ART_1__to_21 : LatamLaw.CL.S_CL_LIR.statute.hasArticle "21" = false := by decide

/-- [CO] CC Art. 166 cites repealed Art. 155: ujeto a las restricciones del artículo 155 de este código. Los cónyuges al expresar su mut -/
theorem fault_29_CO_CC_166_to_155 : LatamLaw.CO.S_CO_CC.statute.isRepealed "155" = true := by decide

/-- [AR] LCT Art. 47 cites non-existent Art. 101: n la modalidad prevista en el artículo 101 de esta ley, se entenderá reservada al delegado -/
theorem fault_30_AR_LCT_47_to_101 : LatamLaw.AR.S_AR_LCT.statute.hasArticle "101" = false := by decide

end LatamLaw.Faults.Verified
