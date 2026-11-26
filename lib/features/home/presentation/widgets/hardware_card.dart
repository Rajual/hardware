import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/permissions/permission_state.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';

import '../home_strings.dart';

/// Tarjeta de un componente del menú principal (Req. 1.2–1.4, 18.1, 18.2).
class HardwareCard extends StatelessWidget {
  const HardwareCard({required this.model, required this.onTap, super.key});

  final HardwareCardModel model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final available = model.availability == Availability.available;
    return DsHardwareCatalogCard(
      title: model.name,
      categoryLabel: componentCategoryEyebrow(model.id),
      subtitle: componentSubtitle(model.id),
      icon: componentIcon(model.id),
      availabilityLabel: availabilityText(model.availability),
      available: available,
      permissionLabel: permissionText(model.permission),
      permissionGranted: model.permission == PermissionState.granted,
      semanticLabel: cardLabel(model),
      inkWellKey: ValueKey('card_${model.id.name}'),
      hardwareInfo: model.hardwareInfo,
      hardwareInfoKey: ValueKey('card_hw_info_${model.id.name}'),
      blockedMessage: model.blockedReason ?? HomeStrings.unsupportedMessage,
      blockedMessageKey: ValueKey('card_blocked_reason_${model.id.name}'),
      errorMessage: model.error,
      onTap: onTap,
    );
  }
}
