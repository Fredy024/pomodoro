import SwiftUI
import AppKit
import Combine
import UserNotifications

@main
struct PomodoroApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var timerModel: TimerModel!
    var cancellables = Set<AnyCancellable>()
    var eventMonitor: Any?

    private let focusColor = NSColor(red: 0.85, green: 0.28, blue: 0.20, alpha: 1.0)
    private let shortBreakColor = NSColor(red: 0.22, green: 0.60, blue: 0.28, alpha: 1.0)
    private let longBreakColor = NSColor(red: 0.18, green: 0.45, blue: 0.75, alpha: 1.0)

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        timerModel = TimerModel()

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = makeStatusIcon(color: focusColor)
            button.imagePosition = .imageLeft
            button.title = " 25:00"
            button.font = NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)
            button.action = #selector(statusBarClicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        let contentView = ContentView(model: timerModel)
            .background(Color(hex: "F4F1ED"))

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 380)
        popover.behavior = .applicationDefined
        popover.animates = true
        popover.contentViewController = NSHostingController(rootView: contentView)

        setupTimerObserver()
        requestNotificationPermission()
    }

    @objc func statusBarClicked() {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp {
            showMenu()
        } else {
            togglePopover()
        }
    }

    func togglePopover() {
        if popover.isShown {
            closePopover()
        } else {
            if let button = statusItem.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                popover.contentViewController?.view.window?.makeKey()
                popover.contentViewController?.view.window?.level = .floating

                // Apply light appearance to popover window
                if let window = popover.contentViewController?.view.window {
                    window.appearance = NSAppearance(named: .aqua)
                    window.backgroundColor = NSColor(red: 0.957, green: 0.945, blue: 0.929, alpha: 1.0)
                }

                startEventMonitor()
            }
        }
    }

    func closePopover() {
        popover.performClose(nil)
        stopEventMonitor()
    }

    func showMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit Pomodoro", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func startEventMonitor() {
        guard eventMonitor == nil else { return }
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self, self.popover.isShown else { return }
            if self.timerModel.timerState == .idle {
                self.closePopover()
            }
        }
    }

    private func stopEventMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    private func setupTimerObserver() {
        timerModel.$timeRemaining
            .combineLatest(timerModel.$timerMode, timerModel.$timerState)
            .sink { [weak self] remaining, _, _ in
                self?.updateStatusItem(remaining: remaining)
            }
            .store(in: &cancellables)
    }

    private func updateStatusItem(remaining: Int) {
        guard let button = statusItem.button else { return }

        let m = remaining / 60
        let s = remaining % 60
        let timeStr = String(format: "%02d:%02d", m, s)

        let color: NSColor
        switch timerModel.timerMode {
        case .focus: color = focusColor
        case .shortBreak: color = shortBreakColor
        case .longBreak: color = longBreakColor
        }

        button.image = makeStatusIcon(color: color)
        button.title = " \(timeStr)"
        button.toolTip = "Pomodoro - \(timerModel.modeLabel)"
    }

    private func makeStatusIcon(color: NSColor) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        image.isTemplate = false

        image.lockFocus()
        color.setFill()
        let path = NSBezierPath(ovalIn: NSRect(x: 1, y: 1, width: 16, height: 16))
        path.fill()
        image.unlockFocus()

        return image
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xff, (int >> 8) & 0xff, int & 0xff)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xff, (int >> 16) & 0xff, (int >> 8) & 0xff, int & 0xff)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
