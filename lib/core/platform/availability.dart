/// Disponibilidad de un componente de hardware en la plataforma actual.
///
/// Solo existen dos estados reales: el componente funciona (`available`) o no
/// hay una implementación real para esta plataforma (`unsupported`). No hay
/// un tercer estado "simulado": la app siempre usa hardware real.
enum Availability { available, unsupported }

/// Una demo se puede abrir solo si el componente está disponible
/// (Requisitos 1.3, 1.4, 17.4).
bool canOpenDemo(Availability availability) =>
    availability == Availability.available;

/// Motivo (no vacío) por el que una demo no se abre; `null` si se puede abrir.
String? demoBlockedReason(Availability availability) =>
    canOpenDemo(availability)
        ? null
        : 'Componente no soportado en esta plataforma';

/// Texto corto de disponibilidad.
String availabilityText(Availability availability) => switch (availability) {
  Availability.available => 'Disponible',
  Availability.unsupported => 'No soportado',
};
