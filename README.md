# macOS Matrix Screen Saver and Animated Wallpaper

The iconic Matrix digital rain for your Mac.

![macOS Matrix Screen Saver demo](docs/matrix-screensaver.gif)

## Features

- Digital rain, “Wake up, Neo” messages, and trace program.
- Customize the font, characters, speed, density, glow, and scan lines.
- Classic and Resurrections glyph styles, plus personalized intro messages.

## Standalone screen saver

Use this source tree for the hardened saver. Requires Apple silicon, macOS 15 or later, and Xcode Command Line Tools.

```bash
./build.sh
./tests.sh
```

For an Apple Development signature, use `make app` with mise Ruby 4 and a signing identity in your Keychain.
If Bundler reports missing gems, run `mise exec ruby@4 -- bundle install` once.
`dist/macos/MatrixScreenSaver.saver` links to the current build. Running `./build.sh` again replaces it with an ad-hoc build.

To install the verified build, run `./Scripts/install-saver.sh`. For an ad-hoc build and install in one step, run `./install.sh`.
Select **MatrixScreenSaver** in System Settings → Wallpaper → Screen Saver.
No wallpaper app, Homebrew, login item, or administrator access required.

The installer refuses to overwrite an existing saver. Uninstall a managed pair through its original installer first.
To remove a standalone copy, select another saver and move `~/Library/Screen Savers/MatrixScreenSaver.saver` to Trash. Preferences stay in place. Legacy commands are ignored.

The following options install the wallpaper pair separately. They do not install this local build.

## Animated wallpaper

Run the animation on your desktop with the included **Matrix Wallpaper** app. Use its menu bar icon to pause, stop, or open **Settings…**.

## Quick install

```bash
brew trust --cask patrickschaper/tap/matrix-screen-saver
brew install --cask patrickschaper/tap/matrix-screen-saver && open "/Applications/Matrix Wallpaper.app"
```

- **Wallpaper:** open **Matrix Wallpaper** in Applications.
- **Screen saver options:** **System Settings → Wallpaper → Screen Saver → MatrixScreenSaver → Options…**.

## Buy me a coffee

There is no spoon. There is coffee. Donations help fund the Apple Developer membership and development.

<a href="https://www.buymeacoffee.com/yesman82"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="150"></a><br>
<img src="docs/bmc_qr.png" alt="Buy Me a Coffee QR code" width="150">

## Install from a download

Download and extract the release archive. Open **Install.command** to install for your user account. Both installation methods install and update the app and screen saver together.

To restore a deleted screen saver, choose **Install Screen Saver** in the app menu or **Settings…**. Your settings and wallpaper stay unchanged. Select the restored saver in System Settings.

## Uninstall the pair

Homebrew:

```bash
brew uninstall --cask matrix-screen-saver
```

**Install.command** or **install-wallpaper.sh**:

```bash
/bin/bash "$HOME/Library/Application Support/MatrixWallpaper/Installation/product-lifecycle.sh" uninstall
```

Preferences are kept.

Moving or deleting the app also removes the screen saver. Allow 5–6 minutes while logged in. Restoring the app before cleanup cancels removal.

For Homebrew installs, run its uninstall command after manual removal.

## Requirements

- Mac with Apple silicon (M1 or later).
- macOS 15 Sequoia or later.
- Homebrew for the quick install above.

## Development

See the [developer documentation](docs/development.md) for setup and testing.
