/// Normaliza el nivel de batería a un entero en [0, 100] (Req. 10.1).
int normalizeBattery(int value) => value < 0 ? 0 : (value > 100 ? 100 : value);
