import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_35

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "2 BIS", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.inForce },
  { id := "8", status := Status.inForce },
  { id := "8 BIS", status := Status.inForce },
  { id := "9", status := Status.inForce },
  { id := "9 BIS", status := Status.inForce },
  { id := "10", status := Status.inForce },
  { id := "11", status := Status.inForce },
  { id := "12", status := Status.inForce },
  { id := "13", status := Status.inForce },
  { id := "14", status := Status.inForce },
  { id := "15", status := Status.inForce },
  { id := "16", status := Status.inForce },
  { id := "17", status := Status.inForce },
  { id := "18", status := Status.inForce },
  { id := "19", status := Status.inForce },
  { id := "20", status := Status.inForce },
  { id := "20 BIS", status := Status.inForce },
  { id := "21", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "35",
  title := "LEY de Expropiación DOF 25/11/1936  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_35
