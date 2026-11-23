// BINDINGS JNI (package:jni / jnigen) para android.os.Build y android.os.Build$VERSION
import 'package:jni/jni.dart' as jni;

/// Datos crudos leídos directamente de la JVM de Android vía JNI síncrono.
class AndroidBuildJniSnapshot {
  const AndroidBuildJniSnapshot({
    required this.model,
    required this.manufacturer,
    required this.osRelease,
    required this.releasedRefs,
  });

  final String model;
  final String manufacturer;
  final String osRelease;

  /// Cantidad de referencias globales JNI (`JClass` y `JString`) liberadas
  /// explícitamente por el `Arena` (`using((arena) => ...)`).
  final int releasedRefs;
}

/// Bindings tipados de Direct Native Interop (`package:jni` / `jnigen`) para
/// consultar `android.os.Build` de forma 100% síncrona desde Dart sin usar
/// `MethodChannel` ni código auxiliar en `MainActivity.kt`.
abstract final class AndroidBuildJniBindings {
  /// Lee `Build.MODEL`, `Build.MANUFACTURER` y `Build.VERSION.RELEASE`
  /// liberando todas las referencias globales JNI al finalizar el bloque
  /// mediante [jni.using] (`Arena`).
  static AndroidBuildJniSnapshot readBuildFields() {
    return jni.using((arena) {
      final buildClass = jni.JClass.forName(r'android/os/Build')
        ..releasedBy(arena);
      final versionClass = jni.JClass.forName(r'android/os/Build$VERSION')
        ..releasedBy(arena);

      final modelField = buildClass.staticFieldId(
        r'MODEL',
        r'Ljava/lang/String;',
      );
      final manufacturerField = buildClass.staticFieldId(
        r'MANUFACTURER',
        r'Ljava/lang/String;',
      );
      final releaseField = versionClass.staticFieldId(
        r'RELEASE',
        r'Ljava/lang/String;',
      );

      final jModel = modelField.get(buildClass, jni.JString.type)
        ..releasedBy(arena);
      final jManufacturer = manufacturerField.get(
        buildClass,
        jni.JString.type,
      )..releasedBy(arena);
      final jRelease = releaseField.get(versionClass, jni.JString.type)
        ..releasedBy(arena);

      return AndroidBuildJniSnapshot(
        model: jModel.toDartString(),
        manufacturer: jManufacturer.toDartString(),
        osRelease: 'Android ${jRelease.toDartString()}',
        releasedRefs: 5,
      );
    });
  }
}
