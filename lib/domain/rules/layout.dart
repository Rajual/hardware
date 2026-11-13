/// Distribución de la pantalla de inicio.
enum LayoutKind { compact, wide }

/// Ancho (dp) a partir del cual la distribución es amplia.
const double kWideLayoutMinWidth = 600;

/// Devuelve `compact` si [width] < 600 dp y `wide` en otro caso (Req. 1.8).
LayoutKind layoutFor(double width) =>
    width < kWideLayoutMinWidth ? LayoutKind.compact : LayoutKind.wide;
