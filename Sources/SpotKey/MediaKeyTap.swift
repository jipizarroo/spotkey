import AppKit
import SpotKeyCore

/// Intercepts media keys before macOS routes them to another player.
@MainActor
final class MediaKeyTap {
    /// Returns true to hide the key from the rest of the system.
    private let handler: (MediaKeyPress) -> Bool
    private var port: CFMachPort?
    private var source: CFRunLoopSource?

    init(handler: @escaping (MediaKeyPress) -> Bool) {
        self.handler = handler
    }

    /// Creates the tap if it is missing and repairs it if macOS disabled it.
    /// Safe to call repeatedly. Returns whether the tap is working.
    func ensureRunning() -> Bool {
        if let port {
            if CFMachPortIsValid(port) {
                if !CGEvent.tapIsEnabled(tap: port) { CGEvent.tapEnable(tap: port, enable: true) }
                if CGEvent.tapIsEnabled(tap: port) { return true }
            }
            stop()
        }

        let systemDefined = CGEventMask(1) << CGEventMask(NSEvent.EventType.systemDefined.rawValue)
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: systemDefined,
            callback: tapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        let source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        self.port = port
        self.source = source
        return true
    }

    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let port { CFMachPortInvalidate(port) }
        source = nil
        port = nil
    }

    fileprivate func handle(_ press: MediaKeyPress) -> Bool { handler(press) }

    fileprivate func reenable() {
        if let port { CGEvent.tapEnable(tap: port, enable: true) }
    }
}

/// Runs on the main run loop. It must return quickly, so it only decides;
/// talking to Spotify happens on another queue.
private func tapCallback(
    proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    let unchanged = Unmanaged.passUnretained(event)
    guard let userInfo else { return unchanged }
    let tap = Unmanaged<MediaKeyTap>.fromOpaque(userInfo).takeUnretainedValue()

    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        MainActor.assumeIsolated { tap.reenable() }
        return unchanged
    }

    // Decode a copy so AppKit never holds on to the event the system owns.
    guard type.rawValue == UInt32(NSEvent.EventType.systemDefined.rawValue),
          let copy = event.copy(),
          let nsEvent = NSEvent(cgEvent: copy),
          let press = MediaKeyPress(subtype: Int(nsEvent.subtype.rawValue), data1: nsEvent.data1)
    else { return unchanged }

    return MainActor.assumeIsolated { tap.handle(press) } ? nil : unchanged
}
