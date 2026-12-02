/// Ajusta el filtro de distancia a un entero en [0, 1000] (Req. 5.5).
int clampDistanceFilter(int meters) =>
    meters < 0 ? 0 : (meters > 1000 ? 1000 : meters);

/// `true` si `-90 <= lat <= 90` y `-180 <= lon <= 180` (Req. 5.2).
bool validateCoordinates(double lat, double lon) =>
    lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
