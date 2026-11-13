/// Intervalo de muestreo en milisegundos.
enum SamplingRate {
  game(20),
  ui(66),
  normal(200);

  const SamplingRate(this.milliseconds);

  final int milliseconds;
}
