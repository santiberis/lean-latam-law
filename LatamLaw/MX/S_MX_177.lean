import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_177

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.inForce },
  { id := "8", status := Status.inForce },
  { id := "9", status := Status.inForce },
  { id := "10", status := Status.inForce },
  { id := "11", status := Status.inForce },
  { id := "12", status := Status.inForce },
  { id := "13", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "177",
  title := "LEY para el Diálogo, la Conciliación y la Paz Digna en Chiapas DOF 11/03/1995  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_177
