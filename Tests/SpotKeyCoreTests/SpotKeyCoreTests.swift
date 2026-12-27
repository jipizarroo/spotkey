import Testing
@testable import SpotKeyCore

private func data1(_ code: Int, _ state: Int, repeating: Bool = false) -> Int {
    code << 16 | state << 8 | (repeating ? 1 : 0)
}

@Test(arguments: [
    (16, MediaKey.playPause), (17, .next), (19, .next), (18, .previous), (20, .previous),
])
func decodesTransportKeys(code: Int, key: MediaKey) {
    #expect(MediaKeyPress(subtype: 8, data1: data1(code, 0x0A)) == .init(key: key, phase: .down))
    #expect(MediaKeyPress(subtype: 8, data1: data1(code, 0x0B)) == .init(key: key, phase: .up))
    #expect(MediaKeyPress(subtype: 8, data1: data1(code, 0x0A, repeating: true))
        == .init(key: key, phase: .autorepeat))
}

@Test func ignoresOtherEvents() {
    #expect(MediaKeyPress(subtype: 8, data1: data1(0, 0x0A)) == nil) // volume up
    #expect(MediaKeyPress(subtype: 8, data1: data1(7, 0x0A)) == nil) // mute
    #expect(MediaKeyPress(subtype: 7, data1: data1(16, 0x0A)) == nil) // mouse button
    #expect(MediaKeyPress(subtype: 8, data1: data1(16, 0x00)) == nil)
}

@Test(arguments: [
    (MediaKey.playPause, SpotifyCommand.playPause), (.next, .next), (.previous, .previous),
])
func controlsRunningSpotify(key: MediaKey, command: SpotifyCommand) {
    #expect(route(.init(key: key, phase: .down), isSpotifyRunning: true) == .perform(command))
    #expect(route(.init(key: key, phase: .autorepeat), isSpotifyRunning: true) == .swallow)
    #expect(route(.init(key: key, phase: .up), isSpotifyRunning: true) == .swallow)
}

@Test func playOpensSpotifyWhenClosed() {
    #expect(route(.init(key: .playPause, phase: .down), isSpotifyRunning: false) == .perform(.launchAndPlay))
    #expect(route(.init(key: .playPause, phase: .up), isSpotifyRunning: false) == .swallow)
    #expect(route(.init(key: .next, phase: .down), isSpotifyRunning: false) == .passThrough)
    #expect(route(.init(key: .previous, phase: .up), isSpotifyRunning: false) == .passThrough)
}
