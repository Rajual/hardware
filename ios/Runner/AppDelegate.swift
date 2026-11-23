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
      DeviceInfoRegistrar.register(with: registrar.messenger())
      TickerRegistrar.register(with: registrar.messenger())
      NativeViewRegistrar.register(with: registrar)
      HardwareProbeRegistrar.register(with: registrar.messenger())
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
