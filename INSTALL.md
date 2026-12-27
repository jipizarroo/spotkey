# Installing SpotKey

SpotKey is free. You build it on your own Mac by copying and pasting a few commands. No coding or Apple Developer account needed.

- [I don't code](#i-dont-code)
- [Let an AI agent do it](#let-an-ai-agent-do-it)
- [Instructions for AI agents](#instructions-for-ai-agents)
- [Problems?](#problems)
- [Update](#update) · [Uninstall](#uninstall)

## I don't code

**Before you start:** open the Apple menu > **About This Mac** and check that you have macOS 26 or later. You also need the [Spotify desktop app](https://www.spotify.com/download/mac/).

1. **Open Terminal.** Press `⌘ Space`, type `Terminal` and press Return.

2. **Install Apple's free developer tools.** Paste this and press Return:

   ```sh
   xcode-select --install
   ```

   Click **Install** in the window that appears and wait for it to finish. If it says the tools are already installed, continue.

3. **Download and build SpotKey.** Paste all of this and press Return. It can take a few minutes:

   ```sh
   cd ~ && git clone https://github.com/jipizarroo/spotkey.git && cd spotkey && ./build.sh && cp -R build/SpotKey.app /Applications/ && open /Applications/SpotKey.app
   ```

4. **Allow Accessibility.** When macOS asks, open System Settings and turn on **SpotKey** under **Privacy & Security > Accessibility**. This lets it receive your media keys.

5. **Press play.** When macOS asks if SpotKey can control Spotify, click **Allow**.

6. **Optional:** click the SpotKey icon in the menu bar and turn on **Open at Login**.

That's it. SpotKey needs to stay open in the menu bar to work.

## Let an AI agent do it

If you use an agent that can run commands on your Mac, such as Claude Code or Codex, paste this:

```text
Install SpotKey on my Mac by following the "Instructions for AI agents" section of
https://github.com/jipizarroo/spotkey/blob/main/INSTALL.md
Review the source code before building it, and tell me when I need to approve something.
```

You still have to approve the macOS permissions yourself.

## Instructions for AI agents

1. Check the requirements. Stop and tell the user if one is missing:

   ```sh
   sw_vers -productVersion        # 26.0 or later
   swift --version                # Swift 6.2 or later
   ls -d /Applications/Spotify.app
   ```

   If Swift is missing, run `xcode-select --install` and ask the user to finish the installer window.

2. Clone and build. Don't use `sudo`:

   ```sh
   git clone https://github.com/jipizarroo/spotkey.git ~/spotkey
   cd ~/spotkey
   ./build.sh
   ```

   If `~/spotkey` or `/Applications/SpotKey.app` already exists, follow [Update](#update) instead.

3. Install, open and check that it's running:

   ```sh
   cp -R build/SpotKey.app /Applications/
   open /Applications/SpotKey.app
   pgrep -x SpotKey
   ```

4. Ask the user to do these steps. You can't do them, and you shouldn't try to bypass them:
   - Turn on SpotKey in **System Settings > Privacy & Security > Accessibility**.
   - Press play and click **Allow** when macOS asks to control Spotify.
   - Optionally, turn on **Open at Login** in SpotKey's menu.

5. Ask the user to confirm that play/pause controls Spotify. A running process alone doesn't prove that it works.

If another media key app is running, such as Beardie or BeardedSpice, tell the user it may conflict. Ask before closing or removing it.

## Problems?

**The menu bar icon is a warning triangle.** Click it to see which permission is missing.

**SpotKey is on in Accessibility but doesn't work.** This can happen after an update. Reset the permission, then allow it again when asked:

```sh
pkill -x SpotKey
tccutil reset Accessibility local.spotkey
open /Applications/SpotKey.app
```

**The build fails.** Run `swift --version`. If it's older than 6.2, update the Command Line Tools in **System Settings > General > Software Update**.

**Something else?** [Open an issue](https://github.com/jipizarroo/spotkey/issues) with your macOS version and the error message.

## Update

```sh
cd ~/spotkey && git pull && ./build.sh && { pkill -x SpotKey; rm -rf /Applications/SpotKey.app; cp -R build/SpotKey.app /Applications/ && open /Applications/SpotKey.app; }
```

macOS may ask for Accessibility again.

## Uninstall

Turn off **Open at Login** in SpotKey's menu, then run:

```sh
pkill -x SpotKey
rm -rf /Applications/SpotKey.app ~/spotkey
tccutil reset All local.spotkey
```
