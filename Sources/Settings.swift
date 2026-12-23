import SwiftUI

final class Settings: ObservableObject {
    static let maximum = 10
    static let opacitySteps: [Double] = [5, 15, 25, 35, 45, 55, 65, 75, 85, 95, 100]
    private static let defaultTint = NSColor(srgbRed: 0.40, green: 0.40, blue: 0.40, alpha: 1)

    @Published private(set) var limit: Int
    @Published private(set) var opacityIndex: Int
    // Preserve the original preference for upgrades while presenting opacity in Settings.
    var boxOpacity: Double { Self.opacitySteps[opacityIndex] }
    var transparency: Double { 100 - boxOpacity }
    @Published private(set) var tint: NSColor
    @Published private(set) var shortcut: Shortcut
    @Published var recording = false
    @Published var shortcutMessage = ""
    private let defaults = UserDefaults.standard

    init() {
        let savedLimit = defaults.object(forKey: "patchLimit") as? Int ?? Self.maximum
        limit = min(max(savedLimit, 1), Self.maximum)
        let savedTransparency = defaults.object(forKey: "patchTransparency") as? Double ?? 0
        opacityIndex = Self.indexForTransparency(savedTransparency)
        if let channels = defaults.array(forKey: "patchTint") as? [Double],
           channels.count == 3, channels.allSatisfy({ (0...1).contains($0) }) {
            tint = NSColor(srgbRed: channels[0], green: channels[1], blue: channels[2], alpha: 1)
        } else {
            tint = Self.defaultTint
        }
        shortcut = defaults.data(forKey: "newPatchShortcut").flatMap {
            try? PropertyListDecoder().decode(Shortcut.self, from: $0)
        } ?? .standard
    }

    func saveLimit(_ value: Int) {
        limit = value
        defaults.set(value, forKey: "patchLimit")
    }

    func saveTransparency(_ value: Double) {
        opacityIndex = Self.indexForTransparency(value)
        defaults.set(transparency, forKey: "patchTransparency")
    }

    private static func indexForTransparency(_ value: Double) -> Int {
        // Round older saved values toward more coverage.
        opacitySteps.firstIndex { $0 >= 100 - value } ?? (opacitySteps.count - 1)
    }

    func saveTint(_ value: NSColor) {
        guard let rgb = value.usingColorSpace(.sRGB) else { return }
        let channels = [rgb.redComponent, rgb.greenComponent, rgb.blueComponent].map { Double(min(max($0, 0), 1)) }
        tint = NSColor(srgbRed: channels[0], green: channels[1], blue: channels[2], alpha: 1)
        defaults.set(channels, forKey: "patchTint")
    }

    func saveShortcut(_ value: Shortcut) {
        shortcut = value
        if let data = try? PropertyListEncoder().encode(value) {
            defaults.set(data, forKey: "newPatchShortcut")
        }
    }
}

struct SettingsView: View {
    @ObservedObject var settings: Settings
    let setLimit: (Int) -> Void
    let setTransparency: (Double) -> Void
    let setTint: (NSColor) -> Void
    let toggleRecording: () -> Void
    let restoreShortcut: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 19) {
            HStack(alignment: .center, spacing: 13) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 25, weight: .medium))
                    .frame(width: 46, height: 46)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ScreenTuck").font(.title2.weight(.semibold))
                    Text("Screen overlays").foregroundStyle(.secondary)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text("New blur box shortcut").fontWeight(.medium)
                    Spacer()
                    Button(settings.recording ? "Cancel" : settings.shortcut.displayName, action: toggleRecording)
                        .font(.system(.body, design: .monospaced))
                        .frame(minWidth: 105, alignment: .trailing)
                        .accessibilityLabel(settings.recording
                                            ? "Cancel recording"
                                            : "Change shortcut. Current shortcut: \(settings.shortcut.displayName)")
                    Button("Reset", action: restoreShortcut)
                        .disabled(settings.shortcut == .standard && settings.shortcutMessage.isEmpty)
                }
                Text(settings.recording || !settings.shortcutMessage.isEmpty
                     ? settings.shortcutMessage
                     : "Works while you’re using other apps.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 32, alignment: .topLeading)
            }

            Divider()

            VStack(alignment: .leading, spacing: 7) {
                Stepper(
                    value: Binding(get: { settings.limit }, set: setLimit),
                    in: 1...Settings.maximum
                ) {
                    HStack {
                        Text("Maximum blur boxes").fontWeight(.medium)
                        Spacer()
                        Text(settings.limit, format: .number).monospacedDigit()
                    }
                    .padding(.trailing, 7)
                }
                .accessibilityLabel("Maximum blur boxes")
                .accessibilityValue("\(settings.limit)")
                Text("Lowering the limit closes the newest blur boxes first.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                ColorPicker(
                    "Blur box color",
                    selection: Binding(get: { Color(nsColor: settings.tint) }, set: { setTint(NSColor($0)) }),
                    supportsOpacity: false
                )
                .fontWeight(.medium)

                HStack {
                    Slider(
                        value: Binding(
                            get: { Double(settings.opacityIndex) },
                            set: { setTransparency(100 - Settings.opacitySteps[Int($0.rounded())]) }
                        ),
                        in: 0...Double(Settings.opacitySteps.count - 1),
                        step: 1
                    ) {
                        Text("Box opacity").fontWeight(.medium)
                    }
                    .accessibilityValue(Text(settings.boxOpacity / 100, format: .percent))
                    Text(settings.boxOpacity / 100, format: .percent)
                        .monospacedDigit()
                        .frame(minWidth: 44, alignment: .trailing)
                        .accessibilityHidden(true)
                }
                Text("Use 100% for solid coverage. Lower values reveal more of the blurred background.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            Label("Drag the blur box to move it. Pull the lower-right grip to resize it.", systemImage: "cursorarrow")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 448)
    }
}
