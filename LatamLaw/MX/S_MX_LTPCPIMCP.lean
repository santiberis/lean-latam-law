import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LTPCPIMCP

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
  slug := "LTPCPIMCP",
  title := "LEY para la Transparencia, Prevención y Combate de Prácticas Indebidas en Materia de Contratación de Publicidad DOF 03/06/2021 ( Declaratoria de Invalidez de la",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LTPCPIMCP
