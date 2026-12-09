import Cocoa
import FlutterMacOS
import UserNotifications

public class TrayPlugin: NSObject, FlutterPlugin {
    private var channel: FlutterMethodChannel!
    private var statusItem: TrayStatusItem?
    private var menu: TrayMenu?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "tray", binaryMessenger: registrar.messenger)
        let instance = TrayPlugin()
        instance.channel = channel
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "show":
            result(show(call.arguments as? [String: Any]))
        case "setTitle":
            result(setTitle(call.arguments as? [String: Any]))
        case "hide":
            hide()
            result(true)
        case "openMenu":
            result(openMenu())
        case "notify":
            result(notify(call.arguments as? [String: Any]))
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func show(_ arguments: [String: Any]?) -> Bool {
        guard let arguments = arguments else {
            return false
        }

        guard let item = statusItem ?? makeStatusItem() else {
            return false
        }

        if let icon = arguments["icon"] as? [String: Any] {
            guard let image = makeImage(icon) else {
                return false
            }
            item.setImage(image, position: icon["position"] as? String ?? "leading")
        }

        item.setTitle(arguments["title"] as? String ?? "")

        if let items = arguments["menu"] as? [[String: Any]] {
            menu = TrayMenu(
                items: items,
                onSelect: { [weak self] id in
                    self?.channel.invokeMethod("onMenuItemSelected", arguments: ["id": id])
                },
                onClose: { [weak self] in
                    self?.statusItem?.closeMenu()
                }
            )
        }

        return true
    }

    // Tries the UserNotifications framework first; a build it refuses (an
    // unsigned or ad-hoc signed app) falls back to NSUserNotification, which
    // still posts for such apps.
    private func notify(_ arguments: [String: Any]?) -> Bool {
        guard let title = arguments?["title"] as? String,
              let body = arguments?["body"] as? String else {
            return false
        }
        let route = arguments?["route"] as? String ?? ""
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if granted {
                    let content = UNMutableNotificationContent()
                    content.title = title
                    content.body = body
                    content.userInfo = ["route": route]
                    let request = UNNotificationRequest(
                        identifier: "tray-\(route)", content: content, trigger: nil)
                    center.add(request) { error in
                        if error != nil {
                            DispatchQueue.main.async {
                                self.postLegacy(title: title, body: body, route: route)
                            }
                        }
                    }
                } else {
                    self.postLegacy(title: title, body: body, route: route)
                }
            }
        }
        return true
    }

    @available(macOS, deprecated: 11.0)
    private func postLegacy(title: String, body: String, route: String) {
        let center = NSUserNotificationCenter.default
        center.delegate = self
        let notification = NSUserNotification()
        notification.title = title
        notification.informativeText = body
        notification.userInfo = ["route": route]
        center.deliver(notification)
    }

    fileprivate func notificationClicked(route: String) {
        channel.invokeMethod("onNotificationClicked", arguments: ["route": route])
    }

    private func setTitle(_ arguments: [String: Any]?) -> Bool {
        guard let statusItem = statusItem else {
            return false
        }
        statusItem.setTitle(arguments?["title"] as? String ?? "")
        return true
    }

    private func hide() {
        statusItem?.remove()
        statusItem = nil
        menu = nil
    }

    private func openMenu() -> Bool {
        guard let statusItem = statusItem, let menu = menu else {
            return false
        }
        statusItem.openMenu(menu)
        return true
    }

    private func makeStatusItem() -> TrayStatusItem? {
        guard let item = TrayStatusItem(onMenuRequested: { [weak self] in
            self?.channel.invokeMethod("onMenuRequested", arguments: nil)
        }) else {
            return nil
        }
        statusItem = item
        return item
    }

    private func makeImage(_ icon: [String: Any]) -> NSImage? {
        let size = icon["size"] as? Int ?? 18
        let pointSize = NSSize(width: size, height: size)
        let image = NSImage(size: pointSize)
        for rep in icon["reps"] as? [[String: Any]] ?? [] {
            guard let encoded = rep["bytes"] as? String,
                  let data = Data(base64Encoded: encoded, options: .ignoreUnknownCharacters),
                  let bitmap = NSBitmapImageRep(data: data) else {
                continue
            }
            bitmap.size = pointSize
            image.addRepresentation(bitmap)
        }
        guard !image.representations.isEmpty else {
            return nil
        }
        image.isTemplate = icon["isTemplate"] as? Bool ?? false
        return image
    }
}

extension TrayPlugin: UNUserNotificationCenterDelegate {
    // Show the banner even while the app is frontmost.
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let route = response.notification.request.content.userInfo["route"] as? String ?? ""
        DispatchQueue.main.async { self.notificationClicked(route: route) }
        completionHandler()
    }
}

@available(macOS, deprecated: 11.0)
extension TrayPlugin: NSUserNotificationCenterDelegate {
    public func userNotificationCenter(
        _ center: NSUserNotificationCenter,
        shouldPresent notification: NSUserNotification
    ) -> Bool {
        true
    }

    public func userNotificationCenter(
        _ center: NSUserNotificationCenter,
        didActivate notification: NSUserNotification
    ) {
        let route = notification.userInfo?["route"] as? String ?? ""
        notificationClicked(route: route)
    }
}
