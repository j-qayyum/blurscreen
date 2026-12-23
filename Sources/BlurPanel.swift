import AppKit

private enum PatchControlStyle {
    static let foreground = NSColor(srgbRed: 0.11, green: 0.16, blue: 0.22, alpha: 1)
    static let border = foreground.withAlphaComponent(0.28)
    static let size: CGFloat = 26
    static let inset: CGFloat = 6
    static let radius: CGFloat = 8
}

final class BlurPanel: NSPanel {
    private static let minimum = NSSize(width: 120, height: 80)
    private let patchBackground = NSView()
    private var backdrop: NSVisualEffectView?
    private let tintView = NSView()
    private let surface = PatchSurface(frame: .zero)
    private let closeButton = NSButton(
        image: NSImage(systemSymbolName: "xmark", accessibilityDescription: "Remove Blur Box")!,
        target: nil, action: nil
    )

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init(frame: NSRect, transparency: Double, tint: NSColor, remove: @escaping () -> Void) {
        super.init(
            contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        isReleasedWhenClosed = false
        isFloatingPanel = true
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .floating
        isExcludedFromWindowsMenu = true
        if #available(macOS 13.0, *) {
            collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .ignoresCycle]
        } else {
            collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        }
        setAccessibilityLabel("Blur box")

        let root = NSView(frame: NSRect(origin: .zero, size: frame.size))
        contentView = root

        patchBackground.frame = root.bounds
        patchBackground.autoresizingMask = [.width, .height]
        root.addSubview(patchBackground)

        tintView.frame = patchBackground.bounds
        tintView.autoresizingMask = [.width, .height]
        tintView.wantsLayer = true
        patchBackground.addSubview(tintView)
        setTransparency(transparency)

        surface.frame = root.bounds
        surface.autoresizingMask = [.width, .height]
        root.addSubview(surface)

        closeButton.isBordered = false
        closeButton.contentTintColor = PatchControlStyle.foreground
        closeButton.symbolConfiguration = .init(pointSize: 11, weight: .bold)
        closeButton.wantsLayer = true
        closeButton.layer?.borderColor = PatchControlStyle.border.cgColor
        closeButton.layer?.borderWidth = 1
        closeButton.layer?.cornerRadius = PatchControlStyle.radius
        closeButton.setAccessibilityLabel("Remove Blur Box")
        closeButton.toolTip = "Remove Blur Box"
        let size = PatchControlStyle.size
        let offset = size + PatchControlStyle.inset
        closeButton.frame = NSRect(x: root.bounds.width - offset, y: root.bounds.height - offset,
                                   width: size, height: size)
        closeButton.autoresizingMask = [.minXMargin, .minYMargin]
        surface.remove = remove
        closeButton.target = surface
        closeButton.action = #selector(PatchSurface.removePatch)
        surface.addSubview(closeButton)
        setTint(tint)
    }

    func setTransparency(_ percentage: Double) {
        // Solid boxes need no visual-effect view or behind-window sampling.
        if percentage == 0 {
            tintView.alphaValue = 1
            backdrop?.removeFromSuperview()
            backdrop = nil
            return
        }
        if backdrop == nil {
            let effect = NSVisualEffectView(frame: patchBackground.bounds)
            effect.autoresizingMask = [.width, .height]
            effect.blendingMode = .behindWindow
            effect.material = .hudWindow
            effect.state = .active
            patchBackground.addSubview(effect, positioned: .below, relativeTo: tintView)
            backdrop = effect
        }
        // Only fade the tint so the underlying blur stays at full strength.
        tintView.alphaValue = 1 - percentage / 100
    }

    func setTint(_ tint: NSColor) {
        tintView.layer?.backgroundColor = tint.withAlphaComponent(1).cgColor
        let controlBackground = tint.blended(withFraction: 0.78, of: .white) ?? .white
        closeButton.layer?.backgroundColor = controlBackground.cgColor
        surface.controlBackground = controlBackground
    }

    static func startingFrame(near cursor: NSPoint, on screen: NSScreen, avoiding frames: [NSRect]) -> NSRect {
        let usable = screen.visibleFrame
        let size = NSSize(width: min(360, usable.width), height: min(220, usable.height))
        let ideal = NSRect(
            x: cursor.x - size.width / 2, y: cursor.y - size.height / 2,
            width: size.width, height: size.height
        )
        var candidate = fitted(ideal, in: usable)
        if frames.contains(candidate) {
            for offset in 1...10 {
                for direction: CGFloat in [1, -1] {
                    candidate = fitted(ideal.offsetBy(dx: CGFloat(offset) * 24 * direction,
                                                       dy: CGFloat(offset) * -24 * direction), in: usable)
                    if !frames.contains(candidate) { return candidate }
                }
            }
        }
        return candidate
    }

    static func fitted(_ frame: NSRect, in usable: NSRect) -> NSRect {
        let width = min(frame.width, usable.width)
        let height = min(frame.height, usable.height)
        return NSRect(
            x: min(max(frame.minX, usable.minX), usable.maxX - width),
            y: min(max(frame.minY, usable.minY), usable.maxY - height),
            width: width, height: height
        )
    }

    func resize(from initial: NSRect, by delta: NSPoint) {
        let width = max(Self.minimum.width, initial.width + delta.x)
        let height = max(Self.minimum.height, initial.height - delta.y)
        setFrame(NSRect(x: initial.minX, y: initial.maxY - height, width: width, height: height), display: true)
    }
}

