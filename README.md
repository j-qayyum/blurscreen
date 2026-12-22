# BlurScreen

BlurScreen is an open-source macOS 13+ menu bar utility by Jehanzeb Qayyum for placing movable blur overlays anywhere on your desktop.

[Download BlurScreen](https://github.com/j-qayyum/blurscreen/releases/latest) for Apple silicon or Intel. Unzip the download and move the app to your personal Applications folder (`~/Applications`). The build is ad hoc-signed, so macOS may block it because it lacks Apple notarization.

- Press **⌃⌥⇧B** or choose **New Blur Box** from the menu bar. Each press adds a blur box on the display under the pointer.
- Drag anywhere inside a blur box to move it. Drag the lower-right grip to resize it. Click **×** to remove it.
- Choose **Clear All Blur Boxes** to remove every box.
- Open **Settings** to record a shortcut or set the maximum from 1 to 10. The default is 10. Lowering the limit closes the newest boxes first.
- Use **Blur box color** and **Transparency** in Settings to change the look of open and new boxes. The default is a solid blue box at 0% transparency. Transparency ranges from 0% to 75%.

Each blur box uses an AppKit visual effect composited by macOS. The app registers a single global shortcut and needs no screen capture, Accessibility permission, network access, or background polling. Sharing an individual app window can omit the blur boxes.

## Run locally

The included build script requires macOS and Apple Command Line Tools. It creates an optimized, universal, sandboxed app with a local ad hoc signature.

```sh
./Scripts/build-local.sh
open ".build/BlurScreen.app"
```

The menu bar icon is a viewfinder. Reopening the running app opens Settings.

Set `BlurScreenSupportURL` in `Resources/Info.plist` to an HTTPS address to show **Support Me…** in the menu bar menu.

## Feedback

If you try BlurScreen, tell me what you use it for or what would make it easier to use. [Open an issue](https://github.com/j-qayyum/blurscreen/issues)

## License

BlurScreen is available under the [MIT License](LICENSE).
