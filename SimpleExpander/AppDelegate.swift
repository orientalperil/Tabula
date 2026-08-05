import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {

    let store = SnippetStore()
    let permissions = PermissionsMonitor()
    private var engine: ExpansionEngine!

    private var pollTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // .regular = normal app: shows in the Dock and has a menu bar.
        NSApp.setActivationPolicy(.regular)

        engine = ExpansionEngine(store: store)

        permissions.requestAccessibility()

        // Poll so flipping a toggle in System Settings takes effect right away.
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        tick()
    }

    /// Refreshes permission state and starts the engine as soon as it's possible.
    /// If the tap is still refused we simply keep polling and retry.
    private func tick() {
        permissions.refresh()

        if engine.isRunning {
            permissions.tapRunning = true
            return
        }

        guard permissions.accessibility else {
            permissions.tapRunning = false
            return
        }

        permissions.tapRunning = engine.start()
    }

    // Clicking the Dock icon when no window is open reopens the editor window.
    func applicationShouldHandleReopen(_ sender: NSApplication,
                                       hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(self)
            }
        }
        return true
    }
}
