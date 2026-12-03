/// Distribución de la pantalla de inicio.
enum LayoutKind { compact, wide }

/// Clases adaptativas según el ancho disponible en dp.
enum ScreenSizeClass { compact, medium, expanded }

/// Ancho (dp) a partir del cual la distribución deja de ser móvil compacta.
const double kWideLayoutMinWidth = 600;

/// Ancho (dp) a partir del cual se activa la vista expandida de escritorio/web.
const double kExpandedLayoutMinWidth = 1024;

/// Devuelve `compact` si [width] < 600 dp y `wide` en otro caso.
LayoutKind layoutFor(double width) =>
    width < kWideLayoutMinWidth ? LayoutKind.compact : LayoutKind.wide;

/// Clasifica la pantalla en móvil (`compact`), tablet (`medium`) o escritorio
/// (`expanded`).
ScreenSizeClass screenSizeClassFor(double width) {
  if (width < kWideLayoutMinWidth) return ScreenSizeClass.compact;
  if (width < kExpandedLayoutMinWidth) return ScreenSizeClass.medium;
  return ScreenSizeClass.expanded;
}

/// Número de columnas recomendadas para el catálogo según [width].
int catalogColumnsFor(double width) {
  if (width < kWideLayoutMinWidth) return 1;
  if (width < kExpandedLayoutMinWidth) return 2;
  if (width < 1360) return 3;
  return 4;
}
