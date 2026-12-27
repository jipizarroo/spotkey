public enum MediaKey: Equatable, Sendable {
    case playPause, next, previous
}

/// A media key event decoded from an `NSEvent.systemDefined` payload.
public struct MediaKeyPress: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        case down, autorepeat, up
    }

    public let key: MediaKey
    public let phase: Phase

    public init(key: MediaKey, phase: Phase) {
        self.key = key
        self.phase = phase
    }

    /// Returns nil for anything that isn't a transport key (volume, brightness, mouse...).
    public init?(subtype: Int, data1: Int) {
        guard subtype == 8 else { return nil } // NX_SUBTYPE_AUX_CONTROL_BUTTONS

        // Key codes from IOKit/hidsystem/ev_keymap.h. Apple keyboards send
        // FAST/REWIND for the F9/F7 keys; other keyboards send NEXT/PREVIOUS.
        switch (data1 >> 16) & 0xFFFF {
        case 16: key = .playPause
        case 17, 19: key = .next
        case 18, 20: key = .previous
        default: return nil
        }

        switch (data1 >> 8) & 0xFF {
        case 0x0A: phase = data1 & 1 == 1 ? .autorepeat : .down
        case 0x0B: phase = .up
        default: return nil
        }
    }
}
