import Cocoa
import FlutterMacOS

private final class MacTickerStreamHandler: NSObject, FlutterStreamHandler {
  private var timer: Timer?
  private var count: Int64 = 0

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    count = 0
    timer?.invalidate()
    timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      guard let self else { return }
      self.count += 1
      events(self.count)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    timer?.invalidate()
    timer = nil
    return nil
  }
}

enum TickerRegistrar {
  static func register(controller: FlutterViewController) {
    let channel = FlutterEventChannel(
      name: "hardware/ticker",
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel.setStreamHandler(MacTickerStreamHandler())
  }
}
