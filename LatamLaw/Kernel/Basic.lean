/-!
# LatamLaw Kernel: Unified Formal Verification Types for Latin American Law

The first Pan-LATAM formalization of statutory law in Lean 4 across:
- **Mexico (MX):** All 321 official federal statutes (Cámara de Diputados)
- **Colombia (CO):** Constitución Política 1991, Estatuto Tributario, Código Civil, Código de Comercio, Código Sustantivo del Trabajo, Código Penal (Secretaría del Senado)
- **Chile (CL):** Constitución Política, Código Civil, Código del Trabajo, Código Penal, Código de Comercio (BCN LeyChile Official XML)
- **Argentina (AR):** Constitución Nacional, Código Civil y Comercial (CCyC), Código Penal, Ley de Contrato de Trabajo, Ley de IVA, Ley de Impuesto a las Ganancias (InfoLEG)
- **Uruguay (UY):** Constitución de la República, Código Civil, Código Tributario, Código Penal (IMPO)

100% original Lean 4.36.0 kernel (zero Mathlib, zero `sorry`, zero `native_decide`).
-/

namespace LatamLaw

/-- Sovereign jurisdiction in the Pan-LATAM corpus. -/
inductive Country where
  | MX | CO | CL | AR | UY
  deriving DecidableEq, Repr, Inhabited

/-- Legal status of an article in the official government publication. -/
inductive Status where
  | inForce
  | repealed
  | transitory
  | unknown
  deriving DecidableEq, Repr, Inhabited

/-- A statutory article with its normalized identifier and live/repealed status. -/
structure Article where
  id : String
  status : Status
  deriving DecidableEq, Repr, Inhabited

/-- A formalized national statute or code. -/
structure Statute where
  country : Country
  slug : String
  title : String
  source : String
  articles : List Article
  deriving Repr, Inhabited

/-- Classification of structural, reference, and institutional faults. -/
inductive FaultKind where
  | danglingArticle
  | refToRepealed
  | duplicateArticle
  | outdatedEntity
  | outdatedCurrency
  | logicalContradiction
  deriving DecidableEq, Repr, Inhabited

namespace Statute

/-- Does `artId` exist in statute `s`? -/
def hasArticle (s : Statute) (artId : String) : Bool :=
  s.articles.any (fun a => a.id == artId)

/-- Does `artId` exist AND remain in force in statute `s`? -/
def liveArticle (s : Statute) (artId : String) : Bool :=
  s.articles.any (fun a => a.id == artId && a.status == Status.inForce)

/-- Does `artId` exist and carry an explicit repealed (`derogado`) marker? -/
def isRepealed (s : Statute) (artId : String) : Bool :=
  s.articles.any (fun a => a.id == artId && a.status == Status.repealed)

/-- Soundness: every live article exists in the statute. -/
theorem liveArticle_implies_hasArticle (s : Statute) (artId : String)
    (h : s.liveArticle artId = true) : s.hasArticle artId = true := by
  unfold liveArticle at h
  unfold hasArticle
  rw [List.any_eq_true] at h ⊢
  obtain ⟨a, ha, hcond⟩ := h
  refine ⟨a, ha, ?_⟩
  simp only [Bool.and_eq_true] at hcond
  exact hcond.1

/-- Soundness: every repealed article exists in the statute. -/
theorem isRepealed_implies_hasArticle (s : Statute) (artId : String)
    (h : s.isRepealed artId = true) : s.hasArticle artId = true := by
  unfold isRepealed at h
  unfold hasArticle
  rw [List.any_eq_true] at h ⊢
  obtain ⟨a, ha, hcond⟩ := h
  refine ⟨a, ha, ?_⟩
  simp only [Bool.and_eq_true] at hcond
  exact hcond.1

end Statute

end LatamLaw
