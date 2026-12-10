import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_63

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
]

def statute : Statute := {
  country := Country.MX,
  slug := "63",
  title := "LEY de Protección al Comercio y la Inversión de Normas Extranjeras que Contravengan el Derecho Internacional DOF 23/10/1996  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_63
