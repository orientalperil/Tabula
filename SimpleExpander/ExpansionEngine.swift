import Cocoa
import ApplicationServices

/// Watches every keystroke system-wide, buffers recent typing, and when the
/// buffer ends with a known trigger, deletes the trigger and types the expansion.
final class ExpansionEngine {

    private let store: SnippetStore
    private var eventTap: CFMachPort?
    private var buffer = ""                 // recent characters the user typed
    private let maxBuffer = 64

    init(store: SnippetStore) {
        self.store = store
    }

    func start() {
        let mask = (1 << CGEventType.keyDown.rawValue)
        let userInfo = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,          // .defaultTap lets us modify/suppress events
            eventsOfInterest: CGEventMask(mask),
            callback: { _, type, event, refcon in
                // If the OS disabled our tap (timeout/overload), re-enable and pass through.
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    if let refcon = refcon {
                        let engine = Unmanaged<ExpansionEngine>.fromOpaque(refcon).takeUnretainedValue()
                        if let t = engine.eventTap { CGEvent.tapEnable(tap: t, enable: true) }
                    }
                    return Unmanaged.passUnretained(event)
                }
                guard type == .keyDown, let refcon = refcon else {
                    return Unmanaged.passUnretained(event)
                }
                let engine = Unmanaged<ExpansionEngine>.fromOpaque(refcon).takeUnretainedValue()
                return engine.handle(event: event)
            },
            userInfo: userInfo
        ) else {
            print("[SE] ❌ Failed to create event tap. AXIsProcessTrusted=\(AXIsProcessTrusted()). "
                  + "The app is trusted but the tap was still refused — this usually needs a full quit & relaunch.")
            return
        }

        eventTap = tap
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        print("[SE] ✅ Event tap created and enabled — now watching the keyboard.")
    }

    // MARK: - Event handling

    private func handle(event: CGEvent) -> Unmanaged<CGEvent>? {
        let nsEvent = NSEvent(cgEvent: event)
        let keyCode = nsEvent?.keyCode

        // TAB (key code 48) is the expansion trigger.
        // If the current buffer exactly matches a snippet trigger, expand it.
        if keyCode == 48 {
            for snippet in store.snippets {
                if buffer == snippet.trigger,
                   let expansion = store.expansion(for: snippet.trigger) {
                    performExpansion(triggerLength: snippet.trigger.count, replacement: expansion)
                    buffer = ""
                    return nil  // swallow the Tab so it doesn't also insert a tab / change focus
                }
            }
            // Tab pressed but no match: reset the buffer and let Tab do its normal thing.
            buffer = ""
            return Unmanaged.passUnretained(event)
        }

        // Backspace: trim the buffer.
        if keyCode == 51 { // 51 = delete/backspace
            if !buffer.isEmpty { buffer.removeLast() }
            return Unmanaged.passUnretained(event)
        }

        guard let chars = nsEvent?.characters, let first = chars.unicodeScalars.first
        else { return Unmanaged.passUnretained(event) }

        // Reset buffer on whitespace/newline (word boundaries).
        if CharacterSet.whitespacesAndNewlines.contains(first) {
            buffer = ""
            return Unmanaged.passUnretained(event)
        }

        // Accumulate typed characters into the buffer.
        buffer.append(chars)
        if buffer.count > maxBuffer { buffer.removeFirst(buffer.count - maxBuffer) }

        return Unmanaged.passUnretained(event)
    }

    // MARK: - Expansion

    /// Deletes the whole typed trigger, then types the replacement.
    /// (We swallowed the Tab, so nothing extra was inserted — delete all `triggerLength` chars.)
    private func performExpansion(triggerLength: Int, replacement: String) {
        for _ in 0..<triggerLength {
            pressKey(keyCode: 51) // backspace
        }
        typeString(replacement)
    }

    private func pressKey(keyCode: CGKeyCode) {
        let src = CGEventSource(stateID: .combinedSessionState)
        CGEvent(keyboardEventSource: src, virtualKey: keyCode, keyDown: true)?.post(tap: .cgSessionEventTap)
        CGEvent(keyboardEventSource: src, virtualKey: keyCode, keyDown: false)?.post(tap: .cgSessionEventTap)
    }

    /// Types arbitrary unicode text by posting keyboard events with a unicode payload.
    private func typeString(_ string: String) {
        let src = CGEventSource(stateID: .combinedSessionState)
        for scalar in string.unicodeScalars {
            var ch = UniChar(scalar.value & 0xFFFF)
            if let down = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: true) {
                down.keyboardSetUnicodeString(stringLength: 1, unicodeString: &ch)
                down.post(tap: .cgSessionEventTap)
            }
            if let up = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: false) {
                up.keyboardSetUnicodeString(stringLength: 1, unicodeString: &ch)
                up.post(tap: .cgSessionEventTap)
            }
        }
    }
}
