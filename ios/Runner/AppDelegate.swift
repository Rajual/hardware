import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "DeviceInfoRegistrar") {
      // [FEATURE: platform_channels] MethodChannel tipado (Pigeon) + EventChannel ticker
      DeviceInfoRegistrar.register(with: registrar.messenger())
      TickerRegistrar.register(with: registrar.messenger())
      // [FEATURE: platform_views] Vista nativa UiKitView (UILabel coloreado)
      NativeViewRegistrar.register(with: registrar)
      // [CORE] Sonda de disponibilidad física de hardware en iOS
      HardwareProbeRegistrar.register(with: registrar.messenger())
      // [FEATURE: temperature] MethodChannel `hardware/temperature`
      TemperatureRegistrar.register(with: registrar.messenger())
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
