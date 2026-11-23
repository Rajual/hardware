import Flutter
import UIKit

/// Vista nativa (UILabel) creada desde Dart con `{color, text}` (Req. 11.9, 11.10).
final class NativeView: NSObject, FlutterPlatformView {
  private let label = UILabel()
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "\(NativeViewRegistrar.channelPrefix)\(viewId)",
      binaryMessenger: messenger)
    super.init()
    label.frame = frame
    label.textAlignment = .center
    label.numberOfLines = 0
    label.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
    apply(args)
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update" {
        self?.apply(call.arguments)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { label }

  private func apply(_ args: Any?) {
    guard let map = args as? [String: Any] else { return }
    if let argb = (map["color"] as? NSNumber)?.uint32Value {
      let color = UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255,
        green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255,
        alpha: CGFloat((argb >> 24) & 0xFF) / 255)
      label.backgroundColor = color
      var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
      color.getRed(&r, green: &g, blue: &b, alpha: &a)
      let luminance = 0.299 * r + 0.587 * g + 0.114 * b
      label.textColor = luminance > 0.5 ? .black : .white
    }
    if let text = map["text"] as? String {
      label.text = text
    }
  }
}

final class NativeViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

enum NativeViewRegistrar {
  static let viewType = "hardware/native_view"
  static let channelPrefix = "hardware/native_view_"

  static func register(with registrar: FlutterPluginRegistrar) {
    registrar.register(
      NativeViewFactory(messenger: registrar.messenger()),
      withId: viewType)
  }
}
