import Foundation
import Combine
import ApplicationServices
import AppKit

/// Tracks Accessibility permission, so the UI can show what's missing instead of
/// failing silently.
///
/// Accessibility is the only permission needed: a `.defaultTap` event tap that
/// suppresses keystrokes requires it, and Accessibility clients are implicitly
/// allowed to create event taps. (Input Monitoring is only required for
/// listen-only taps or IOHIDManager-based capture — neither applies here.)
final class PermissionsMonitor: ObservableObject {

    @Published private(set) var accessibility = false

    /// True once the event tap has actually been created and enabled.
    @Published var tapRunning = false

    init() {
        refresh()
    }

    func refresh() {
        accessibility = AXIsProcessTrusted()
    }

    /// Shows the system Accessibility prompt. Only has an effect the first time
    /// for a given code signature; afterwards the user must use System Settings.
    func requestAccessibility() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(opts as CFDictionary)
    }

    func openAccessibilitySettings() {
        guard let url = URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        else { return }
        NSWorkspace.shared.open(url)
    }
}
