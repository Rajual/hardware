/// Punto único de entrada al Sistema de Diseño (*Instrumental Nativo*).
///
/// Taxonomía Atomic Design: átomos (`ds_action_button`, `ds_badge`, ...),
/// moléculas (`ds_banner`, `ds_metric_tile`, ...), organismos
/// (`challenge_card`, `permission_flow_gate`, ...) y templates
/// (`demo_scaffold`), todos en `components/`.
library;

// Componentes
export 'components/challenge_card.dart';
export 'components/code_insight_card.dart';
export 'components/demo_scaffold.dart';
export 'components/ds_action_button.dart';
export 'components/ds_axis_triplet.dart';
export 'components/ds_badge.dart';
export 'components/ds_banner.dart';
export 'components/ds_chip_selector.dart';
export 'components/ds_code_block.dart';
export 'components/ds_confirm_dialog.dart';
export 'components/ds_empty_state.dart';
export 'components/ds_eyebrow.dart';
export 'components/ds_focus_ring.dart';
export 'components/ds_hero_readout.dart';
export 'components/ds_icon_box.dart';
export 'components/ds_key_value_row.dart';
export 'components/ds_metric_tile.dart';
export 'components/ds_mission_checklist_card.dart';
export 'components/ds_progress_bar.dart';
export 'components/ds_section_card.dart';
export 'components/ds_section_header.dart';
export 'components/ds_telemetry_panel.dart';
export 'components/failure_explainer.dart';
export 'components/permission_flow_gate.dart';
export 'components/sensor_demo_widgets.dart';
// Tema y tokens
export 'theme/app_theme.dart';
export 'theme/ds_colors.dart';
export 'theme/ds_spacing.dart';
export 'theme/ds_typography.dart';
export 'theme/viz_palette.dart';
