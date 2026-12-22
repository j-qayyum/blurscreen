import AppKit
import Carbon

struct Shortcut: Codable, Equatable {
    let keyCode: UInt32
    let modifiers: UInt32
    let keyName: String

    static let standard = Shortcut(
        keyCode: UInt32(kVK_ANSI_B),
        modifiers: UInt32(controlKey | optionKey | shiftKey),
        keyName: "B"
    )

    var displayName: String {
        [
            (controlKey, "⌃"), (optionKey, "⌥"), (shiftKey, "⇧"), (cmdKey, "⌘")
        ].reduce(into: "") { name, modifier in
            if modifiers & UInt32(modifier.0) != 0 { name += modifier.1 }
        } + keyName
    }

    init(keyCode: UInt32, modifiers: UInt32, keyName: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.keyName = keyName
    }

    init?(event: NSEvent) {
        let flags = event.modifierFlags
        guard flags.contains(.control) || flags.contains(.command) else { return nil }

        let keyNames = [
            kVK_Space: "Space", kVK_Tab: "Tab", kVK_Return: "Return",
            kVK_ANSI_KeypadEnter: "Enter", kVK_Delete: "Delete", kVK_ForwardDelete: "Forward Delete",
            kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_DownArrow: "↓", kVK_UpArrow: "↑",
            kVK_Home: "Home", kVK_End: "End", kVK_PageUp: "Page Up", kVK_PageDown: "Page Down"
        ]
        let functionKeys = [
            kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9,
            kVK_F10, kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17,
            kVK_F18, kVK_F19, kVK_F20
        ]
        let code = Int(event.keyCode)
        var name = keyNames[code]
        if let index = functionKeys.firstIndex(of: code) {
            name = "F\(index + 1)"
        }
        if name == nil, let characters = event.characters(byApplyingModifiers: []),
           characters.count == 1, let character = characters.first,
           character.isLetter || character.isNumber || character.isPunctuation || character.isSymbol {
            name = characters.uppercased()
        }
        guard let name else { return nil }

        var carbonFlags: UInt32 = 0
        if flags.contains(.control) { carbonFlags |= UInt32(controlKey) }
        if flags.contains(.option) { carbonFlags |= UInt32(optionKey) }
        if flags.contains(.shift) { carbonFlags |= UInt32(shiftKey) }
        if flags.contains(.command) { carbonFlags |= UInt32(cmdKey) }
        self.init(keyCode: UInt32(code), modifiers: carbonFlags, keyName: name)
    }
}

final class GlobalShortcut {
    private let signature: OSType = 0x42505443
    private var handler: EventHandlerRef?
    private var registration: EventHotKeyRef?
    private var activeID: UInt32 = 0
    private var isPressed = false
    private let action: () -> Void

    init(action: @escaping () -> Void) {
        self.action = action
    }

    deinit {
        suspend()
        if let handler { RemoveEventHandler(handler) }
    }

    func suspend() {
        if let registration { UnregisterEventHotKey(registration) }
        registration = nil
        isPressed = false
    }

    func register(_ shortcut: Shortcut) -> OSStatus {
        if handler == nil {
            let events = [
                EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
                EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased))
            ]
            let status = InstallEventHandler(
                GetApplicationEventTarget(), { _, event, context in
                    guard let event, let context else { return OSStatus(eventNotHandledErr) }
                    return Unmanaged<GlobalShortcut>.fromOpaque(context).takeUnretainedValue().handle(event)
                },
                events.count, events, Unmanaged.passUnretained(self).toOpaque(), &handler
            )
            guard status == noErr else { return status }
        }

        let nextID = activeID &+ 1
        var nextRegistration: EventHotKeyRef?
        let status = RegisterEventHotKey(
            shortcut.keyCode, shortcut.modifiers, EventHotKeyID(signature: signature, id: nextID),
            GetApplicationEventTarget(), UInt32(kEventHotKeyExclusive), &nextRegistration
        )
        if status == noErr {
            suspend()
            activeID = nextID
            registration = nextRegistration
        }
        return status
    }

    private func handle(_ event: EventRef) -> OSStatus {
        var identifier = EventHotKeyID()
        let status = GetEventParameter(
            event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
            nil, MemoryLayout<EventHotKeyID>.size, nil, &identifier
        )
        guard status == noErr, registration != nil,
              identifier.signature == signature, identifier.id == activeID else {
            return OSStatus(eventNotHandledErr)
        }

        if GetEventKind(event) == kEventHotKeyReleased {
            isPressed = false
        } else if !isPressed {
            isPressed = true
            action()
        }
        return noErr
    }
}
