import AppKit
import Foundation

struct TaskState: Codable {
    var state: String
    var message: String
    var updated: Double
    var history: [String]?
    var needs: String?
    var step: String?
}

final class StatusView: NSView {
    var state = "working"
    var message = "Setting up status indicator"
    var history: [String] = []
    var needs = ""
    var step = ""
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        NSColor(calibratedWhite: 0.075, alpha: 0.94).setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 12, yRadius: 12).fill()
        let color: NSColor
        let title: String
        switch state {
        case "working": color = .systemOrange; title = "AI WORKING"
        case "thinking": color = .systemBlue; title = "AI THINKING"
        case "waiting": color = .systemYellow; title = "YOUR INPUT NEEDED"
        case "processing": color = .systemOrange; title = "PROCESSING — PLEASE WAIT"
        case "complete": color = .systemGreen; title = "DONE — YOUR TURN"
        case "stopped": color = .systemRed; title = "STOPPED"
        default: color = .systemGray; title = "STATUS UNKNOWN"
        }
        color.setFill()
        NSBezierPath(ovalIn: NSRect(x: 18, y: 19, width: 16, height: 16)).fill()
        let primary: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 22, weight: .bold), .foregroundColor: NSColor.white]
        (title as NSString).draw(at: NSPoint(x: 45, y: 10), withAttributes: primary)
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingTail
        let secondary: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 15, weight: .regular), .foregroundColor: NSColor(calibratedWhite: 0.78, alpha: 1), .paragraphStyle: style]
        (message as NSString).draw(in: NSRect(x: 45, y: 42, width: bounds.width - 58, height: 24), withAttributes: secondary)
        let hint = needs.isEmpty ? (state == "complete" ? "You can resume editing." : state == "waiting" ? "Check ChatGPT to respond." : state == "stopped" || state == "unknown" ? "Check ChatGPT before continuing." : "No input requested. Avoid changing focus.") : needs
        let hintAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: color, .paragraphStyle: style]
        (hint as NSString).draw(in: NSRect(x: 45, y: 65, width: bounds.width - 58, height: 20), withAttributes: hintAttrs)
        NSColor(calibratedWhite: 0.32, alpha: 1).setFill()
        NSBezierPath(rect: NSRect(x: 18, y: 92, width: bounds.width - 36, height: 1)).fill()
        let small: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11, weight: .semibold), .foregroundColor: NSColor(calibratedWhite: 0.6, alpha: 1)]
        ("RECENT ACTIVITY" as NSString).draw(at: NSPoint(x: 18, y: 100), withAttributes: small)
        let lines = history.suffix(4)
        for (i, line) in lines.enumerated() {
            (("•  " + line) as NSString).draw(in: NSRect(x: 18, y: 119 + CGFloat(i)*19, width: bounds.width - 36, height: 19), withAttributes: secondary)
        }
        if !step.isEmpty { (step as NSString).draw(in: NSRect(x: bounds.width-140, y: 100, width: 122, height: 18), withAttributes: small) }

    }
}
final class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: NSPanel!
    let view = StatusView(frame: NSRect(x: 0, y: 0, width: 550, height: 206))
    var timer: Timer?
    let stateURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Agent Beacon/status.json")
    func applicationDidFinishLaunching(_ notification: Notification) {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let f = screen.visibleFrame
        let rect = NSRect(x: f.maxX - 562, y: f.maxY - 218, width: 550, height: 206)
        panel = NSPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.contentView = view
        panel.orderFrontRegardless()
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 0.7, repeats: true) { [weak self] _ in self?.refresh() }
    }
    func refresh() {
        var state = "unknown"
        var message = "No current status received"
        var history: [String] = []
        var needs = ""
        var step = ""
        if let data = try? Data(contentsOf: stateURL), let s = try? JSONDecoder().decode(TaskState.self, from: data) {
            state = s.state
            message = s.message
            history = s.history ?? []
            needs = s.needs ?? ""
            step = s.step ?? ""
            if ["working", "thinking", "processing"].contains(state) && Date().timeIntervalSince1970 - s.updated > 300 {
                state = "unknown"
                message = "No recent update — check chat"
                needs = "Status is stale; activity may still be running."
            }
        }
        if view.state != state || view.message != message || view.history != history || view.needs != needs || view.step != step {
            view.state = state
            view.message = message
            view.history = history
            view.needs = needs
            view.step = step
            view.needsDisplay = true
        }
    }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
