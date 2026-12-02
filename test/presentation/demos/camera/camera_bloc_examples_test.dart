import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/camera/domain/camera_service.dart';
import 'package:hardware/features/camera/presentation/bloc/camera_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockCameraService extends Mock implements CameraService {}

const _photo = CapturedMedia(path: '/tmp/p.jpg', isVideo: false);
const _video = CapturedMedia(path: '/tmp/v.mp4', isVideo: true);

Result<void> _ok() => const Right(null);

const _ready = CameraState(
  status: CameraStatus.ready,
  flashModes: [CameraFlash.off, CameraFlash.on],
  zoomMax: 4,
);

void main() {
  late _MockCameraService service;

  setUpAll(() {
    registerFallbackValue(CameraLens.back);
    registerFallbackValue(CameraFlash.off);
  });

  setUp(() {
    service = _MockCameraService();
    when(() => service.dispose()).thenAnswer((_) async => _ok());
    when(() => service.stopVideo()).thenAnswer((_) async => const Right(_video));
    when(() => service.startVideo()).thenAnswer((_) async => _ok());
  });

  group('CameraStarted', () {
    blocTest<CameraBloc, CameraState>(
      'éxito: queda lista con zoom, flash y cambio de cámara',
      build: () {
        when(() => service.availableLenses()).thenAnswer(
          (_) async => const Right([CameraLens.back, CameraLens.front]),
        );
        when(() => service.initialize(any())).thenAnswer((_) async => _ok());
        when(() => service.supportedFlashModes()).thenAnswer(
          (_) async => const Right([CameraFlash.off, CameraFlash.on]),
        );
        when(() => service.zoomRange()).thenAnswer(
          (_) async => const Right((min: 1.0, max: 4.0)),
        );
        return CameraBloc(service: service);
      },
      act: (b) => b.add(const CameraStarted()),
      expect: () => [
        const CameraState(),
        isA<CameraState>()
            .having((s) => s.status, 'status', CameraStatus.ready)
            .having((s) => s.canSwitch, 'canSwitch', isTrue)
            .having((s) => s.zoomMax, 'zoomMax', 4.0)
            .having((s) => s.flashModes, 'flashModes', hasLength(2)),
      ],
    );

    blocTest<CameraBloc, CameraState>(
      'fallo tipado: permiso denegado => estado failure',
      build: () {
        when(() => service.availableLenses())
            .thenAnswer((_) async => const Right([CameraLens.back]));
        when(() => service.initialize(any())).thenAnswer(
          (_) async => const Left(PermissionFailure('Permiso denegado')),
        );
        return CameraBloc(service: service);
      },
      act: (b) => b.add(const CameraStarted()),
      expect: () => [
        const CameraState(),
        isA<CameraState>()
            .having((s) => s.status, 'status', CameraStatus.failure)
            .having((s) => s.failure, 'failure', isA<PermissionFailure>()),
      ],
    );
  });

  group('foto', () {
    blocTest<CameraBloc, CameraState>(
      'éxito: guarda la foto',
      build: () {
        when(() => service.takePhoto())
            .thenAnswer((_) async => const Right(_photo));
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraPhotoRequested()),
      expect: () => [
        isA<CameraState>().having((s) => s.photo?.path, 'photo', _photo.path),
      ],
    );

    blocTest<CameraBloc, CameraState>(
      'fallo tipado: IoFailure conserva el estado listo',
      build: () {
        when(() => service.takePhoto())
            .thenAnswer((_) async => const Left(IoFailure('Sin espacio')));
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraPhotoRequested()),
      expect: () => [
        isA<CameraState>()
            .having((s) => s.failure, 'failure', isA<IoFailure>())
            .having((s) => s.status, 'status', CameraStatus.ready),
      ],
    );
  });

  group('video y límite de 60 s (Req. 6.6)', () {
    test('el límite por defecto es de 60 s', () {
      expect(CameraBloc(service: service).recordingLimit,
          const Duration(seconds: 60));
    });

    test('a los 59 s sigue grabando y al segundo 60 se detiene', () async {
      final bloc = CameraBloc(service: service)..emit(_ready);
      bloc.add(const CameraVideoToggled());
      await pumpEventQueue();
      expect(bloc.state.recording, isTrue);

      for (var i = 0; i < 59; i++) {
        bloc.add(const CameraTicked());
      }
      await pumpEventQueue();
      expect(bloc.state.elapsed, const Duration(seconds: 59));
      expect(bloc.state.recording, isTrue);
      verifyNever(() => service.stopVideo());

      bloc.add(const CameraTicked());
      await pumpEventQueue();
      expect(bloc.state.recording, isFalse);
      expect(bloc.state.limitReached, isTrue);
      expect(bloc.state.video?.path, _video.path);
      verify(() => service.stopVideo()).called(1);
      await bloc.close();
    });

    test('detener manualmente no marca límite alcanzado', () async {
      final bloc = CameraBloc(service: service)..emit(_ready);
      bloc
        ..add(const CameraVideoToggled())
        ..add(const CameraVideoToggled());
      await pumpEventQueue();
      expect(bloc.state.recording, isFalse);
      expect(bloc.state.limitReached, isFalse);
      expect(bloc.state.video, isNotNull);
      await bloc.close();
    });

    test('fallo al detener (Req. 6.11): conserva archivos previos', () async {
      when(() => service.stopVideo())
          .thenAnswer((_) async => const Left(IoFailure('Error de E/S')));
      final bloc = CameraBloc(service: service)
        ..emit(_ready.copyWith(photo: _photo));
      bloc
        ..add(const CameraVideoToggled())
        ..add(const CameraVideoToggled());
      await pumpEventQueue();
      expect(bloc.state.recording, isFalse);
      expect(bloc.state.failure, isA<IoFailure>());
      expect(bloc.state.photo?.path, _photo.path);
      await bloc.close();
    });

    blocTest<CameraBloc, CameraState>(
      'fallo tipado al iniciar: dispositivo ocupado',
      build: () {
        when(() => service.startVideo()).thenAnswer(
          (_) async => const Left(DeviceBusyFailure('Cámara en uso')),
        );
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraVideoToggled()),
      expect: () => [
        isA<CameraState>()
            .having((s) => s.failure, 'failure', isA<DeviceBusyFailure>())
            .having((s) => s.recording, 'recording', isFalse),
      ],
    );
  });

  group('zoom, flash y galería', () {
    blocTest<CameraBloc, CameraState>(
      'zoom fuera de rango se limita al máximo de la cámara',
      build: () {
        when(() => service.setZoom(any())).thenAnswer((_) async => _ok());
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraZoomChanged(10)),
      expect: () => [
        isA<CameraState>().having((s) => s.zoom, 'zoom', 4.0),
      ],
      verify: (_) => verify(() => service.setZoom(4)).called(1),
    );

    blocTest<CameraBloc, CameraState>(
      'flash no soportado se ignora',
      build: () => CameraBloc(service: service),
      seed: () => _ready,
      act: (b) => b.add(const CameraFlashChanged(CameraFlash.auto)),
      expect: () => <CameraState>[],
      verify: (_) => verifyNever(() => service.setFlash(any())),
    );

    blocTest<CameraBloc, CameraState>(
      'galería cancelada no es un error',
      build: () {
        when(() => service.pickFromGallery()).thenAnswer(
          (_) async => const Left(CancelledFailure('Cancelado')),
        );
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraPickRequested()),
      expect: () => <CameraState>[],
    );

    blocTest<CameraBloc, CameraState>(
      'galería con éxito guarda el archivo elegido',
      build: () {
        when(() => service.pickFromGallery())
            .thenAnswer((_) async => const Right(_photo));
        return CameraBloc(service: service);
      },
      seed: () => _ready,
      act: (b) => b.add(const CameraPickRequested()),
      expect: () => [
        isA<CameraState>().having((s) => s.picked?.path, 'picked', _photo.path),
      ],
    );
  });

  test('cerrar durante la grabación detiene el video y libera el controlador',
      () async {
    final bloc = CameraBloc(service: service)..emit(_ready);
    bloc.add(const CameraVideoToggled());
    await pumpEventQueue();
    await bloc.close();
    verify(() => service.stopVideo()).called(1);
    verify(() => service.dispose()).called(1);
  });
}
