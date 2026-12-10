import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LIGIE_2022

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "LIGIE_2022",
  title := "LEY de los Impuestos Generales de Importación y de Exportación DOF 07/06/2022 Nueva modificación  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LIGIE_2022
