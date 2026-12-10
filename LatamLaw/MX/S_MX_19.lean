import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_19

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "19",
  title := "LEY de Amnistía DOF 22/01/1994  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_19
