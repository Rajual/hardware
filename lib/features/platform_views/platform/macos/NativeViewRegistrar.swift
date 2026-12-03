import Cocoa
import FlutterMacOS

private final class MacNativeBannerViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> (FlutterMessageCodec & NSObjectProtocol)? {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withViewIdentifier viewId: Int64, arguments args: Any?) -> NSView {
    let view = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: 120))
    view.wantsLayer = true
    let label = NSTextField(labelWithString: "")
    label.textColor = .white
    label.alignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(label)
    NSLayoutConstraint.activate([
      label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
    ])

    func apply(_ params: [String: Any]?) {
      let argb = (params?["color"] as? NSNumber)?.uint32Value ?? 0xFF1565C0
      let r = CGFloat((argb >> 16) & 0xFF) / 255.0
      let g = CGFloat((argb >> 8) & 0xFF) / 255.0
      let b = CGFloat(argb & 0xFF) / 255.0
      view.layer?.backgroundColor = NSColor(red: r, green: g, blue: b, alpha: 1.0).cgColor
      view.layer?.cornerRadius = 12
      label.stringValue = params?["text"] as? String ?? ""
    }

    apply(args as? [String: Any])
    let channel = FlutterMethodChannel(name: "hardware/native_view_\(viewId)", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "update" {
        apply(call.arguments as? [String: Any])
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    return view
  }
}

enum NativeViewRegistrar {
  static func register(controller: FlutterViewController) {
    controller.registrar(forPlugin: "HardwareNativeView")
      .register(
        MacNativeBannerViewFactory(messenger: controller.engine.binaryMessenger),
        withId: "hardware/native_view"
      )
  }
}
