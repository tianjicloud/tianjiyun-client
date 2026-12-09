import FlutterMacOS
import Foundation
import Security

/// Stores the device key in the login keychain (a generic password item).
///
/// The app has no Developer ID, so its keychain access is tied to an ad-hoc
/// signature that changes with every build: after an update macOS asks once
/// before handing the item to the new build. A read that fails for any reason
/// other than "no such item" (locked keychain, a denied or cancelled prompt)
/// is an error, never "no key": the caller must not create a new key then.
enum DeviceKeychain {
    static let service = "org.tianjiyun.device-key"
    static let account = "device_key"

    static func register(messenger: FlutterBinaryMessenger) {
        FlutterMethodChannel(name: "tianji_device_keychain", binaryMessenger: messenger)
            .setMethodCallHandler { call, result in
                // A keychain prompt blocks the calling thread until answered.
                DispatchQueue.global(qos: .userInitiated).async {
                    let reply = handle(call)
                    DispatchQueue.main.async { result(reply) }
                }
            }
    }

    private static func handle(_ call: FlutterMethodCall) -> Any? {
        switch call.method {
        case "read":
            return read()
        case "write":
            guard let args = call.arguments as? [String: Any],
                  let value = args["value"] as? String else {
                return FlutterError(code: "invalid_arguments", message: "value is required", details: nil)
            }
            return write(value)
        case "clear":
            return clear()
        default:
            return FlutterMethodNotImplemented
        }
    }

    private static func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }

    private static func failure(_ op: String, _ status: OSStatus) -> FlutterError {
        let message = SecCopyErrorMessageString(status, nil) as String? ?? "OSStatus \(status)"
        return FlutterError(code: "keychain_\(status)", message: "\(op): \(message)", details: Int(status))
    }

    private static func read() -> Any? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return failure("read", status == errSecSuccess ? errSecDecode : status)
        }
        return value
    }

    private static func write(_ value: String) -> Any? {
        let data = Data(value.utf8)
        let update: [String: Any] = [kSecValueData as String: data]
        var status = SecItemUpdate(baseQuery() as CFDictionary, update as CFDictionary)
        if status == errSecItemNotFound {
            var add = baseQuery()
            add[kSecValueData as String] = data
            add[kSecAttrLabel as String] = "TianjiCloud device key"
            status = SecItemAdd(add as CFDictionary, nil)
        }
        return status == errSecSuccess ? nil : failure("write", status)
    }

    private static func clear() -> Any? {
        let status = SecItemDelete(baseQuery() as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound ? nil : failure("clear", status)
    }
}
