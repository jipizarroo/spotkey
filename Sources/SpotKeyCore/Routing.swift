public enum SpotifyCommand: Equatable, Sendable {
    case playPause, next, previous, launchAndPlay
}

public enum Route: Equatable, Sendable {
    /// Let macOS handle the key as usual.
    case passThrough
    /// Hide the key from macOS without doing anything.
    case swallow
    /// Hide the key from macOS and run the command.
    case perform(SpotifyCommand)
}

public func route(_ press: MediaKeyPress, isSpotifyRunning: Bool) -> Route {
    // With Spotify closed, play opens it; there is nothing to skip.
    if !isSpotifyRunning, press.key != .playPause { return .passThrough }
    guard press.phase == .down else { return .swallow }

    return switch press.key {
    case .playPause: .perform(isSpotifyRunning ? .playPause : .launchAndPlay)
    case .next: .perform(.next)
    case .previous: .perform(.previous)
    }
}
