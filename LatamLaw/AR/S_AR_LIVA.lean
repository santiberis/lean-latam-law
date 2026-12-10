import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.AR.S_AR_LIVA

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
  { id := "24", status := Status.inForce },
  { id := "43", status := Status.inForce },
  { id := "25", status := Status.inForce },
  { id := "26", status := Status.inForce },
  { id := "27", status := Status.inForce },
  { id := "28", status := Status.inForce },
  { id := "36", status := Status.inForce },
  { id := "37", status := Status.inForce },
  { id := "38", status := Status.repealed },
  { id := "39", status := Status.inForce },
  { id := "40", status := Status.repealed },
  { id := "41", status := Status.inForce },
  { id := "42", status := Status.inForce },
  { id := "44", status := Status.repealed },
  { id := "45", status := Status.inForce },
  { id := "46", status := Status.inForce },
  { id := "47", status := Status.inForce },
  { id := "48", status := Status.inForce },
  { id := "49", status := Status.repealed },
  { id := "50", status := Status.inForce },
  { id := "51", status := Status.inForce },
  { id := "52", status := Status.inForce },
  { id := "53", status := Status.inForce },
  { id := "54", status := Status.inForce },
]

def statute : Statute := {
  country := Country.AR,
  slug := "LIVA",
  title := "Ley de Impuesto al Valor Agregado (Argentina)",
  source := "https://servicios.infoleg.gob.ar/infolegInternet/anexos/40000-44999/42701/texact.htm",
  articles := articles_0
}

end LatamLaw.AR.S_AR_LIVA
