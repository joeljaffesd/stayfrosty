// stayfrosty — menu bar eye. Open = caffeinated (display + idle sleep blocked), closed = normal.
// Uses a public IOKit power assertion (same mechanism as `caffeinate -d`): the kernel drops it
// automatically if this process quits or crashes, so the Mac can never get stuck awake.
// Left-click toggles; right-click (or ctrl-click) for the menu.
import AppKit
import IOKit.pwr_mgt

// MARK: - Power assertion

final class Caffeine {
    private var id: IOPMAssertionID = 0
    private(set) var on = false

    /// PreventUserIdleDisplaySleep also keeps the system from idle-sleeping.
    @discardableResult
    func enable() -> Bool {
        guard !on else { return true }
        let kr = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                             IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                             "stayfrosty: eye open" as CFString, &id)
        on = kr == kIOReturnSuccess
        return on
    }

    func disable() {
        guard on else { return }
        IOPMAssertionRelease(id)
        id = 0; on = false
    }
}

// MARK: - Icons (template images, so they follow the menu bar's light/dark state)

/// Almond eye outline shared by both states; the closed eye is just its lower lid plus lashes.
func eyeImage(open: Bool) -> NSImage {
    let size = NSSize(width: 20, height: 16)
    let img = NSImage(size: size, flipped: false) { _ in
        NSColor.black.set()
        let l: CGFloat = 2, r: CGFloat = 18, mid: CGFloat = 8
        let lower = NSBezierPath()
        lower.move(to: NSPoint(x: l, y: mid))
        lower.curve(to: NSPoint(x: r, y: mid), controlPoint1: NSPoint(x: 6, y: mid - 6.5), controlPoint2: NSPoint(x: 14, y: mid - 6.5))
        lower.lineWidth = 1.6; lower.lineCapStyle = .round
        if open {
            let upper = NSBezierPath()
            upper.move(to: NSPoint(x: l, y: mid))
            upper.curve(to: NSPoint(x: r, y: mid), controlPoint1: NSPoint(x: 6, y: mid + 6.5), controlPoint2: NSPoint(x: 14, y: mid + 6.5))
            upper.lineWidth = 1.6; upper.lineCapStyle = .round
            upper.stroke(); lower.stroke()
            NSBezierPath(ovalIn: NSRect(x: 10 - 3, y: mid - 3, width: 6, height: 6)).fill()
        } else {
            // Lid drawn as a downward smile shape, nudged up so it sits centred, with three lashes.
            let t = NSAffineTransform(); t.translateX(by: 0, yBy: 3.5); lower.transform(using: t as AffineTransform)
            lower.stroke()
            let lashes = NSBezierPath(); lashes.lineWidth = 1.4; lashes.lineCapStyle = .round
            for (x0, x1, y0) in [(6.0, 4.6, 7.4), (10.0, 10.0, 6.4), (14.0, 15.4, 7.4)] as [(CGFloat, CGFloat, CGFloat)] {
                lashes.move(to: NSPoint(x: x0, y: y0)); lashes.line(to: NSPoint(x: x1, y: y0 - 3))
            }
            lashes.stroke()
        }
        return true
    }
    img.isTemplate = true
    return img
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let caffeine = Caffeine()
    let openEye = eyeImage(open: true), closedEye = eyeImage(open: false)
    let menu = NSMenu()
    let stateRow = NSMenuItem()

    func applicationDidFinishLaunching(_ n: Notification) {
        menu.autoenablesItems = false
        stateRow.isEnabled = false
        menu.addItem(stateRow)
        menu.addItem(NSMenuItem(title: "Toggle", action: #selector(toggle), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit stayfrosty", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        for i in menu.items where i.action == #selector(toggle) { i.target = self }

        guard let button = item.button else { return }
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        render()
    }

    @objc func clicked() {
        let e = NSApp.currentEvent
        if e?.type == .rightMouseUp || e?.modifierFlags.contains(.control) == true {
            item.menu = menu                       // attach only for this click, so left-click stays a toggle
            item.button?.performClick(nil)
            item.menu = nil
        } else {
            toggle()
        }
    }

    @objc func toggle() {
        if caffeine.on { caffeine.disable() } else if !caffeine.enable() { NSSound.beep() }
        render()
    }

    func render() {
        let on = caffeine.on
        item.button?.image = on ? openEye : closedEye
        item.button?.toolTip = on ? "stayfrosty: awake (click to allow sleep)" : "stayfrosty: sleep allowed (click to stay awake)"
        stateRow.title = on ? "Eye open — display and Mac stay awake" : "Eye closed — normal sleep"
    }

    func applicationWillTerminate(_ n: Notification) { caffeine.disable() }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
