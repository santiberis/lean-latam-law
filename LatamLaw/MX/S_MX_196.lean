import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_196

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "196",
  title := "LEY que Crea la Universidad del Ejército y Fuerza Aérea DOF 29/12/1975  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_196
