import Cocoa
import FlutterMacOS
import window
import LaunchAtLogin

class MainFlutterWindow: NSWindow {
    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)
        
        FlutterMethodChannel(
            name: "launch_at_startup", binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        .setMethodCallHandler { (_ call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "launchAtStartupIsEnabled":
                result(LaunchAtLogin.isEnabled)
            case "launchAtStartupSetEnabled":
                if let arguments = call.arguments as? [String: Any] {
                    LaunchAtLogin.isEnabled = arguments["setEnabledValue"] as! Bool
                }
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        FlutterMethodChannel(
            name: "tianji_macos_auth", binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        .setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard call.method == "authorizeShell",
                  let args = call.arguments as? [String: Any],
                  let shell = args["shell"] as? String,
                  let prompt = args["prompt"] as? String else {
                result(FlutterMethodNotImplemented)
                return
            }
            let escapedShell = shell
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
            let escapedPrompt = prompt
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
            let source = "do shell script \"\(escapedShell)\" with prompt \"\(escapedPrompt)\" with administrator privileges"
            // NSAppleScript is main-thread only; off it the call can fail or never return.
            DispatchQueue.main.async {
                guard let script = NSAppleScript(source: source) else {
                    result(["granted": false, "code": 0])
                    return
                }
                var errorInfo: NSDictionary?
                _ = script.executeAndReturnError(&errorInfo)
                let code = errorInfo?[NSAppleScript.errorNumber] as? Int ?? 0
                result(["granted": errorInfo == nil, "code": code])
            }
        }
        
        DeviceKeychain.register(messenger: flutterViewController.engine.binaryMessenger)

        RegisterGeneratedPlugins(registry: flutterViewController)
        super.awakeFromNib()
    }
    override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        super.order(place, relativeTo: otherWin)
        hiddenWindowAtLaunch()
    }
}
