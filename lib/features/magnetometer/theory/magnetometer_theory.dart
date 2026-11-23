import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic magnetometerTheory = TheoryTopic(
  id: 'magnetometer',
  title: 'Magnetómetro',
  summary:
      'El magnetómetro mide la intensidad y dirección del campo magnético '
      'ambiental en microteslas (µT) a lo largo de los ejes X, Y y Z del '
      'dispositivo. Combinando las componentes horizontales mediante la '
      'función arcotangente (atan2) se obtiene el acimut magnético respecto '
      'al norte terrestre para implementar brújulas digitales, teniendo en '
      'cuenta posibles interferencias ferromagnéticas cercanas.',
  codeSnippet:
      'Stream<Result<MagnetometerSample>> watch(SamplingRate rate) =>\n'
      '    adaptSensorStream<MagnetometerEvent, MagnetometerSample>(\n'
      '      source: () => _factory(Duration(milliseconds: rate.milliseconds)),\n'
      '      map: (e) => MagnetometerSample(x: e.x, y: e.y, z: e.z, at: _clock()),\n'
      "      sensorName: 'el magnetómetro',\n"
      '    );',
  relatedDemo: ComponentId.magnetometer,
);
