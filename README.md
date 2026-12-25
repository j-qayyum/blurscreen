# ScreenTuck

ScreenTuck is a free, open-source Mac menu bar app that lets you blur or cover selected parts of your screen during full-desktop sharing and recording. Use movable, resizable privacy overlays to hide names, messages or account numbers before a meeting or demo.

[Download ScreenTuck 1.0.5 for Mac](https://github.com/j-qayyum/screentuck/releases/download/v1.0.5/ScreenTuck-1.0.5-macOS.zip) · [ScreenTuck website](https://j-qayyum.github.io/screentuck/) · [Watch the 30-second walkthrough](https://j-qayyum.github.io/screentuck/#demo) · [Support me on Ko-fi](https://ko-fi.com/jehanzebqayyum)

<img src="docs/images/meeting-example.png" width="720" alt="A solid grey box covers a fictional account number while the reporting period, customer and status remain visible.">

## When to use it

| Scenario | What to show | What to cover |
| --- | --- | --- |
| Customer support call | A delivery update | The customer’s phone number and home address |
| Finance review | A payment status or monthly total | Account numbers and individual transactions |
| Training recording | The steps in a workflow | Names, email addresses and profile pictures |
| Internal product demo | A dashboard or feature | Client names and private notes in a sidebar |

If a sanitized copy or a demo account will work, use it first. ScreenTuck is useful when you need to show several apps on one desktop and a private field sits beside the information you need to explain.

## Install or upgrade

Version 1.0.5 is a **487 KB** download. At 100% opacity, ScreenTuck skips the blur effect entirely. It creates the effect only for translucent boxes.

[Privacy policy](PRIVACY.md) · [Verify a download](SECURITY.md#check-a-download) · [Report a vulnerability privately](https://github.com/j-qayyum/screentuck/security/advisories/new)

### Homebrew

Choose either Homebrew or the ZIP to avoid duplicate installations. This [third-party tap](https://github.com/j-qayyum/homebrew-tap) is maintained by the app author and checks the same ZIP against a pinned SHA-256 digest. The same Apple notarization limitation applies to both methods.

```sh
brew install --cask j-qayyum/tap/screentuck
```

[Review the cask](https://github.com/j-qayyum/homebrew-tap/blob/main/Casks/screentuck.rb) before trusting it. Quit the app before updating with `brew update` followed by `brew upgrade --cask screentuck`. To remove the Homebrew copy, use `brew uninstall --cask screentuck`.

### Download the ZIP

The universal ZIP runs on macOS 13 or later, on Apple silicon and Intel. Quit any earlier copy, unzip the download, move ScreenTuck to your personal Applications folder (`~/Applications`) and open it. Look for the viewfinder icon in the menu bar. Reopening the running app opens Settings.

This build is ad hoc-signed and lacks Apple notarization. macOS may block it. See the [release notes and ZIP checksum](https://github.com/j-qayyum/screentuck/releases/tag/v1.0.5) or [build from source](#run-locally).

To check the download, save [SHA256SUMS.txt](https://github.com/j-qayyum/screentuck/releases/download/v1.0.5/SHA256SUMS.txt) in the same folder as the ZIP. Run `shasum -a 256 -c SHA256SUMS.txt` there. The expected result is `ScreenTuck-1.0.5-macOS.zip: OK`.

## How to use ScreenTuck

Look for the **four white corners** in the Mac menu bar. Click that icon and choose **New Blur Box**. The menu below shows a custom shortcut. The default is **⌃⌥⇧B**.

<img src="docs/images/menu-bar.png" width="285" alt="ScreenTuck’s viewfinder icon to the left of the lock, with New Blur Box highlighted in the open menu.">

1. **Prepare the desktop before sharing.** Close unrelated windows, silence notifications and open the page you plan to show.
2. **Add a box.** Move the pointer to the display you want to share. Press **⌃⌥⇧B** (Control + Option + Shift + B) or choose **New Blur Box** from the menu bar. Repeat for other areas.
3. **Position it.** Drag inside the box to move it. Pull the lower-right grip to resize it. Cover the entire field with a little room around the edges.
4. **Check the audience view.** Keep **Box opacity** at **100%** for sensitive details. Verify that the boxes appear in your meeting app’s full-desktop preview or a short test recording using sample data. Sharing an individual window can omit overlays.
5. **Check again after changes.** The boxes stay in place when you scroll, switch tabs or move a window. Pause sharing before making changes, reposition the boxes and check the preview again.
6. **Stop sharing or recording first.** Click **×** to remove one box or choose **Clear All Blur Boxes** from the menu bar.

## Settings

<img src="docs/images/settings.png" width="448" alt="ScreenTuck Settings with the default keyboard shortcut, ten-box limit, grey color and Box opacity set to 100%.">

- **Box opacity** replaces Transparency. A new installation starts at 100% for solid coverage. Lower values reveal more of the blurred background. The choices run from 5% to 95% in ten-point steps, plus 100%. Only the color fades, so the macOS blur stays at full strength underneath.
- **Upgrading** preserves the old appearance where possible. For example, 5% transparency becomes 95% opacity. A value between steps rounds toward more coverage. Check your setting before sharing.
- **Blur box color** and opacity apply to all open and new boxes. Grey is the default.
- **New blur box shortcut** lets you record a different key combination. Choose **Reset** to restore the default.
- **Maximum blur boxes** ranges from 1 to 10. The default is 10. Lowering the limit closes the newest boxes first.

## Privacy and compliance

ScreenTuck can help a presenter show only what the audience needs. This supports the practice of [data minimisation](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/data-protection-principles/a-guide-to-the-data-protection-principles/data-minimisation/). Follow your organisation’s rules about who may see the data and whether recording is permitted.

**A box covers a screen position.** It does not detect personal data, redact the original file, restrict access or guarantee compliance. Anyone with the original document still has its contents. Review recordings before distributing them. Use a properly redacted copy when sending files.

ScreenTuck uses a global shortcut and native macOS visual effects. It needs no screen capture or Accessibility permission and does no background polling. The optional **Support Me…** link opens Ko-fi in your browser.

## Run locally

The build script requires macOS and Apple Command Line Tools. It creates an optimized, universal, sandboxed app with a local ad hoc signature.

```sh
./Scripts/build-local.sh
open ".build/ScreenTuck.app"
```

To test opacity, resizing and control visibility in a macOS desktop session, run these commands after building.

```sh
swiftc Sources/BlurPanel.swift Sources/Settings.swift Sources/Shortcut.swift Tests/Transparency/main.swift -o .build/check-opacity
.build/check-opacity
```

Set `ScreenTuckSupportURL` in `Resources/Info.plist` to an HTTPS address to show **Support Me…** in the menu bar.

## Feedback and license

[Report a problem or suggest a feature](https://github.com/j-qayyum/screentuck/issues). Please use fictional data in any screenshots.

ScreenTuck is made by Jehanzeb Qayyum and distributed under the [MIT License](LICENSE). Choose **License…** in the menu bar to read it offline.
