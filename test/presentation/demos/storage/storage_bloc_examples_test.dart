import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/storage/domain/storage_service.dart';
import 'package:hardware/features/storage/presentation/bloc/storage_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements StorageService {}

Result<void> _ok() => const Right(null);

void main() {
  late _MockStorage storage;

  StorageBloc build() => StorageBloc(serviceFor: (_) => storage);

  setUp(() => storage = _MockStorage());

  group('guardar (Req. 10.5)', () {
    blocTest<StorageBloc, StorageState>(
      'éxito con texto válido',
      build: () {
        when(() => storage.write(any(), any())).thenAnswer((_) async => _ok());
        return build();
      },
      act: (b) => b.add(const StorageSaveRequested('hola')),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(message: kStorageSavedMessage),
      ],
      verify: (_) =>
          verify(() => storage.write(kStorageFileName, 'hola')).called(1),
    );

    blocTest<StorageBloc, StorageState>(
      'texto vacío se rechaza sin escribir',
      build: build,
      act: (b) => b.add(const StorageSaveRequested('')),
      expect: () => [
        const StorageState(message: kStorageLimitMessage, isError: true),
      ],
      verify: (_) => verifyNever(() => storage.write(any(), any())),
    );

    blocTest<StorageBloc, StorageState>(
      'texto de 1001 caracteres se rechaza sin escribir',
      build: build,
      act: (b) => b.add(StorageSaveRequested('a' * 1001)),
      expect: () => [
        const StorageState(message: kStorageLimitMessage, isError: true),
      ],
      verify: (_) => verifyNever(() => storage.write(any(), any())),
    );

    blocTest<StorageBloc, StorageState>(
      'texto de exactamente 1000 caracteres se acepta',
      build: () {
        when(() => storage.write(any(), any())).thenAnswer((_) async => _ok());
        return build();
      },
      act: (b) => b.add(StorageSaveRequested('a' * 1000)),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(message: kStorageSavedMessage),
      ],
    );

    blocTest<StorageBloc, StorageState>(
      'fallo tipado: IoFailure muestra el mensaje como error',
      build: () {
        when(() => storage.write(any(), any()))
            .thenAnswer((_) async => const Left(IoFailure('Disco lleno')));
        return build();
      },
      act: (b) => b.add(const StorageSaveRequested('hola')),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(message: 'Disco lleno', isError: true),
      ],
    );
  });

  group('leer (Req. 10.6)', () {
    blocTest<StorageBloc, StorageState>(
      'éxito: muestra el contenido guardado',
      build: () {
        when(() => storage.read(any()))
            .thenAnswer((_) async => const Right('hola'));
        return build();
      },
      act: (b) => b.add(const StorageReadRequested()),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(content: 'hola'),
      ],
    );

    blocTest<StorageBloc, StorageState>(
      'almacenamiento vacío: "No hay contenido guardado"',
      build: () {
        when(() => storage.read(any())).thenAnswer(
          (_) async => const Left(IoFailure('No hay contenido guardado')),
        );
        return build();
      },
      act: (b) => b.add(const StorageReadRequested()),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(message: kStorageNothingSavedMessage, isError: true),
      ],
    );

    blocTest<StorageBloc, StorageState>(
      'fallo tipado distinto de vacío conserva su mensaje',
      build: () {
        when(() => storage.read(any())).thenAnswer(
          (_) async => const Left(PermissionFailure('Acceso denegado')),
        );
        return build();
      },
      act: (b) => b.add(const StorageReadRequested()),
      expect: () => [
        const StorageState(busy: true),
        const StorageState(message: 'Acceso denegado', isError: true),
      ],
    );
  });

  blocTest<StorageBloc, StorageState>(
    'cambiar de directorio usa el servicio de ese directorio',
    build: () {
      final temp = _MockStorage();
      when(() => temp.write(any(), any())).thenAnswer((_) async => _ok());
      return StorageBloc(
        serviceFor: (l) => l == StorageLocation.temporary ? temp : storage,
      );
    },
    act: (b) => b
      ..add(const StorageLocationChanged(StorageLocation.temporary))
      ..add(const StorageSaveRequested('x')),
    verify: (_) => verifyNever(() => storage.write(any(), any())),
    expect: () => [
      const StorageState(location: StorageLocation.temporary),
      const StorageState(location: StorageLocation.temporary, busy: true),
      const StorageState(
        location: StorageLocation.temporary,
        message: kStorageSavedMessage,
      ),
    ],
  );
}
