import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_79

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "79",
  title := "IMPUESTO sobre Servicios Expresamente Declarados de Interés Público por Ley, en los que Intervengan Empresas Concesionarias de Bienes del Dominio Directo de la ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_79
