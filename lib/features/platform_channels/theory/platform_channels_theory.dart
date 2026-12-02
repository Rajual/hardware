import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic platformChannelsTheoryTopic = TheoryTopic(
  id: 'platform_channels',
  title: 'Platform Channels',
  summary:
      'Los Platform Channels permiten que Dart intercambie mensajes con el '
      'código nativo de cada plataforma, escrito en Kotlin para Android o '
      'en Swift para iOS. Un MethodChannel resuelve llamadas de petición y '
      'respuesta, como pedir el modelo del dispositivo. Un EventChannel '
      'expone un flujo continuo de valores emitidos desde el lado nativo. '
      'Los mensajes viajan serializados con el códec estándar, así que '
      'solo se admiten tipos simples. Si una plataforma no implementa el '
      'canal, Flutter lanza MissingPluginException y conviene capturarla '
      'para informar que no hay soporte. Cancelar la suscripción debe '
      'detener la emisión nativa y liberar sus recursos.',
  codeSnippet:
      "const channel = MethodChannel('hardware/device_info');\n"
      '\n'
      'Future<String> readModel() async {\n'
      '  try {\n'
      "    final model = await channel.invokeMethod<String>('getModel');\n"
      "    return model ?? 'desconocido';\n"
      '  } on MissingPluginException {\n'
      "    return 'no soportado';\n"
      '  }\n'
      '}',
  relatedDemo: ComponentId.platformChannels,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'jni: ^1.2.1, jni_flutter: ^1.1.0, pigeon: any (codegen)',
    androidConfig: 'MainActivity.kt: DeviceInfoRegistrar y TickerRegistrar. build.gradle.kts + proguard-rules.pro para Direct JNI (jnigen.yaml).',
    iosConfig: 'AppDelegate.swift: DeviceInfoRegistrar y TickerRegistrar.',
    desktopOrWebNotes: 'Canales móviles Android/iOS; Direct JNI requiere runtime ART de Android.',
    keyFiles: [
      'lib/features/platform_channels/data/device_info_channel.dart',
      'lib/features/platform_channels/data/android_build_jni_bindings.g.dart',
      'android/app/proguard-rules.pro',
      'lib/features/platform_channels/README.md',
    ],
  ),
);

const TheoryTopic federatedPluginsTheoryTopic = TheoryTopic(
  id: 'federated_plugins',
  title: 'Plugins federados',
  summary:
      'Un plugin federado divide su funcionalidad en varios paquetes: la '
      'interfaz de plataforma, que define el contrato común, el paquete '
      'de aplicación, que expone la API pública, y una implementación por '
      'cada plataforma. Así, cada equipo puede añadir soporte para una '
      'plataforma nueva sin modificar el paquete original. En este '
      'proyecto geolocator y connectivity_plus son plugins federados. Por '
      'ejemplo, geolocator se apoya en geolocator_platform_interface, '
      'geolocator_android, geolocator_apple y geolocator_web. Al '
      'compilar, Flutter registra automáticamente la implementación que '
      'corresponde a la plataforma actual.',
  codeSnippet:
      'abstract class GeolocatorPlatform extends PlatformInterface {\n'
      '  static GeolocatorPlatform _instance = MethodChannelGeolocator();\n'
      '\n'
      '  static set instance(GeolocatorPlatform value) {\n'
      '    PlatformInterface.verify(value, _token);\n'
      '    _instance = value;\n'
      '  }\n'
      '\n'
      '  Future<Position> getCurrentPosition();\n'
      '}',
  relatedDemo: ComponentId.platformChannels,
);

const CodeInsight platformChannelsCodeInsight = CodeInsight(
  id: 'platform_channels',
  sourcePath: 'lib/features/platform_channels/data/device_info_channel.dart',
  snippet: r'''
      final dto = await _fetch().timeout(timeout);
      return DeviceInfo.fromMap({
        'model': dto.model,
        'osVersion': dto.osVersion,
        'manufacturer': dto.manufacturer,
      });''',
  summaryLabel: 'Código que consulta la API nativa tipada con Pigeon y transforma el DTO en DeviceInfo',
  relatedDemo: ComponentId.platformChannels,
);
