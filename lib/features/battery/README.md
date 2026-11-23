# Módulo de Batería (`battery`)

Módulo vertical autocontenido para el monitoreo del nivel y estado de carga de la batería.

## Contenido
- `domain/`: contrato `BatteryService`, estados de carga y entidades.
- `data/`: `RealBatteryService` apoyado en `battery_plus` con sondeo complementario.
- `presentation/`: `BatteryBloc` y `BatteryView` con indicador de nivel y estado.
- `theory/`: contenido teórico `batteryTheoryTopic`.
- `platform/`: fragmentos de plataforma y `pubspec_dependencies.yaml`.

## Cómo mover este módulo a otro proyecto
1. Copia la carpeta `lib/features/battery/` a tu proyecto.
2. Asegúrate de tener el kernel compartido (`lib/core/` y `lib/shared/`).
3. Agrega las dependencias de `platform/pubspec_dependencies.yaml` a tu `pubspec.yaml`.
4. Registra `batteryFeature` en tu catálogo de features.
