import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_75_100619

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
  { id := "10 BIS", status := Status.repealed },
  { id := "11", status := Status.repealed },
  { id := "12", status := Status.repealed },
  { id := "13", status := Status.inForce },
  { id := "14", status := Status.inForce },
  { id := "15", status := Status.inForce },
  { id := "16", status := Status.inForce },
  { id := "17", status := Status.inForce },
  { id := "18", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "75_100619",
  title := "LEY del Diario Oficial de la Federación y Gacetas Gubernamentales DOF 24/12/1986  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_75_100619
