import 'package:hardware/core/foundation/component_id.dart';

/// Fila de la tabla de buenas prácticas (Req. 17.7).
class BestPractice {
  const BestPractice(this.name, this.description);
  final String name;
  final String description;
}

/// Normativa o política de privacidad y su relación con los componentes
/// (Req. 14.11).
class PrivacyItem {
  const PrivacyItem(this.name, this.summary, this.relatedComponents);
  final String name;
  final String summary;
  final String relatedComponents;
}

/// Ficha estructurada de configuración Flutter + Nativa (Android / iOS /
/// Desktop) pensada para mostrar en vivo durante una presentación y como
/// referencia directa de los archivos del repositorio.
class NativeSetupSpec {
  const NativeSetupSpec({
    required this.flutterDependencies,
    required this.androidConfig,
    required this.iosConfig,
    required this.keyFiles,
    this.desktopOrWebNotes,
  });

  /// Dependencias `pubspec.yaml` o API nativa del motor Flutter.
  final String flutterDependencies;

  /// Permisos `AndroidManifest.xml`, `<uses-feature>`, `MainActivity.kt`,
  /// `build.gradle.kts` o `proguard-rules.pro`.
  final String androidConfig;

  /// Claves `Info.plist`, macros `ios/Podfile` o `AppDelegate.swift`.
  final String iosConfig;

  /// Rutas relativas verificadas dentro del repositorio para abrir en vivo.
  final List<String> keyFiles;

  /// Notas opcionales de macOS entitlements, Linux/Windows CMake o Web.
  final String? desktopOrWebNotes;
}

class TheoryTopic {
  const TheoryTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.codeSnippet,
    required this.relatedDemo,
    this.bestPractices = const [],
    this.privacyItems = const [],
    this.nativeSetup,
  });

  final String id;
  final String title;
  final String summary;
  final String codeSnippet;
  final ComponentId relatedDemo;
  final List<BestPractice> bestPractices;
  final List<PrivacyItem> privacyItems;
  final NativeSetupSpec? nativeSetup;
}

/// Fragmento real de código de la app que ilustra cómo funciona un hardware.
///
/// Cada feature declara su propio [CodeInsight] en `theory/` y lo expone en
/// `FeatureManifest.codeInsights`, manteniendo `lib/core/` agnóstico a los
/// módulos concretos.
class CodeInsight {
  const CodeInsight({
    required this.id,
    required this.sourcePath,
    required this.snippet,
    required this.summaryLabel,
    required this.relatedDemo,
  });

  /// Identificador estable del fragmento (se usa en los mensajes de prueba).
  final String id;

  /// Ruta del archivo de origen, relativa a la raíz del proyecto.
  final String sourcePath;

  /// Texto copiado literalmente del archivo de origen.
  final String snippet;

  /// Etiqueta semántica que resume qué hace el fragmento.
  final String summaryLabel;

  /// Demo a la que pertenece el fragmento.
  final ComponentId relatedDemo;
}
