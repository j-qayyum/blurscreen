import AppKit
import SwiftUI
import Carbon

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let settings = Settings()
    private var patches: [(id: UUID, panel: BlurPanel)] = []
    private var statusItem: NSStatusItem!
    private var newItem: NSMenuItem!
    private var clearItem: NSMenuItem!
    private var countItem: NSMenuItem!
    private var settingsWindow: NSWindow?
    private var licenseWindow: NSWindow?
    private var recorder: Any?
    private lazy var globalShortcut = GlobalShortcut { [weak self] in self?.addPatch() }

    func applicationDidFinishLaunching(_ notification: Notification) {
        makeMenu()
        restoreRegistration()
        updateMenu()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return true
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        let screens = NSScreen.screens
        for patch in patches {
            let frame = patch.panel.frame
            let screen = screens.max { first, second in
                func area(_ screen: NSScreen) -> CGFloat {
                    let overlap = screen.frame.intersection(frame)
                    return overlap.isNull ? 0 : overlap.width * overlap.height
                }
                return area(first) < area(second)
            }
            if let screen {
                patch.panel.setFrame(BlurPanel.fitted(frame, in: screen.visibleFrame), display: true)
            }
        }
    }

    private func makeMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "viewfinder", accessibilityDescription: "ScreenTuck")
        statusItem.button?.setAccessibilityLabel("ScreenTuck")
        statusItem.button?.toolTip = "ScreenTuck"

        let menu = NSMenu()
        countItem = menu.addItem(withTitle: "", action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        newItem = menu.addItem(withTitle: "New Blur Box", action: #selector(addPatch), keyEquivalent: "")
        newItem.target = self
        clearItem = menu.addItem(withTitle: "Clear All Blur Boxes", action: #selector(clearPatches), keyEquivalent: "")
        clearItem.target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(showSettings), keyEquivalent: ",").target = self
        menu.addItem(withTitle: "License…", action: #selector(showLicense), keyEquivalent: "").target = self
        if let value = Bundle.main.object(forInfoDictionaryKey: "ScreenTuckSupportURL") as? String,
           let url = URL(string: value), url.scheme?.lowercased() == "https",
           url.host?.isEmpty == false {
            let supportItem = menu.addItem(withTitle: "Support Me…", action: #selector(openSupportPage(_:)), keyEquivalent: "")
            supportItem.target = self
            supportItem.representedObject = url
        }
        menu.addItem(withTitle: "Quit ScreenTuck", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            .target = NSApp
        menu.autoenablesItems = false
        statusItem.menu = menu
    }

    @objc private func showLicense() {
        if licenseWindow == nil {
            guard let url = Bundle.main.url(forResource: "LICENSE", withExtension: nil),
                  let license = try? String(contentsOf: url, encoding: .utf8) else {
                let alert = NSAlert()
                alert.messageText = "Couldn’t load the ScreenTuck license."
                alert.runModal()
                return
            }
            let view = ScrollView {
                Text(verbatim: license.replacingOccurrences(of: "(?<!\\n)\\n(?!\\n)", with: " ", options: .regularExpression))
                    .textSelection(.enabled)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            }
            .frame(minWidth: 380, idealWidth: 540, minHeight: 260, idealHeight: 480)
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            window.title = "ScreenTuck — MIT License"
            window.styleMask = [.titled, .closable, .resizable]
            window.level = .floating
            window.isReleasedWhenClosed = false
            window.center()
            licenseWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        licenseWindow?.makeKeyAndOrderFront(nil)
    }

    @objc private func openSupportPage(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        NSWorkspace.shared.open(url)
    }

    private func updateMenu() {
        countItem.title = "Blur boxes: \(patches.count) / \(settings.limit)"
        countItem.isEnabled = false
        newItem.title = "New Blur Box    \(settings.shortcut.displayName)"
        newItem.isEnabled = patches.count < settings.limit
        clearItem.isEnabled = !patches.isEmpty
    }

    @objc private func addPatch() {
        guard patches.count < settings.limit else {
            NSSound.beep()
            return
        }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main else { return }

        let id = UUID()
        let frame = BlurPanel.startingFrame(near: mouse, on: screen, avoiding: patches.map { $0.panel.frame })
        let panel = BlurPanel(frame: frame, transparency: settings.transparency, tint: settings.tint) { [weak self] in
            self?.removePatch(id: id)
        }
        patches.append((id, panel))
        panel.orderFrontRegardless()
        updateMenu()
    }

    private func removePatch(id: UUID) {
        guard let index = patches.firstIndex(where: { $0.id == id }) else { return }
        patches.remove(at: index).panel.close()
        updateMenu()
    }

    @objc private func clearPatches() {
        for patch in patches { patch.panel.close() }
        patches.removeAll()
        updateMenu()
    }

    private func setLimit(_ limit: Int) {
        settings.saveLimit(limit)
        while patches.count > limit { patches.removeLast().panel.close() }
        updateMenu()
    }

    private func setTransparency(_ percentage: Double) {
        settings.saveTransparency(percentage)
        for patch in patches {
            patch.panel.setTransparency(settings.transparency)
        }
    }

    private func setTint(_ tint: NSColor) {
        settings.saveTint(tint)
        for patch in patches { patch.panel.setTint(settings.tint) }
    }

    @objc private func showSettings() {
        if settingsWindow == nil {
            let view = SettingsView(
                settings: settings,
                setLimit: { [weak self] in self?.setLimit($0) },
                setTransparency: { [weak self] in self?.setTransparency($0) },
                setTint: { [weak self] in self?.setTint($0) },
                toggleRecording: { [weak self] in self?.toggleRecording() },
                restoreShortcut: { [weak self] in self?.applyShortcut(.standard) }
            )
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            window.title = "ScreenTuck Settings"
            window.styleMask = [.titled, .closable]
            window.level = .floating
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        if settings.recording { cancelRecording() }
    }

    private func toggleRecording() {
        if settings.recording {
            cancelRecording()
            return
        }

        globalShortcut.suspend()
        settings.recording = true
        settings.shortcutMessage = "Press a shortcut with Control or Command. Esc cancels."
        recorder = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, event.window === self.settingsWindow else { return event }
            guard !event.isARepeat else { return nil }
            if event.keyCode == kVK_Escape {
                self.cancelRecording()
            } else if let shortcut = Shortcut(event: event) {
                self.applyShortcut(shortcut)
            } else {
                self.settings.shortcutMessage = "Choose a key with Control or Command. Esc cancels."
            }
            return nil
        }
        if recorder == nil {
            endRecording()
            restoreRegistration()
            settings.shortcutMessage = "Couldn’t start recording. Try again."
        }
    }

    private func endRecording() {
        if let recorder { NSEvent.removeMonitor(recorder) }
        recorder = nil
        settings.recording = false
    }

    private func cancelRecording() {
        endRecording()
        restoreRegistration()
    }

    private func restoreRegistration() {
        let result = globalShortcut.register(settings.shortcut)
        settings.shortcutMessage = result == noErr
            ? "" : "The saved shortcut is unavailable. Choose a different shortcut."
    }

    private func applyShortcut(_ shortcut: Shortcut) {
        if !settings.recording,
           shortcut.keyCode == settings.shortcut.keyCode, shortcut.modifiers == settings.shortcut.modifiers,
           settings.shortcutMessage.isEmpty {
            return
        }
        let result = globalShortcut.register(shortcut)
        if result == noErr {
            settings.saveShortcut(shortcut)
            endRecording()
            settings.shortcutMessage = ""
            updateMenu()
        } else {
            settings.shortcutMessage = settings.recording
                ? "That shortcut is unavailable. Try another combination."
                : "The default shortcut is unavailable."
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
