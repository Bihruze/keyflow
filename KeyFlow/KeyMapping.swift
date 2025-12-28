import Foundation
import Carbon

struct KeyMapping: Codable, Identifiable {
    var id = UUID()
    var name: String
    var sourceKeyCode: Int
    var sourceFlags: CGEventFlagWrapper
    var action: KeyAction
    var isEnabled: Bool

    func matches(keyCode: Int, flags: CGEventFlags) -> Bool {
        guard keyCode == sourceKeyCode else { return false }

        // Modifier kontrolü
        let relevantFlags: CGEventFlags = [.maskControl, .maskShift, .maskAlternate, .maskCommand]
        let currentRelevant = flags.intersection(relevantFlags)
        let expectedRelevant = sourceFlags.flags.intersection(relevantFlags)

        return currentRelevant == expectedRelevant
    }
}

// CGEventFlags Codable wrapper
struct CGEventFlagWrapper: Codable {
    var flags: CGEventFlags

    init(_ flags: CGEventFlags) {
        self.flags = flags
    }

    init(_ flags: [CGEventFlags]) {
        var combined = CGEventFlags()
        for flag in flags {
            combined.insert(flag)
        }
        self.flags = combined
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(UInt64.self)
        flags = CGEventFlags(rawValue: rawValue)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(flags.rawValue)
    }
}

enum KeyAction: Codable {
    case keyRemap(Int, CGEventFlags?)
    case screenshot
    case openApp(String)
    case runShellCommand(String)
    case none

    enum CodingKeys: String, CodingKey {
        case type, keyCode, flags, bundleId, command
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .keyRemap(let keyCode, let flags):
            try container.encode("keyRemap", forKey: .type)
            try container.encode(keyCode, forKey: .keyCode)
            try container.encode(flags?.rawValue, forKey: .flags)
        case .screenshot:
            try container.encode("screenshot", forKey: .type)
        case .openApp(let bundleId):
            try container.encode("openApp", forKey: .type)
            try container.encode(bundleId, forKey: .bundleId)
        case .runShellCommand(let command):
            try container.encode("runShellCommand", forKey: .type)
            try container.encode(command, forKey: .command)
        case .none:
            try container.encode("none", forKey: .type)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "keyRemap":
            let keyCode = try container.decode(Int.self, forKey: .keyCode)
            let flagsRaw = try container.decodeIfPresent(UInt64.self, forKey: .flags)
            let flags = flagsRaw.map { CGEventFlags(rawValue: $0) }
            self = .keyRemap(keyCode, flags)
        case "screenshot":
            self = .screenshot
        case "openApp":
            let bundleId = try container.decode(String.self, forKey: .bundleId)
            self = .openApp(bundleId)
        case "runShellCommand":
            let command = try container.decode(String.self, forKey: .command)
            self = .runShellCommand(command)
        default:
            self = .none
        }
    }
}

// Key code helper
struct KeyCodeHelper {
    static let keyNames: [Int: String] = [
        kVK_ANSI_A: "A", kVK_ANSI_B: "B", kVK_ANSI_C: "C", kVK_ANSI_D: "D",
        kVK_ANSI_E: "E", kVK_ANSI_F: "F", kVK_ANSI_G: "G", kVK_ANSI_H: "H",
        kVK_ANSI_I: "I", kVK_ANSI_J: "J", kVK_ANSI_K: "K", kVK_ANSI_L: "L",
        kVK_ANSI_M: "M", kVK_ANSI_N: "N", kVK_ANSI_O: "O", kVK_ANSI_P: "P",
        kVK_ANSI_Q: "Q", kVK_ANSI_R: "R", kVK_ANSI_S: "S", kVK_ANSI_T: "T",
        kVK_ANSI_U: "U", kVK_ANSI_V: "V", kVK_ANSI_W: "W", kVK_ANSI_X: "X",
        kVK_ANSI_Y: "Y", kVK_ANSI_Z: "Z",
        kVK_ANSI_0: "0", kVK_ANSI_1: "1", kVK_ANSI_2: "2", kVK_ANSI_3: "3",
        kVK_ANSI_4: "4", kVK_ANSI_5: "5", kVK_ANSI_6: "6", kVK_ANSI_7: "7",
        kVK_ANSI_8: "8", kVK_ANSI_9: "9",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4",
        kVK_F5: "F5", kVK_F6: "F6", kVK_F7: "F7", kVK_F8: "F8",
        kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
        kVK_Return: "Return", kVK_Tab: "Tab", kVK_Space: "Space",
        kVK_Delete: "Delete", kVK_Escape: "Escape",
        kVK_LeftArrow: "←", kVK_RightArrow: "→",
        kVK_UpArrow: "↑", kVK_DownArrow: "↓"
    ]

    static func name(for keyCode: Int) -> String {
        return keyNames[keyCode] ?? "Key \(keyCode)"
    }

    static func flagsDescription(_ flags: CGEventFlags) -> String {
        var parts: [String] = []
        if flags.contains(.maskControl) { parts.append("Ctrl") }
        if flags.contains(.maskShift) { parts.append("Shift") }
        if flags.contains(.maskAlternate) { parts.append("Option") }
        if flags.contains(.maskCommand) { parts.append("Cmd") }
        return parts.joined(separator: "+")
    }

    static func fullDescription(keyCode: Int, flags: CGEventFlags) -> String {
        let flagsStr = flagsDescription(flags)
        let keyStr = name(for: keyCode)
        if flagsStr.isEmpty {
            return keyStr
        }
        return "\(flagsStr)+\(keyStr)"
    }
}
