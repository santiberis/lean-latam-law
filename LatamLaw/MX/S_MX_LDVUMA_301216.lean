import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LDVUMA_301216

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "LDVUMA_301216",
  title := "LEY para Determinar el Valor de la Unidad de Medida y Actualización DOF 30/12/2016  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LDVUMA_301216
