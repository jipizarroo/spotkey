# SpotKey: make Mac media keys always control Spotify

Do your Mac's play/pause keys control YouTube, Chrome or Apple Music instead of Spotify? SpotKey is a small, free menu bar app that fixes that.

- **Play/pause, next and previous** always go to Spotify.
- **Spotify closed?** Press play to open it and start the music.
- **Lightweight:** native Swift, with no tracking and no browser extension.

## Install

You need macOS 26 or later, the Spotify desktop app, and Swift 6.2 or later (included in Apple's Command Line Tools: `xcode-select --install`).

```sh
git clone https://github.com/jipizarroo/spotkey.git
cd spotkey
./build.sh
cp -R build/SpotKey.app /Applications/
open /Applications/SpotKey.app
```

When macOS asks, allow **Accessibility** (to receive the media keys) and **control of Spotify** (to send it commands).

## FAQ

**How do I stop the play key from opening Apple Music?**
Keep SpotKey running. The play key opens Spotify instead.

**Does it work with AirPods or headphone buttons?**
Probably not. macOS handles those separately.

**Why does macOS ask for Accessibility again after I rebuild?**
Local builds aren't signed with a developer certificate. If you have one, set `SIGN_IDENTITY` when running `./build.sh`.

## Contributing

Bug reports are welcome in [issues](https://github.com/jipizarroo/spotkey/issues). Pull requests are closed, but feel free to fork. Run the tests with `./test.sh`.

## Credits

Inspired by [Beardie](https://github.com/vityevato/beardie) by Roman Sokolov, which supports many more players and browsers. SpotKey doesn't include Beardie's code and isn't affiliated with Spotify.

## License

[MIT](LICENSE)