private final class PatchSurface: NSView {
    private static let resizeCursor = NSCursor(
        image: NSImage(systemSymbolName: "arrow.up.left.and.arrow.down.right", accessibilityDescription: nil)!
            .withSymbolConfiguration(.init(pointSize: 16, weight: .bold))!,
        hotSpot: NSPoint(x: 8, y: 8)
    )

    var remove: (() -> Void)?
    var controlBackground = NSColor.white {
        didSet { needsDisplay = true }
    }
    private var resizeStart: (pointer: NSPoint, frame: NSRect)?

    private var grip: NSRect {
        let size = PatchControlStyle.size + PatchControlStyle.inset * 2
        return NSRect(x: bounds.maxX - size, y: 0, width: size, height: size)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        addCursorRect(grip, cursor: Self.resizeCursor)
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        needsDisplay = true
        window?.invalidateCursorRects(for: self)
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.white.withAlphaComponent(0.33).setStroke()
        let border = NSBezierPath(rect: bounds.insetBy(dx: 0.5, dy: 0.5))
        border.lineWidth = 1
        border.stroke()

        let control = grip.insetBy(dx: PatchControlStyle.inset, dy: PatchControlStyle.inset)
        let plate = NSBezierPath(roundedRect: control.insetBy(dx: 0.5, dy: 0.5),
                                 xRadius: PatchControlStyle.radius, yRadius: PatchControlStyle.radius)
        controlBackground.setFill()
        plate.fill()
        PatchControlStyle.border.setStroke()
        plate.lineWidth = 1
        plate.stroke()

        PatchControlStyle.foreground.setStroke()
        let lines = NSBezierPath()
        lines.lineWidth = 1.6
        lines.lineCapStyle = .round
        let corner = NSPoint(x: control.maxX - 7, y: control.minY + 7)
        for length: CGFloat in [5, 10, 14] {
            lines.move(to: NSPoint(x: corner.x - length, y: corner.y))
            lines.line(to: NSPoint(x: corner.x, y: corner.y + length))
        }
        lines.stroke()
    }

    override func mouseDown(with event: NSEvent) {
        guard let window else { return }
        window.orderFrontRegardless()
        if grip.contains(convert(event.locationInWindow, from: nil)) {
            resizeStart = (NSEvent.mouseLocation, window.frame)
        } else {
            window.performDrag(with: event)
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard let resizeStart, let panel = window as? BlurPanel else { return }
        let pointer = NSEvent.mouseLocation
        panel.resize(from: resizeStart.frame, by: NSPoint(
            x: pointer.x - resizeStart.pointer.x, y: pointer.y - resizeStart.pointer.y
        ))
    }

    override func mouseUp(with event: NSEvent) {
        resizeStart = nil
    }

    @objc func removePatch() { remove?() }
}
