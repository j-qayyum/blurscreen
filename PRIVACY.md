# ScreenTuck privacy policy

This describes the ScreenTuck 1.0.5 Mac app by Jehanzeb Qayyum.

## What stays on your Mac

ScreenTuck places movable windows above your desktop. At 100% opacity they are solid. At lower opacity macOS provides the visual effect behind the tint. The app does not capture, record, read or upload the underlying screen contents. It does not request Screen Recording or Accessibility permission.

The app registers the chosen keyboard shortcut with macOS. While you change your shortcut, the Settings window listens locally for the combination you press. ScreenTuck does not log your typing.

Preferences include your shortcut, box limit, color and opacity. They stay in local macOS preferences. Box positions exist in memory while the app is running. Quitting removes the boxes. Removing the app can leave preferences behind.

## Connections and support

The app has no account system, analytics SDK, advertising, automatic update checks or network client entitlement. Choosing **Support Me…** opens Ko-fi in your default browser. The app does not process payments. Visiting GitHub, GitHub Pages or Ko-fi, using Homebrew, or sharing through a meeting app is subject to those services’ own practices.

## Verify or ask a question

Review the [privacy manifest](Resources/PrivacyInfo.xcprivacy), [sandbox entitlements](Resources/ScreenTuck.entitlements), [settings](Sources/Settings.swift), [shortcut handler](Sources/Shortcut.swift) and [overlay code](Sources/BlurPanel.swift). For concerns about a possible leak, use [private vulnerability reporting](https://github.com/j-qayyum/screentuck/security/advisories/new). Use fictional data in examples.
