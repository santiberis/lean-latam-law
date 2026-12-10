import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LHHEUM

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
  slug := "LHHEUM",
  title := "LEY de los Husos Horarios en los Estados Unidos Mexicanos DOF 28/10/2022  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LHHEUM
