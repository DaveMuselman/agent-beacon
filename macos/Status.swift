import AppKit
import Foundation
import Carbon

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
    var compact = false
    var translucent = false
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        NSColor(calibratedWhite: 0.075, alpha: translucent ? 0.06 : 0.94).setFill()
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
        if translucent {
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.92)
            shadow.shadowBlurRadius = 3
            shadow.shadowOffset = NSSize(width: 0, height: -1)
            shadow.set()
        }
        color.setFill()
        NSBezierPath(ovalIn: NSRect(x: 18, y: 19, width: 16, height: 16)).fill()
        var primary: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: translucent ? 34 : 22, weight: .bold), .foregroundColor: NSColor.white.withAlphaComponent(translucent ? 0.60 : 1)]
        if translucent { primary[.strokeColor] = NSColor.black.withAlphaComponent(0.75); primary[.strokeWidth] = -1.5 }
        (title as NSString).draw(at: NSPoint(x: translucent ? 54 : 45, y: 10), withAttributes: primary)
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingTail
        var secondary: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: translucent ? 23 : 15, weight: .regular), .foregroundColor: NSColor(calibratedWhite: translucent ? 0.94 : 0.78, alpha: translucent ? 0.57 : 1), .paragraphStyle: style]
        if translucent { secondary[.strokeColor] = NSColor.black.withAlphaComponent(0.8); secondary[.strokeWidth] = -1.5 }
        (message as NSString).draw(in: NSRect(x: translucent ? 54 : 45, y: translucent ? 53 : 42, width: bounds.width - 68, height: translucent ? 35 : 24), withAttributes: secondary)
        let hint = needs.isEmpty ? (state == "complete" ? "You can resume editing." : state == "waiting" ? "Check ChatGPT to respond." : state == "stopped" || state == "unknown" ? "Check ChatGPT before continuing." : "No input requested. Avoid changing focus.") : needs
        let hintAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: translucent ? 17 : 13, weight: .semibold), .foregroundColor: color.withAlphaComponent(translucent ? 0.8 : 1), .paragraphStyle: style]
        (hint as NSString).draw(in: NSRect(x: translucent ? 54 : 45, y: translucent ? 86 : 65, width: bounds.width - 68, height: 24), withAttributes: hintAttrs)
        if compact { return }
        NSColor(calibratedWhite: 0.32, alpha: translucent ? 0.35 : 1).setFill()
        NSBezierPath(rect: NSRect(x: 18, y: translucent ? 120 : 92, width: bounds.width - 36, height: 1)).fill()
        let small: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: translucent ? 15 : 11, weight: .semibold), .foregroundColor: NSColor(calibratedWhite: 0.8, alpha: translucent ? 0.65 : 1)]
        ("RECENT ACTIVITY" as NSString).draw(at: NSPoint(x: 18, y: translucent ? 128 : 100), withAttributes: small)
        let lines = history.suffix(4)
        for (i, line) in lines.enumerated() {
            (("•  " + line) as NSString).draw(in: NSRect(x: 18, y: (translucent ? 151 : 119) + CGFloat(i)*(translucent ? 30 : 19), width: bounds.width - 36, height: translucent ? 30 : 19), withAttributes: secondary)
        }
        if !step.isEmpty { (step as NSString).draw(in: NSRect(x: bounds.width-140, y: translucent ? 128 : 100, width: 122, height: 18), withAttributes: small) }

    }
}
final class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: NSPanel!
    let view = StatusView(frame: NSRect(x: 0, y: 0, width: 550, height: 206))
    var timer: Timer?
    var mode = UserDefaults.standard.string(forKey: "beaconMode") ?? "readout"
    var corner = UserDefaults.standard.integer(forKey: "beaconCorner") % 4
    var statusItem: NSStatusItem!
    var hotkeys: [EventHotKeyRef] = []
    var handler: EventHandlerRef?
    @objc func cycleMode() {
        mode = mode == "readout" ? "expanded" : mode == "expanded" ? "compact" : mode == "compact" ? "hidden" : "readout"
        UserDefaults.standard.set(mode, forKey: "beaconMode")
        layoutPanel()
    }
    @objc func cycleCorner() {
        corner = (corner + 1) % 4
        UserDefaults.standard.set(corner, forKey: "beaconCorner")
        layoutPanel()
    }
    @objc func showReadout() { mode = "readout"; UserDefaults.standard.set(mode, forKey: "beaconMode"); layoutPanel() }
    @objc func showExpanded() { mode = "expanded"; UserDefaults.standard.set(mode, forKey: "beaconMode"); layoutPanel() }
    @objc func quitOverlay() { NSApp.terminate(nil) }
    @objc func layoutPanel() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let f = screen.visibleFrame
        let w = min(CGFloat(mode == "readout" ? 850 : mode == "compact" ? 440 : 550), max(200, f.width - 24))
        let h: CGFloat = mode == "readout" ? 280 : mode == "compact" ? 88 : 206
        let x = mode == "readout" ? f.midX - w/2 : corner == 0 || corner == 2 ? f.maxX - w - 12 : f.minX + 12
        let y = mode == "readout" ? f.midY - h/2 : corner < 2 ? f.maxY - h - 12 : f.minY + 12
        view.compact = mode == "compact"
        view.translucent = mode == "readout"
        panel.hasShadow = mode != "readout"
        panel.setFrame(NSRect(x:x,y:y,width:w,height:h), display:true)
        view.frame = NSRect(x:0,y:0,width:w,height:h)
        view.needsDisplay = true
        if mode == "hidden" || view.state == "complete" { panel.orderOut(nil) } else { panel.orderFrontRegardless() }
        statusItem?.button?.toolTip = "Agent Beacon: " + mode + " — click for controls"
    }
    func setupControls() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "Beacon"
        let menu = NSMenu()
        for (title, action) in [("Cycle readout / expanded / compact / hidden", #selector(cycleMode)), ("Show dim centered readout", #selector(showReadout)), ("Move to next corner", #selector(cycleCorner)), ("Show full activity", #selector(showExpanded)), ("Quit Agent Beacon", #selector(quitOverlay))] {
            let item = NSMenuItem(title:title,action:action,keyEquivalent:"")
            item.target = self; menu.addItem(item)
        }
        statusItem.menu = menu
        var event = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let result = InstallEventHandler(GetApplicationEventTarget(), { _, event, context in
            guard let event = event, let context = context else { return OSStatus(eventNotHandledErr) }
            var id = EventHotKeyID()
            let err = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            guard err == noErr else { return err }
            let app = Unmanaged<AppDelegate>.fromOpaque(context).takeUnretainedValue()
            if id.id == 1 { app.cycleMode() } else if id.id == 2 { app.cycleCorner() } else { return OSStatus(eventNotHandledErr) }
            return noErr
        }, 1, &event, Unmanaged.passUnretained(self).toOpaque(), &handler)
        if result == noErr {
            for (key, id) in [(UInt32(kVK_ANSI_B), UInt32(1)), (UInt32(kVK_ANSI_M), UInt32(2))] {
                var ref: EventHotKeyRef?
                let rc = RegisterEventHotKey(key, UInt32(controlKey | optionKey | shiftKey), EventHotKeyID(signature: 0x4245434E, id: id), GetApplicationEventTarget(), 0, &ref)
                if rc == noErr, let ref = ref { hotkeys.append(ref) }
            }
        }
        NotificationCenter.default.addObserver(self,selector:#selector(layoutPanel),name:NSApplication.didChangeScreenParametersNotification,object:nil)
    }
    func applicationWillTerminate(_ notification: Notification) {
        for key in hotkeys { UnregisterEventHotKey(key) }
        if let handler = handler { RemoveEventHandler(handler) }
    }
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
        setupControls()
        layoutPanel()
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
            let stateChanged = view.state != state
            view.state = state
            view.message = message
            view.history = history
            view.needs = needs
            view.step = step
            view.needsDisplay = true
            let labels = ["working":"Working","thinking":"Thinking","processing":"Processing","waiting":"INPUT NEEDED","complete":"Done","stopped":"Stopped","unknown":"Unknown"]
            statusItem?.button?.title = "Beacon: " + (labels[state] ?? "Unknown")
            if stateChanged { layoutPanel() }
        }
    }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
