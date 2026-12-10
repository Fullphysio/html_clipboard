import Flutter
import UIKit

public class HtmlClipboardPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "html_clipboard", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(HtmlClipboardPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == "write" else {
            result(FlutterMethodNotImplemented)
            return
        }
        guard let args = call.arguments as? [String: Any],
              let html = args["html"] as? String,
              let plainText = args["plainText"] as? String else {
            result(FlutterError(code: "invalid_arguments", message: "write needs html and plainText", details: nil))
            return
        }
        UIPasteboard.general.setItems([[
            "public.html": Data(html.utf8),
            "public.utf8-plain-text": plainText,
        ]])
        result(nil)
    }
}
