# SpotKey

A tiny macOS menu bar app that makes your media keys always control Spotify, even when a browser tab or another player is active.

- Play/pause, next and previous go to Spotify.
- If Spotify is closed, play opens it in the background and starts the music.
- No third-party dependencies, analytics or auto-updater.

SpotKey is an independent project and is not affiliated with Spotify.

## Install

Requires macOS 26 or later, Swift 6.2 or later (Xcode or the Command Line Tools) and the Spotify desktop app.

```sh
./build.sh
cp -R build/SpotKey.app /Applications/
open /Applications/SpotKey.app
```

macOS asks for two permissions:

- **Accessibility**, to receive the media keys before other apps do.
- **Automation**, to send commands to Spotify.

Local builds are ad-hoc signed, so macOS may ask for Accessibility again after each rebuild. Set `SIGN_IDENTITY` when running `build.sh` to use your own certificate.

## Limitations

Headphone buttons (such as AirPods) may not go through SpotKey, because macOS handles them separately.

## Development

Run the tests with `./test.sh`.

## Contributing

This is a personal project and doesn't accept pull requests. Feel free to fork it.

## Credits

SpotKey was inspired by [Beardie](https://github.com/vityevato/beardie) by Roman Sokolov, which controls many media players and browsers from the keyboard. If you need more than Spotify, try it. SpotKey is a separate implementation and doesn't include Beardie's code.

## License

[MIT](LICENSE)
