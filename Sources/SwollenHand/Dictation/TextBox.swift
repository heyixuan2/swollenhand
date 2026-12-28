import ApplicationServices

/// The text box an app is typing into. It is only looked at when a slap is set to send, and nothing in it is kept.
struct TextBox {
    private let app: AXUIElement

    init(of pid: pid_t) {
        app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.2)
        // Apps built with Electron say nothing about their windows until they are asked to.
        AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
    }

    /// Nil if the app is not in a text box, or does not say.
    var text: String? {
        guard let box = value(kAXFocusedUIElementAttribute, of: app), CFGetTypeID(box) == AXUIElementGetTypeID() else {
            return nil
        }
        let element = unsafeDowncast(box, to: AXUIElement.self)
        let role = value(kAXRoleAttribute, of: element) as? String
        guard [kAXTextAreaRole, kAXTextFieldRole, kAXComboBoxRole].contains(role) else { return nil }
        return value(kAXValueAttribute, of: element) as? String
    }

    private func value(_ name: String, of element: AXUIElement) -> CFTypeRef? {
        var found: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, name as CFString, &found) == .success ? found : nil
    }
}
