import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic gyroscopeTheory = TheoryTopic(
  id: 'gyroscope',
  title: 'Giroscopio',
  summary:
      'El giroscopio MEMS mide la velocidad angular de rotación instantánea en '
      'los tres ejes espaciales (X, Y, Z) expresada en radianes por segundo '
      '(rad/s). A diferencia del acelerómetro, no es afectado por la gravedad '
      'estática y permite detectar giros rápidos sobre la muñeca, estabilizar '
      'cámaras y complementar la orientación espacial mediante fusión de '
      'sensores con bajo retardo.',
  codeSnippet:
      'Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>\n'
      '    adaptSensorStream<GyroscopeEvent, GyroscopeSample>(\n'
      '      source: () => _factory(Duration(milliseconds: rate.milliseconds)),\n'
      '      map: (e) => GyroscopeSample(x: e.x, y: e.y, z: e.z, at: _clock()),\n'
      "      sensorName: 'el giroscopio',\n"
      '    );',
  relatedDemo: ComponentId.gyroscope,
);
