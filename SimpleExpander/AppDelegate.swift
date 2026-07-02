import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {

    let store = SnippetStore()
    private var engine: ExpansionEngine!

    private var permissionTimer: Timer?
    private var engineStarted = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // .regular = normal app: shows in the Dock and has a menu bar.
        NSApp.setActivationPolicy(.regular)

        engine = ExpansionEngine(store: store)
        startEngineWhenTrusted()
    }

    /// Starts the keyboard watcher as soon as Accessibility permission is granted.
    /// The tap can only be created *after* the app is trusted, so if it isn't yet,
    /// we prompt once and then poll — this way flipping the toggle in System Settings
    /// takes effect immediately, with no need to quit and relaunch.
    private func startEngineWhenTrusted() {
        if AXIsProcessTrusted() {
            guard !engineStarted else { return }
            engineStarted = true
            engine.start()
            return
        }

        // Not trusted yet: show the system prompt once…
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(opts as CFDictionary)
        print("Accessibility not yet granted. Turn SimpleExpander ON in "
              + "System Settings → Privacy & Security → Accessibility. "
              + "It will start automatically — no relaunch needed.")

        // …then poll until the toggle is flipped, and start the moment it is.
        permissionTimer?.invalidate()
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            if AXIsProcessTrusted() {
                timer.invalidate()
                self.permissionTimer = nil
                if !self.engineStarted {
                    self.engineStarted = true
                    self.engine.start()
                    print("Accessibility granted — expansion is now active.")
                }
            }
        }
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
