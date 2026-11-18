/// Constantes de dominio de las demos interactivas (Supuesto S2).
///
/// Los umbrales provienen de referencias técnicas generales (atmósfera
/// estándar ISA, campo magnético terrestre, rangos de iluminancia).
library;

// Acelerómetro: plano.
const double kFlatMinZ = 9.3; // m/s²
const double kFlatMaxXY = 0.8; // m/s²
const double kFlatHoldSeconds = 1; // s

// Acelerómetro: inclinación.
const double kTiltMinDegrees = 30; // °
const double kTiltHoldSeconds = 0.5; // s
const double kMinReliableMagnitude = 0.5; // m/s²

// Acelerómetro: sacudida y pasos.
const double kShakeThreshold = 12; // m/s²
const int kShakeCount = 3;
const double kShakeWindowSeconds = 1.5; // s
const int kStepMinIntervalMs = 250; // ms

// GPS.
const double kWalkTargetMeters = 20; // m
const double kMaxFixAccuracyMeters = 30; // m
const double kGpsDistanceFilterMeters = 5; // m

// Luz.
const double kDarkLuxThreshold = 10; // lx
const double kBrightLuxThreshold = 1000; // lx
const double kCoverDropRatio = 0.8;

// Giroscopio.
const double kTurnTargetDegrees = 90; // °
const double kTurnToleranceDegrees = 10; // °
const double kMaxIntegrationDtSeconds = 1; // s

// Magnetómetro.
const double kNorthToleranceDegrees = 10; // °
const double kNorthHoldSeconds = 2; // s
const double kMinFieldMicroTesla = 25; // µT
const double kMaxFieldMicroTesla = 65; // µT

// Barómetro.
const double kFloorHeightMeters = 3; // m
const double kFloorClimbMeters = 2.5; // m

// Audio (dB): por debajo de `kAudioQuietDb` es silencio; desde
// `kAudioLoudDb` es ruidoso; entre ambos, conversación.
const double kAudioQuietDb = 40;
const double kAudioLoudDb = 70;

// Ventana de muestras y repintado.
const int kWindowSpanSeconds = 10; // s
const int kWindowMaxSamples = 600;
const int kChartRepaintPerSecond = 15;

// Rastro GPS.
const int kTrailMaxPoints = 200;

// Mini-aplicación de luz.
const int kDarkSuggestHoldSeconds = 3; // s
const int kSuggestCooldownSeconds = 60; // s
