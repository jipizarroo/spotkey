import AppKit
import SpotKeyCore

enum SpotifyResult: Sendable {
    case ok, automationDenied, notInstalled, failed
}

/// Controls the Spotify desktop app with Apple Events.
@MainActor
final class SpotifyClient {
    nonisolated static let bundleID = "com.spotify.client"

    private let queue = DispatchQueue(label: "SpotKey.spotify", qos: .userInteractive)
    private var isLaunching = false

    var isRunning: Bool {
        NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID)
            .contains { !$0.isTerminated }
    }

    func perform(_ command: SpotifyCommand) async -> SpotifyResult {
        switch command {
        case .playPause:
            // While opening, playback is already on its way; a toggle would pause it.
            isLaunching ? .ok : await send("PlPs")
        case .next: await send("Next")
        case .previous: await send("Prev")
        case .launchAndPlay: await launchAndPlay()
        }
    }

    private func launchAndPlay() async -> SpotifyResult {
        guard !isLaunching else { return .ok }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID)
        else { return .notInstalled }

        isLaunching = true
        defer { isLaunching = false }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        do {
            _ = try await NSWorkspace.shared.openApplication(at: url, configuration: configuration)
        } catch {
            return .failed
        }

        // Spotify ignores commands until it finishes loading, so retry for ~15 s.
        for _ in 0..<30 {
            try? await Task.sleep(for: .milliseconds(500))
            guard isRunning else { return .failed }
            if await isPlaying() { return .ok }
            if case .automationDenied = await send("Play") { return .automationDenied }
        }
        return .failed
    }

    private func send(_ eventID: String) async -> SpotifyResult {
        await withCheckedContinuation { continuation in
            queue.async {
                do {
                    _ = try AppleEvent.make("spfy", eventID).sendEvent(options: .waitForReply, timeout: 2)
                    continuation.resume(returning: .ok)
                } catch {
                    let denied = (error as NSError).code == Int(errAEEventNotPermitted)
                    continuation.resume(returning: denied ? .automationDenied : .failed)
                }
            }
        }
    }

    private func isPlaying() async -> Bool {
        await withCheckedContinuation { continuation in
            queue.async {
                let reply = try? AppleEvent.getProperty("pPlS")
                    .sendEvent(options: .waitForReply, timeout: 2)
                let state = reply?.paramDescriptor(forKeyword: keyDirectObject)?.enumCodeValue
                continuation.resume(returning: state == fourCC("kPSP"))
            }
        }
    }
}

/// Codes come from Spotify.app/Contents/Resources/Spotify.sdef.
private enum AppleEvent {
    static func make(_ eventClass: String, _ eventID: String) -> NSAppleEventDescriptor {
        NSAppleEventDescriptor(
            eventClass: fourCC(eventClass),
            eventID: fourCC(eventID),
            targetDescriptor: NSAppleEventDescriptor(bundleIdentifier: SpotifyClient.bundleID),
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
    }

    static func getProperty(_ property: String) -> NSAppleEventDescriptor {
        let specifier = NSAppleEventDescriptor.record()
        specifier.setDescriptor(.init(typeCode: fourCC("prop")), forKeyword: fourCC("want"))
        specifier.setDescriptor(.init(enumCode: fourCC("prop")), forKeyword: fourCC("form"))
        specifier.setDescriptor(.init(typeCode: fourCC(property)), forKeyword: fourCC("seld"))
        specifier.setDescriptor(.null(), forKeyword: fourCC("from"))

        let event = make("core", "getd")
        if let object = specifier.coerce(toDescriptorType: fourCC("obj ")) {
            event.setParam(object, forKeyword: keyDirectObject)
        }
        return event
    }
}

private func fourCC(_ code: String) -> FourCharCode {
    code.utf8.reduce(0) { $0 << 8 | FourCharCode($1) }
}
