# ScreenTuck security

## Report a vulnerability

[Send a private report to the maintainer](https://github.com/j-qayyum/screentuck/security/advisories/new). Include the macOS and ScreenTuck versions, the share mode, steps to reproduce with fictional data and what the viewer could see. Please leave personal data, credentials and real customer screenshots out of reports. For non-sensitive bugs, use [GitHub Issues](https://github.com/j-qayyum/screentuck/issues).

## Check a download

Download the ZIP and SHA256SUMS.txt from the same [GitHub release](https://github.com/j-qayyum/screentuck/releases/latest). In the folder containing both files, run the following command before opening the ZIP.

```sh
shasum -a 256 -c SHA256SUMS.txt
```

Look for the ZIP filename followed by `OK`. Stop if it fails. A matching digest checks that the bytes match the published file. Someone able to replace both files could also change the checksum.

After unzipping, you can inspect the signature and sandbox entitlements with macOS tools.

```sh
codesign --verify --strict --all-architectures ScreenTuck.app
codesign -dv --verbose=2 ScreenTuck.app
codesign -d --entitlements - ScreenTuck.app
```

The current build uses an ad hoc signature with the hardened runtime and App Sandbox. It has no Apple Developer ID or Apple notarization. An ad hoc signature does not establish the publisher’s identity. macOS may block launch. Leave Gatekeeper enabled and follow your organisation’s software policy. You can also review [the build script](Scripts/build-local.sh) and [compile locally](README.md#run-locally).

## Limits of protection

A box covers a position on your desktop. It cannot redact files, follow changing content, prevent other apps from capturing a window separately or guarantee that a viewer sees the same pixels. Use 100% opacity, test the audience view with fictional data, and pause sharing before scrolling or moving content. Stop sharing before removing boxes, updating or quitting ScreenTuck.

[Privacy policy](PRIVACY.md) · [Apple’s guide to opening Mac apps safely](https://support.apple.com/en-us/102445)
