import AppKit

// Compile alongside Sources/{BlurPanel,Settings,Shortcut}.swift and run in a macOS desktop session.
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
app.finishLaunching()

func check(_ panel: BlurPanel, _ percent: CGFloat) {
    let root = panel.contentView!
    let background = root.subviews[0]
    let effects = background.subviews.compactMap { $0 as? NSVisualEffectView }
    let tint = background.subviews.last!
    let controls = root.subviews[1]
    func require(_ condition: Bool, _ message: String) {
        if !condition {
            print("FAIL at \(percent)%: \(message)")
            exit(1)
        }
    }
    require(abs(tint.alphaValue - (1 - percent / 100)) < 0.0001,
            "tint opacity is \(tint.alphaValue)")
    require(panel.alphaValue == 1 && background.alphaValue == 1,
            "the blur must never fade with the tint")
    require(effects.count == (percent == 0 ? 0 : 1), "unexpected blur allocation")
    if let blur = effects.first {
        require(blur.alphaValue == 1 && blur.state == .active && blur.blendingMode == .behindWindow,
                "unexpected backdrop state")
        require(blur.frame == root.bounds, "blur must cover the whole box")
    }
    require(tint.layer?.backgroundColor?.alpha == 1 && tint.frame == root.bounds,
            "tint and blur must cover the whole box")
    require(controls.alphaValue == 1 && controls.subviews[0].alphaValue == 1, "controls faded")
}

precondition(Settings.opacitySteps == [5, 15, 25, 35, 45, 55, 65, 75, 85, 95, 100])
for initial in [5.0, 0, 75, 95] {
    let panel = BlurPanel(frame: NSMakeRect(30, 30, 360, 220), transparency: initial, tint: .gray, remove: {})
    check(panel, initial)
    panel.resize(from: panel.frame, by: NSPoint(x: 35, y: -40))
    panel.setTint(NSColor.red.withAlphaComponent(0.1))
    for percent in Settings.opacitySteps.map({ 100 - $0 }) {
        panel.setTransparency(percent)
        check(panel, percent)
    }
}
print("PASS: initial and updated transparency, full-strength blur, coverage after resize, opaque controls")
