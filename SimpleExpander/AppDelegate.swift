import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {

    let store = SnippetStore()
    private var engine: ExpansionEngine!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // .regular = normal app: shows in the Dock and has a menu bar.
        NSApp.setActivationPolicy(.regular)

        requestAccessibilityPermission()

        engine = ExpansionEngine(store: store)
        engine.start()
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

    private func requestAccessibilityPermission() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let trusted = AXIsProcessTrustedWithOptions(opts as CFDictionary)
        if !trusted {
            print("Accessibility not yet granted. Grant it in System Settings, then relaunch.")
        }
    }
}
