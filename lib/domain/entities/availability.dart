/// Disponibilidad de un componente de hardware en la plataforma actual.
///
/// Solo existen dos estados reales: el componente funciona (`available`) o no
/// hay una implementación real para esta plataforma (`unsupported`). No hay
/// un tercer estado "simulado": la app siempre usa hardware real.
enum Availability { available, unsupported }
