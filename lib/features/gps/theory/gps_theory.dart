import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

/// Normativas de privacidad asociadas al manejo de ubicación y sensores (Req. 14.11).
const List<PrivacyItem> privacySummaries = [
  PrivacyItem(
    'GDPR',
    'Reglamento europeo de protección de datos. Exige base legal, '
        'minimización y derecho de supresión para los datos personales.',
    'Relacionado con GPS, cámara, audio y biometría, que tratan datos '
        'personales.',
  ),
  PrivacyItem(
    'CCPA',
    'Ley de privacidad de California. Da derecho a saber, borrar y '
        'rechazar la venta de la información personal.',
    'Relacionado con GPS y con la opción Borrar datos de la demo.',
  ),
  PrivacyItem(
    'BIPA',
    'Ley de Illinois sobre información biométrica. Exige consentimiento '
        'por escrito y prohíbe conservarla sin necesidad.',
    'Relacionado con la demo de biometría, que no almacena ni transmite '
        'datos biométricos.',
  ),
  PrivacyItem(
    'COPPA',
    'Ley estadounidense de protección de la privacidad de menores de 13 '
        'años. Limita la recolección de datos sin consentimiento parental.',
    'Relacionado con cámara, audio y ubicación, y con la ausencia de '
        'analítica y publicidad.',
  ),
  PrivacyItem(
    'Data Safety de Google Play',
    'Formulario donde se declaran los datos que recoge y comparte la app '
        'en Google Play.',
    'Aplica a ubicación, fotos, video y audio; esta app declara que no '
        'comparte datos con terceros.',
  ),
  PrivacyItem(
    'App Privacy Details de Apple',
    'Etiquetas de privacidad de la App Store que describen los datos '
        'recogidos y su finalidad.',
    'Aplica a ubicación, cámara, micrófono y Face ID, con textos de uso '
        'en cada permiso.',
  ),
];

const TheoryTopic gpsTheoryTopic = TheoryTopic(
  id: 'gps',
  title: 'GPS y Geolocalización',
  summary:
      'El receptor GPS consulta las constelaciones de satélites (GPS, GLONASS, '
      'Galileo) para calcular coordenadas geográficas de latitud, longitud, '
      'altitud y velocidad. Para optimizar el consumo energético del '
      'dispositivo es indispensable configurar el nivel de precisión '
      'adecuado y un filtro de distancia mínima en metros antes de emitir '
      'nuevas actualizaciones hacia la interfaz de usuario, además de '
      'solicitar únicamente permiso de ubicación mientras la app está en uso.',
  codeSnippet:
      'final stream = Geolocator.getPositionStream(\n'
      '  locationSettings: LocationSettings(\n'
      '    accuracy: _toAccuracy(accuracy),\n'
      '    distanceFilter: clampDistanceFilter(distanceFilterMeters),\n'
      '  ),\n'
      ');',
  relatedDemo: ComponentId.gps,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'geolocator: ^14.0.2, http: ^1.6.0, permission_handler: 12.0.1',
    androidConfig: 'AndroidManifest.xml: ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, INTERNET, uses-feature location.gps.',
    iosConfig: 'Info.plist: NSLocationWhenInUseUsageDescription. Podfile: PERMISSION_LOCATION_WHENINUSE=1.',
    desktopOrWebNotes: 'macOS: com.apple.security.personal-information.location y network.client en entitlements.',
    keyFiles: [
      'lib/features/gps/data/real_gps_service.dart',
      'lib/features/gps/platform/android/AndroidManifest.fragment.xml',
      'lib/features/gps/README.md',
    ],
  ),
);

const TheoryTopic privacyTheoryTopic = TheoryTopic(
  id: 'privacy',
  title: 'Seguridad y privacidad',
  summary:
      'Las aplicaciones que usan hardware manejan datos sensibles como '
      'ubicación, imágenes, audio y datos biométricos. Por eso esta app '
      'minimiza lo que recoge: no incluye analítica ni publicidad, guarda '
      'los archivos de cámara y audio solo en el directorio temporal y '
      'permite borrarlos desde la opción Borrar datos de la demo. Las '
      'coordenadas se ocultan por defecto y los registros enmascaran '
      'cualquier valor sensible. La única petición de red con fines de '
      'ubicación es el fallback por IP, que exige confirmación previa y '
      'no envía coordenadas ni identificadores. Los datos biométricos '
      'nunca se almacenan ni se transmiten.',
  codeSnippet:
      'String mask(String message, Iterable<String> secrets) {\n'
      '  var safe = message;\n'
      '  for (final secret in secrets) {\n'
      "    safe = safe.replaceAll(secret, '***');\n"
      '  }\n'
      '  return safe;\n'
      '}\n'
      '\n'
      "log(mask('Posición: \$lat,\$lon', [lat, lon]));",
  relatedDemo: ComponentId.gps,
  privacyItems: privacySummaries,
);

const CodeInsight gpsCodeInsight = CodeInsight(
  id: 'gps',
  sourcePath: 'lib/features/gps/data/real_gps_service.dart',
  snippet: r'''
    final stream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: _toAccuracy(accuracy),
        distanceFilter: clampDistanceFilter(distanceFilterMeters),
      ),
    );''',
  summaryLabel: 'Código que abre el flujo de posiciones del GPS con una precisión y un filtro de distancia',
  relatedDemo: ComponentId.gps,
);
