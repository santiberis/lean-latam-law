import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.CO.S_CO_CC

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
  { id := "11", status := Status.inForce },
  { id := "12", status := Status.inForce },
  { id := "13", status := Status.repealed },
  { id := "14", status := Status.inForce },
  { id := "15", status := Status.inForce },
  { id := "16", status := Status.inForce },
  { id := "17", status := Status.inForce },
  { id := "18", status := Status.inForce },
  { id := "19", status := Status.inForce },
  { id := "20", status := Status.inForce },
  { id := "21", status := Status.inForce },
  { id := "22", status := Status.inForce },
  { id := "23", status := Status.inForce },
  { id := "24", status := Status.repealed },
  { id := "25", status := Status.inForce },
  { id := "26", status := Status.inForce },
  { id := "27", status := Status.inForce },
  { id := "28", status := Status.inForce },
  { id := "29", status := Status.inForce },
  { id := "30", status := Status.inForce },
  { id := "31", status := Status.inForce },
  { id := "32", status := Status.inForce },
]

def statute : Statute := {
  country := Country.CO,
  slug := "CC",
  title := "Código Civil de Colombia",
  source := "http://www.secretariasenado.gov.co/senado/basedoc/codigo_civil.html",
  articles := articles_0
}

end LatamLaw.CO.S_CO_CC
