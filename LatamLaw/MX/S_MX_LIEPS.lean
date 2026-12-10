import LatamLaw.Kernel.Basic

open LatamLaw

namespace LatamLaw.MX.S_MX_LIEPS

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
  { id := "15-A", status := Status.inForce },
  { id := "16", status := Status.inForce },
  { id := "17", status := Status.inForce },
  { id := "18", status := Status.inForce },
  { id := "18-A", status := Status.inForce },
  { id := "18-B", status := Status.inForce },
  { id := "19", status := Status.inForce },
  { id := "19-A", status := Status.inForce },
  { id := "20", status := Status.inForce },
  { id := "20-A", status := Status.inForce },
  { id := "21", status := Status.inForce },
  { id := "22", status := Status.inForce },
  { id := "23", status := Status.inForce },
  { id := "23-B", status := Status.repealed },
  { id := "23-A", status := Status.inForce },
  { id := "24", status := Status.inForce },
  { id := "25", status := Status.inForce },
  { id := "26", status := Status.inForce },
  { id := "26-A", status := Status.inForce },
  { id := "26-B", status := Status.repealed },
  { id := "26-C", status := Status.repealed },
  { id := "26-D", status := Status.repealed },
  { id := "26-E", status := Status.repealed },
  { id := "26-F", status := Status.repealed },
  { id := "26-G", status := Status.repealed },
  { id := "26-H", status := Status.repealed },
  { id := "26-I", status := Status.repealed },
  { id := "26-J", status := Status.repealed },
  { id := "26-K", status := Status.repealed },
  { id := "26-L", status := Status.repealed },
  { id := "26-M", status := Status.repealed },
  { id := "26-N", status := Status.repealed },
  { id := "26-O", status := Status.repealed },
  { id := "26-P", status := Status.repealed },
  { id := "27", status := Status.inForce },
  { id := "28", status := Status.inForce },
  { id := "29", status := Status.repealed },
]

def statute : Statute := {
  country := Country.MX,
  slug := "LIEPS",
  title := "LEY del Impuesto Especial sobre Producción y Servicios DOF 30/12/1980  ",
  source := "diputados.gob.mx",
  articles := articles_0
}

end LatamLaw.MX.S_MX_LIEPS
