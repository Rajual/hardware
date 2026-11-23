import 'package:hardware/core/permissions/permission_state.dart';
import 'package:hardware/core/platform/availability.dart';
import 'hardware_card_model.dart';

export 'package:hardware/core/platform/availability.dart'
    show canOpenDemo, demoBlockedReason, availabilityText;

/// Longitud máxima de la etiqueta de una tarjeta (Requisitos 1.2, 18.2).
const int maxCardLabelLength = 80;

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
