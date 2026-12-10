import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_170_171215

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
  { id := "10", status := Status.repealed },
  { id := "11", status := Status.repealed },
  { id := "12", status := Status.repealed },
  { id := "13", status := Status.repealed },
  { id := "14", status := Status.repealed },
  { id := "15", status := Status.repealed },
  { id := "16", status := Status.repealed },
  { id := "17", status := Status.repealed },
  { id := "18", status := Status.repealed },
  { id := "19", status := Status.repealed },
  { id := "20", status := Status.repealed },
]

def statute : Statute := {
  country := Country.MX,
  slug := "170_171215",
  title := "LEY Orgánica del Instituto Nacional de Antropología e Historia DOF 03/02/1939  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_170_171215
