import AppKit
import Observation
import ServiceManagement
import SpotKeyCore

@MainActor @Observable
final class AppModel {
    enum Status {
        case active, paused, needsAccessibility, needsAutomation, notInstalled, tapFailed

        var label: String {
            switch self {
            case .active: "Media keys control Spotify"
            case .paused: "Paused"
            case .needsAccessibility: "Accessibility permission needed"
            case .needsAutomation: "Permission to control Spotify needed"
            case .notInstalled: "Spotify isn't installed"
            case .tapFailed: "Can't read media keys, retrying…"
            }
        }

        var icon: String {
            switch self {
            case .active: "playpause.fill"
            case .paused: "playpause"
            default: "exclamationmark.triangle"
            }
        }
    }

    private(set) var status = Status.paused
    var isEnabled = UserDefaults.standard.object(forKey: "enabled") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "enabled")
            refresh()
        }
    }

    @ObservationIgnored private let spotify = SpotifyClient()
    @ObservationIgnored private lazy var tap = MediaKeyTap { [weak self] in self?.handle($0) ?? false }
    @ObservationIgnored private var commandProblem: Status?

    init() {
        // "-skipPrompt YES" lets the build be smoke-tested without a system dialog.
        if isEnabled, !UserDefaults.standard.bool(forKey: "skipPrompt") {
            _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        }
        refresh()

        // Notices granted or revoked permissions and repairs a tap macOS turned off.
        Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3), tolerance: .seconds(1))
                self?.refresh()
                // Off the main actor: a slow reply must not delay media keys.
                let login = await Task.detached { SMAppService.mainApp.status }.value
                if let self, login != self.loginStatus { self.loginStatus = login }
            }
        }
    }

    /// SMAppService isn't observable, so keep a copy for the menu to track.
    private var loginStatus = SMAppService.mainApp.status

    var opensAtLogin: Bool {
        get { loginStatus == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() }
                else { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("SpotKey: couldn't change Open at Login: %@", error.localizedDescription)
            }
            loginStatus = SMAppService.mainApp.status
            // macOS may want the user to approve it there.
            if opensAtLogin != newValue { SMAppService.openSystemSettingsLoginItems() }
        }
    }

    func openPrivacySettings(_ pane: String) {
        let url = "x-apple.systempreferences:com.apple.preference.security?\(pane)"
        if let url = URL(string: url) { NSWorkspace.shared.open(url) }
    }

    private func refresh() {
        let new = currentStatus()
        if new != status { status = new }
    }

    private func currentStatus() -> Status {
        guard isEnabled else { tap.stop(); return .paused }
        guard AXIsProcessTrusted() else { tap.stop(); return .needsAccessibility }
        guard tap.ensureRunning() else { return .tapFailed }
        return commandProblem ?? .active
    }

    private func handle(_ press: MediaKeyPress) -> Bool {
        switch route(press, isSpotifyRunning: spotify.isRunning) {
        case .passThrough: return false
        case .swallow: return true
        case .perform(let command):
            Task {
                switch await spotify.perform(command) {
                case .ok: commandProblem = nil
                case .automationDenied: commandProblem = .needsAutomation
                case .notInstalled: commandProblem = .notInstalled
                case .failed: break // Transient, e.g. Spotify is quitting.
                }
                refresh()
            }
            return true
        }
    }
}
