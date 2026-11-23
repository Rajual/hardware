/// Sistema de Diseño de la aplicación (Atomic Design).
///
/// Niveles:
/// - **Theme**: `AppTheme`, `HighContrastController`, `VizPalette`, `contrastRatio`
/// - **Tokens**: `DsSpacing`, `DsRadius`, `DsSemanticColors`, `DsTypography`
/// - **Átomos**: `DsBadge`, `DsIconBox`, `DsEyebrow`, `DsSectionHeader`,
///   `DsActionButton`, `DsProgressBar`, `DsLiveIndicator`, `FocusRing`
/// - **Moléculas**: `DsBanner`, `DsMetricTile`, `DsKeyValueRow`,
///   `DsHeroReadout`, `DsAxisTriplet`, `DsCodeBlock`, `DsChipSelector`,
///   `DsLabeledSlider`, `DsEmptyState`, `showDsConfirmDialog`, `Legend`,
///   `SensorRateSelector`, `SensorErrorBanner`, `SensorAxisRow`,
///   `DialogoJustificacion`, `showDialogoJustificacion`
/// - **Organismos**: `DsSectionCard`, `DsHardwareCatalogCard`,
///   `DsTelemetryPanel`, `DsMissionChecklistCard`, `DsCodeInsightPanel`,
///   `CodeInsightCard`, `DsFailureCard`, `FailureExplainer`,
///   `DsPermissionStatusList`, `DsDeviceSummaryHeader`, `LiveChart`,
///   `LiveChartPainter`, `ExplanationPanel`, `ChallengeCard`,
///   `PermissionFlowGate`
/// - **Templates**: `DsCatalogTemplate`, `DsSensorLabTemplate`,
///   `DsActionDemoTemplate`, `DsReferenceTemplate`, `DemoScaffold`,
///   `InteractiveDemoTemplate`, `TheoryPage`
library;

export 'atoms/ds_action_button.dart';
export 'atoms/ds_badge.dart';
export 'atoms/ds_eyebrow.dart';
export 'atoms/ds_focus_ring.dart';
export 'atoms/ds_icon_box.dart';
export 'atoms/ds_live_indicator.dart';
export 'atoms/ds_progress_bar.dart';
export 'atoms/ds_section_header.dart';
export 'molecules/dialogo_justificacion.dart';
export 'molecules/ds_axis_triplet.dart';
export 'molecules/ds_banner.dart';
export 'molecules/ds_chip_selector.dart';
export 'molecules/ds_code_block.dart';
export 'molecules/ds_confirm_dialog.dart';
export 'molecules/ds_empty_state.dart';
export 'molecules/ds_hero_readout.dart';
export 'molecules/ds_key_value_row.dart';
export 'molecules/ds_labeled_slider.dart';
export 'molecules/ds_metric_tile.dart';
export 'molecules/sensor_demo_widgets.dart';
export 'molecules/series_legend.dart';
export 'organisms/challenge_card.dart';
export 'organisms/code_insight_card.dart';
export 'organisms/ds_code_insight_panel.dart';
export 'organisms/ds_device_summary_header.dart';
export 'organisms/ds_failure_card.dart';
export 'organisms/ds_hardware_catalog_card.dart';
export 'organisms/ds_mission_checklist_card.dart';
export 'organisms/ds_permission_status_list.dart';
export 'organisms/ds_section_card.dart';
export 'organisms/ds_telemetry_panel.dart';
export 'organisms/explanation_panel.dart';
export 'organisms/failure_explainer.dart';
export 'organisms/live_chart.dart';
export 'organisms/live_chart_painter.dart';
export 'organisms/permission_flow_gate.dart';
export 'templates/demo_scaffold.dart';
export 'templates/ds_action_demo_template.dart';
export 'templates/ds_catalog_template.dart';
export 'templates/ds_reference_template.dart';
export 'templates/ds_sensor_lab_template.dart';
export 'templates/interactive_demo_template.dart';
export 'templates/theory_page.dart';
export 'theme/app_theme.dart';
export 'theme/contrast.dart';
export 'theme/viz_palette.dart';
export 'tokens/ds_colors.dart';
export 'tokens/ds_spacing.dart';
export 'tokens/ds_typography.dart';
