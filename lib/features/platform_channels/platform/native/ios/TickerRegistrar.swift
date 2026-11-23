import Flutter
import UIKit

/// Emite un contador cada 1 s mientras haya un oyente (Req. 11.3, 11.4).
final class TickerStreamHandler: NSObject, FlutterStreamHandler {
  private var timer: Timer?
  private var counter = 0

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    stop()
    counter = 0
    let newTimer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
      guard let self = self else { return }
      self.counter += 1
      events(self.counter)
    }
    RunLoop.main.add(newTimer, forMode: .common)
    timer = newTimer
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stop()
    return nil
  }

  private func stop() {
    timer?.invalidate()
    timer = nil
  }
}

enum TickerRegistrar {
  static let channelName = "hardware/ticker"
  private static let handler = TickerStreamHandler()

  static func register(with messenger: FlutterBinaryMessenger) {
    FlutterEventChannel(name: channelName, binaryMessenger: messenger)
      .setStreamHandler(handler)
  }
}
