import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LOSHF

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.inForce },
  { id := "8", status := Status.inForce },
  { id := "8 BIS", status := Status.inForce },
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
  { id := "23 BIS", status := Status.repealed },
  { id := "24", status := Status.inForce },
  { id := "24 BIS", status := Status.inForce },
  { id := "24 TER", status := Status.inForce },
  { id := "24 QUÁTER", status := Status.inForce },
  { id := "25", status := Status.inForce },
  { id := "26", status := Status.inForce },
  { id := "27", status := Status.inForce },
  { id := "28", status := Status.inForce },
  { id := "29", status := Status.inForce },
  { id := "30", status := Status.inForce },
  { id := "31", status := Status.inForce },
  { id := "32", status := Status.repealed },
  { id := "33", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "LOSHF",
  title := "LEY Orgánica de Sociedad Hipotecaria Federal DOF 11/10/2001  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LOSHF
