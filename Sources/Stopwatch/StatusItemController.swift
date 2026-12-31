import AppKit
import StopwatchCore

final class StatusItemController: NSObject {
    private let statusItem: NSStatusItem
    private let engine: StopwatchEngine
    private let titleFont: NSFont
    private var tickTimer: Timer?

    override init() {
        engine = StopwatchEngine()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        titleFont = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        super.init()
        configureButton()
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemDidWake(_:)),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
        refresh()
    }

    deinit {
        tickTimer?.invalidate()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(buttonClicked(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.setAccessibilityLabel("Stopwatch")
    }

    @objc private func buttonClicked(_ sender: NSStatusBarButton) {
        // Setting statusItem.menu before performClick shows the menu; avoid re-entering.
        if statusItem.menu != nil { return }

        guard let event = NSApp.currentEvent else { return }
        switch event.type {
        case .rightMouseUp:
            showMenu()
        case .leftMouseUp:
            engine.toggle()
            refresh()
        default:
            break
        }
    }

    private func showMenu() {
        let menu = NSMenu()

        let resetItem = NSMenuItem(title: "Reset", action: #selector(resetStopwatch), keyEquivalent: "")
        resetItem.target = self
        menu.addItem(resetItem)

        menu.addItem(.separator())

        let newItem = NSMenuItem(title: "New Stopwatch", action: #selector(newStopwatch), keyEquivalent: "")
        newItem.target = self
        menu.addItem(newItem)

        let quitItem = NSMenuItem(title: "Quit Stopwatch", action: #selector(quitStopwatch), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func resetStopwatch() {
        engine.reset()
        refresh()
    }

    @objc private func newStopwatch() {
        InstanceLauncher.launchNewInstance()
    }

    @objc private func quitStopwatch() {
        NSApp.terminate(nil)
    }

    @objc private func tick(_ timer: Timer) {
        refresh()
    }

    @objc private func systemDidWake(_ notification: Notification) {
        refresh()
    }

    private func refresh() {
        updateAppearance()
        scheduleNextTick()
    }

    private func updateAppearance() {
        guard let button = statusItem.button else { return }

        let text = ElapsedTimeFormatter.string(from: engine.elapsed)
        let color: NSColor = engine.isRunning ? .labelColor : .secondaryLabelColor
        button.attributedTitle = NSAttributedString(
            string: text,
            attributes: [
                .font: titleFont,
                .foregroundColor: color
            ]
        )
        button.toolTip = engine.isRunning
            ? "Click to pause · Right-click for menu"
            : "Click to start · Right-click for menu"
    }

    private func scheduleNextTick() {
        tickTimer?.invalidate()
        tickTimer = nil

        guard engine.isRunning else { return }

        let elapsed = engine.elapsed
        let fraction = elapsed - floor(elapsed)
        let delay = fraction > 0 ? (1 - fraction) : 1
        let timer = Timer(
            timeInterval: max(0.001, delay),
            target: self,
            selector: #selector(tick(_:)),
            userInfo: nil,
            repeats: false
        )
        timer.tolerance = min(0.05, max(0.001, delay) * 0.05)
        RunLoop.main.add(timer, forMode: .common)
        tickTimer = timer
    }
}