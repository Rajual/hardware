import '../entities/availability.dart';
import '../entities/hardware_card_model.dart';
import '../entities/permission_state.dart';

/// Longitud máxima de la etiqueta de una tarjeta (Requisitos 1.2, 18.2).
const int maxCardLabelLength = 80;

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

/// Texto corto de permiso. Es distinto para cada estado.
String permissionText(PermissionState state) => switch (state) {
  PermissionState.granted => 'Permiso concedido',
  PermissionState.denied => 'Permiso denegado',
  PermissionState.permanentlyDenied => 'Permiso bloqueado',
  PermissionState.restricted => 'Permiso restringido',
  PermissionState.limited => 'Permiso limitado',
  PermissionState.notRequired => 'Sin permiso requerido',
};

/// Etiqueta de la tarjeta: nombre, disponibilidad y permiso, con un máximo de
/// [maxCardLabelLength] caracteres. Si no cabe, se recorta el nombre
/// conservando siempre la disponibilidad y el permiso.
String cardLabel(HardwareCardModel card) {
  final suffix =
      ', ${availabilityText(card.availability)}, '
      '${permissionText(card.permission)}';
  final room = maxCardLabelLength - suffix.length;
  var name = card.name;
  if (name.length > room) {
    name = room > 1 ? '${name.substring(0, room - 1)}…' : '';
  }
  return '$name$suffix';
}
