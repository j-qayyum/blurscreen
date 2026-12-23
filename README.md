# BlurScreen

Cover private details before sharing your Mac desktop. BlurScreen is a free, open-source menu bar app by Jehanzeb Qayyum for macOS 13 and later.

[Watch the 15-second demo](https://j-qayyum.github.io/blurscreen/) · [Download for Mac](https://github.com/j-qayyum/blurscreen/releases/latest) · [Support me on Ko-fi](https://ko-fi.com/jehanzebqayyum)

Before sharing your full screen in a meeting, place a solid blur box over customer names, account numbers, or chat previews you want to keep private. Check the meeting app’s share preview before presenting. Sharing an individual app window can omit desktop overlays. Boxes stay in place when you scroll or move a window, so check the preview again after moving content.

## Install and use BlurScreen

The same ZIP works on Apple silicon and Intel. Unzip the download and move the app to your personal Applications folder (`~/Applications`). The build is ad hoc-signed, so macOS may block it because it lacks Apple notarization.

- Press **⌃⌥⇧B** or choose **New Blur Box** from the menu bar. Each press adds a blur box on the display under the pointer.
- Drag anywhere inside a blur box to move it. Drag the lower-right grip to resize it. Click **×** to remove it.
- Choose **Clear All Blur Boxes** to remove every box.
- Open **Settings** to record a shortcut or set the maximum from 1 to 10. The default is 10. Lowering the limit closes the newest boxes first.
- Use **Blur box color** and **Transparency** in Settings to change the look of open and new boxes. The default is a solid grey box at 0% transparency. Transparency ranges from 0% to 75%.

## Screenshots

<img src="docs/images/meeting-example.png" width="720" alt="A solid BlurScreen box hides the account number in a fictional quarterly review.">

<img src="docs/images/settings.png" width="448" alt="BlurScreen settings for the shortcut, maximum blur boxes, color, and transparency.">

Each translucent blur box uses an AppKit visual effect composited by macOS. The app registers a single global shortcut and needs no screen capture, Accessibility permission, network access, or background polling.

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

If you’d like to support development, visit [my Ko-fi page](https://ko-fi.com/jehanzebqayyum).

## License

BlurScreen is available under the [MIT License](LICENSE).
