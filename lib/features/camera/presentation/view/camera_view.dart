import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../../domain/camera_service.dart';
import '../bloc/camera_bloc.dart';

/// Textos en español de la demo de cámara.
abstract final class CameraStrings {
  static const String title = 'Cámara';
  static const String permissionReason =
      'La demo necesita la cámara para mostrar la vista previa y capturar '
      'fotos y videos. Los archivos se guardan solo en el directorio '
      'temporal de la aplicación.';
  static const String loading = 'Iniciando la cámara…';
  static const String retry = 'Reintentar';
  static const String switchCamera = 'Alternar cámara';
  static const String photo = 'Tomar foto';
  static const String startVideo = 'Iniciar grabación';
  static const String stopVideo = 'Detener grabación';
  static const String recordingPrefix = 'Grabando: ';
  static const String flash = 'Flash';
  static const String zoom = 'Zoom';
  static const String pick = 'Elegir archivo (image_picker)';
  static const String limitReached =
      'Se alcanzó el límite de duración de 60 segundos.';
  static const String photoSaved = 'Foto guardada';
  static const String videoSaved = 'Video guardado en: ';
  static const String pickedFile = 'Archivo seleccionado';
  static const String errorPrefix = 'Error: ';
  static const Map<CameraFlash, String> flashLabels = {
    CameraFlash.off: 'Apagado',
    CameraFlash.auto: 'Automático',
    CameraFlash.on: 'Encendido',
  };
}

/// Vista de la demo de cámara (Req. 6.1–6.12, 14.7, 14.8, Stitch Feature 12).
class CameraView extends StatelessWidget {
  const CameraView({
    required this.gateway,
    required this.previewBuilder,
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final PermissionGateway gateway;
  final WidgetBuilder previewBuilder;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CameraBloc>();
    return DemoScaffold(
      title: CameraStrings.title,
      onOpenTheory: onOpenTheory,
      onBack: onBack,
      subscriptionActive: context.select<CameraBloc, bool>(
        (b) => b.state.status == CameraStatus.ready,
      ),
      lifecycle: DemoLifecycleBinding.forBloc(
        coordinator: coordinator,
        name: CameraStrings.title,
        bloc: bloc,
        isActive: (s) => s.status == CameraStatus.ready,
        pause: () {
          if (bloc.state.recording) bloc.add(const CameraVideoToggled());
        },
        resume: () {},
        errorOf: (s) => s.status == CameraStatus.failure ? s.failure : null,
      ),
      onDispose: bloc.close,
      body: PermissionFlowGate(
        gateway: gateway,
        permission: AppPermission.camera,
        reason: CameraStrings.permissionReason,
        onReturnToMenu: onBack,
        builder: (context, _) => _CameraBody(previewBuilder: previewBuilder),
      ),
    );
  }
}

class _CameraBody extends StatefulWidget {
  const _CameraBody({required this.previewBuilder});
  final WidgetBuilder previewBuilder;

