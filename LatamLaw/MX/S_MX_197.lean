import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_197

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.repealed },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.repealed },
  { id := "8", status := Status.inForce },
  { id := "9", status := Status.inForce },
  { id := "10", status := Status.inForce },
  { id := "11", status := Status.inForce },
  { id := "12", status := Status.inForce },
  { id := "13", status := Status.inForce },
  { id := "14", status := Status.inForce },
  { id := "15", status := Status.inForce },
  { id := "16", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "197",
  title := "LEY que Declara Reservas Mineras Nacionales los Yacimientos de Uranio, Torio y las demás Substancias de las cuales se Obtengan Isótopos Hendibles que puedan Pro",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_197
