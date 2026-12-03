// [FEATURE: biometrics] MainActivity.kt DEBE extender FlutterFragmentActivity()
// en lugar de FlutterActivity() para que BiometricPrompt funcione en Android.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Sonda de disponibilidad biométrica:
        // HardwareProbeRegistrar -> BiometricsProbe.probe(applicationContext)
    }
}