  @override
  State<_CameraBody> createState() => _CameraBodyState();
}

class _CameraBodyState extends State<_CameraBody> {
  @override
  void initState() {
    super.initState();
    context.read<CameraBloc>().add(const CameraStarted());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CameraBloc>();
    return BlocBuilder<CameraBloc, CameraState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DsSectionCard(
            eyebrow: 'SENSOR ÓPTICO • CMOS',
            title: 'Visor con retícula de tercios',
            trailing: DsBadge(
              label: state.status == CameraStatus.ready
                  ? 'Óptica Lista'
                  : 'Iniciando',
              tone: state.status == CameraStatus.ready
                  ? DsTone.success
                  : DsTone.neutral,
              showDot: true,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: DsRadius.mdAll,
                  child: _Preview(
                    state: state,
                    previewBuilder: widget.previewBuilder,
                  ),
                ),
                if (state.failure != null) ...[
                  const SizedBox(height: 12),
                  _ErrorBanner(failure: state.failure!),
                ],
                if (state.status == CameraStatus.failure) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => bloc.add(const CameraStarted()),
                    icon: const Icon(Icons.refresh),
                    label: const Text(CameraStrings.retry),
                  ),
                ],
                if (state.status == CameraStatus.ready) ...[
                  const SizedBox(height: 12),
                  _Controls(state: state),
                  const SizedBox(height: 12),
                  _FlashSelector(state: state),
                  const SizedBox(height: 12),
                  _ZoomSlider(state: state),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => bloc.add(const CameraPickRequested()),
                  icon: const Icon(Icons.photo_library),
                  label: const Text(CameraStrings.pick),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Results(state: state),
          const SizedBox(height: 16),
          DsMissionChecklistCard(
            title: 'Reto Laboratorio Óptico',
            missions: [
              DsMissionItem(
                title: '1. Inicializar canal de cámara',
                subtitle: 'Activa la vista previa del sensor CMOS.',
                done: state.status == CameraStatus.ready,
              ),
              DsMissionItem(
                title: '2. Capturar fotograma o clip de video',
                subtitle: 'Toma una foto o graba un video en el sandbox local.',
                done: state.photo != null || state.video != null,
              ),
              DsMissionItem(
                title: '3. Inspeccionar captura o selector',
                subtitle: 'Verifica la miniatura generada o importa una imagen.',
                done:
                    state.photo != null ||
                    state.picked != null ||
                    state.video != null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.state, required this.previewBuilder});
  final CameraState state;
  final WidgetBuilder previewBuilder;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    switch (state.status) {
      case CameraStatus.loading:
        child = const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text(CameraStrings.loading),
            ],
          ),
        );
      case CameraStatus.failure:
        child = const Center(child: Icon(Icons.videocam_off, size: 48));
      case CameraStatus.ready:
        child = Stack(
          fit: StackFit.expand,
          children: [
            KeyedSubtree(
              key: ValueKey(state.lens),
              child: previewBuilder(context),
            ),
            const IgnorePointer(
              child: CustomPaint(painter: _ReticlePainter()),
            ),
            if (state.recording)
              Positioned(
                top: 8,
                left: 8,
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    color: Colors.red.shade900,
                    child: Text(
                      '${CameraStrings.recordingPrefix}'
                      '${state.elapsed.inSeconds} s',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ),
          ],
        );
    }
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRect(
        child: ColoredBox(color: Colors.black12, child: child),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  const _ReticlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    for (var i = 1; i <= 2; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state});
  final CameraState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CameraBloc>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (state.canSwitch)
          OutlinedButton.icon(
            onPressed: state.recording
                ? null
                : () => bloc.add(const CameraSwitchRequested()),
            icon: const Icon(Icons.cameraswitch),
            label: const Text(CameraStrings.switchCamera),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
        FilledButton.icon(
          onPressed: state.recording
              ? null
              : () => bloc.add(const CameraPhotoRequested()),
          icon: const Icon(Icons.photo_camera),
          label: const Text(CameraStrings.photo),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
        FilledButton.icon(
          onPressed: () => bloc.add(const CameraVideoToggled()),
          icon: Icon(state.recording ? Icons.stop : Icons.videocam),
          label: Text(
            state.recording
                ? CameraStrings.stopVideo
                : CameraStrings.startVideo,
          ),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ],
    );
  }
}

class _FlashSelector extends StatelessWidget {
  const _FlashSelector({required this.state});
  final CameraState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CameraBloc>();
    return Row(
      children: [
        const Text('${CameraStrings.flash}: '),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 8,
            children: [
              for (final mode in state.flashModes)
                ChoiceChip(
                  label: Text(CameraStrings.flashLabels[mode]!),
                  selected: state.flash == mode,
                  onSelected: (_) => bloc.add(CameraFlashChanged(mode)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ZoomSlider extends StatelessWidget {
  const _ZoomSlider({required this.state});
  final CameraState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CameraBloc>();
    final enabled = state.zoomMax > state.zoomMin;
    return Row(
      children: [
        const Text('${CameraStrings.zoom}: '),
        Expanded(
          child: Slider(
            value: state.zoom.clamp(state.zoomMin, state.zoomMax),
            min: state.zoomMin,
            max: enabled ? state.zoomMax : state.zoomMin + 1,
            label: '${state.zoom.toStringAsFixed(1)}x',
            onChanged: enabled ? (v) => bloc.add(CameraZoomChanged(v)) : null,
          ),
        ),
        Text('${state.zoom.toStringAsFixed(1)}x'),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.failure});
  final HardwareFailure failure;

  @override
  Widget build(BuildContext context) {
    return DsBanner(
      message: '${CameraStrings.errorPrefix}${failure.message}',
      tone: DsTone.danger,
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state});
  final CameraState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.limitReached)
          Semantics(
            liveRegion: true,
            child: const Text(CameraStrings.limitReached),
          ),
        if (state.photo != null)
          _Thumb(label: CameraStrings.photoSaved, media: state.photo!),
        if (state.video != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('${CameraStrings.videoSaved}${state.video!.path}'),
          ),
        if (state.picked != null)
          _Thumb(label: CameraStrings.pickedFile, media: state.picked!),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.label, required this.media});
  final String label;
  final CapturedMedia media;

  @override
  Widget build(BuildContext context) {
    const size = 96.0;
    const fallback = Icon(Icons.image, size: 48);
    final image = kIsWeb
        ? Image.network(
            media.path,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          )
        : Image.file(
            File(media.path),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Semantics(
            label: 'Miniatura: $label',
            image: true,
            child: SizedBox(width: size, height: size, child: image),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('$label\n${media.path}')),
        ],
      ),
    );
  }
}
