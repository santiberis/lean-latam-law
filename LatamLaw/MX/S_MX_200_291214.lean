import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_200_291214

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.repealed },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.inForce },
  { id := "6", status := Status.repealed },
  { id := "7", status := Status.inForce },
  { id := "8", status := Status.inForce },
  { id := "9", status := Status.inForce },
  { id := "10", status := Status.inForce },
  { id := "11", status := Status.inForce },
  { id := "12", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "200_291214",
  title := "LEY que Establece Bases para la Ejecución en México, por el Poder Ejecutivo Federal, del Convenio Constitutivo del Banco Interamericano de Desarrollo DOF 19/12/",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_200_291214
