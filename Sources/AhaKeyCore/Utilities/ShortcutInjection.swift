import AppKit
import Foundation

/// Posts a configured shortcut to the system (used by VibeBar virtual keyboard mapping).
enum ShortcutInjection {
    static func postTap(_ shortcut: ShortcutBinding) {
        guard shortcut.isConfigured else { return }
        let source = CGEventSource(stateID: .combinedSessionState)
        var flags = CGEventFlags()
        for modifier in shortcut.orderedModifiers {
            switch modifier {
            case .command: flags.insert(.maskCommand)
            case .shift: flags.insert(.maskShift)
            case .option: flags.insert(.maskAlternate)
            case .control: flags.insert(.maskControl)
            }
        }
        guard let virtualKey = cgKeyCode(forHIDUsage: shortcut.keyCode) else { return }
        postKey(virtualKey, keyDown: true, flags: flags, source: source)
        postKey(virtualKey, keyDown: false, flags: flags, source: source)
    }

    static func postKeyDraft(_ key: AhaKeyKeyDraft) {
        if key.usesMacro {
            // Macro playback is firmware-side; island mapping only supports shortcut keys today.
            return
        }
        postTap(key.shortcut)
    }

    private static func postKey(_ virtualKey: CGKeyCode, keyDown: Bool, flags: CGEventFlags, source: CGEventSource?) {
        guard let event = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: keyDown) else { return }
        event.flags = flags
        event.post(tap: .cghidEventTap)
    }

    private static func cgKeyCode(forHIDUsage hidCode: UInt8) -> CGKeyCode? {
        switch hidCode {
        case HIDUsage.f1: return 122
        case HIDUsage.f2: return 120
        case HIDUsage.f3: return 99
        case HIDUsage.f4: return 118
        case HIDUsage.f5: return 96
        case HIDUsage.f6: return 97
        case HIDUsage.f7: return 98
        case HIDUsage.f8: return 100
        case HIDUsage.f9: return 101
        case HIDUsage.f10: return 109
        case HIDUsage.f11: return 103
        case HIDUsage.f12: return 111
        case HIDUsage.f13: return 105
        case HIDUsage.f14: return 107
        case HIDUsage.f15: return 113
        case HIDUsage.f16: return 106
        case HIDUsage.f17: return 64
        case HIDUsage.f18: return 79
        case HIDUsage.f19: return 80
        case HIDUsage.enter: return 36
        case HIDUsage.escape: return 53
        case HIDUsage.backspace: return 51
        case HIDUsage.tab: return 48
        case HIDUsage.space: return 49
        case HIDUsage.capsLock: return 57
        case HIDUsage.deleteForward: return 117
        case HIDUsage.rightArrow: return 124
        case HIDUsage.leftArrow: return 123
        case HIDUsage.downArrow: return 125
        case HIDUsage.upArrow: return 126
        case 0x04: return 0
        case 0x05: return 11
        case 0x06: return 8
        case 0x07: return 2
        case 0x08: return 14
        case 0x09: return 3
        case 0x0A: return 5
        case 0x0B: return 4
        case 0x0C: return 34
        case 0x0D: return 38
        case 0x0E: return 40
        case 0x0F: return 37
        case 0x10: return 46
        case 0x11: return 45
        case 0x12: return 31
        case 0x13: return 35
        case 0x14: return 12
        case 0x15: return 15
        case 0x16: return 1
        case 0x17: return 17
        case 0x18: return 32
        case 0x19: return 9
        case 0x1A: return 13
        case 0x1B: return 7
        case 0x1C: return 16
        case 0x1D: return 6
        case 0x1E: return 18
        case 0x1F: return 19
        case 0x20: return 20
        case 0x21: return 21
        case 0x22: return 23
        case 0x23: return 22
        case 0x24: return 26
        case 0x25: return 28
        case 0x26: return 25
        case 0x27: return 29
        case 0x28: return 27
        case 0x29: return 24
        default: return nil
        }
    }
}
