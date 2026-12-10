import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LCCAIF

private def articles_0 : List Article := [
  { id := "1", status := Status.inForce },
  { id := "2", status := Status.inForce },
  { id := "3", status := Status.inForce },
  { id := "4", status := Status.inForce },
  { id := "5", status := Status.repealed },
  { id := "6", status := Status.inForce },
  { id := "7", status := Status.inForce },
  { id := "8", status := Status.repealed },
  { id := "9", status := Status.inForce },
  { id := "10", status := Status.inForce },
  { id := "11", status := Status.inForce },
]

def statute : Statute := {
  country := Country.MX,
  slug := "LCCAIF",
  title := "LEY que Establece Bases para la Ejecución en México, por el Poder Ejecutivo Federal, del Convenio Constitutivo de la Asociación Internacional de Fomento DOF 31/",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LCCAIF
