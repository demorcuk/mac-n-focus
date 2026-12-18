<div align="center">

<img src="assets/MacNFocusLogo.png" alt="Mac n' Focus app icon" width="128">

# Mac n' Focus

**A calm, native macOS focus timer for your desktop and widgets.**

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://swift.org/)
[![WidgetKit](https://img.shields.io/badge/WidgetKit-macOS-2F80ED)](https://developer.apple.com/documentation/widgetkit)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

<img alt="Mac n' Focus timer preview" src="assets/banner.svg" width="720">

</div>

## Why Mac n' Focus

Mac n' Focus turns the Pomodoro method into a quiet desktop companion. Start a 25-minute focus session, take a 5-minute break, and keep the current timer visible wherever you use macOS widgets.

## Features

- 25-minute focus sessions
- 5-minute short breaks
- Native SwiftUI companion window
- Small and medium desktop widgets
- Shared timer state between the app and widget
- App Group persistence across launches
- Progress ring and live countdown
- Local-only timer data

## Project structure

```text
Mac-n-Focus/
├── Sources/FocusTimerCore/
│   ├── FocusTimer.swift       # Timer state and countdown behavior
│   ├── FocusTimerEntry.swift  # Widget timeline data
│   └── FocusTimerStore.swift  # App Group persistence
├── Tests/                  # Core timer tests
├── FocusTimerApp.swift     # macOS app entry point
├── FocusTimerView.swift    # SwiftUI companion window
└── FocusTimerWidget.swift  # WidgetKit timeline and views
```

## Requirements

- macOS 14 or later
- Xcode 16 or later
- Swift 6

## Getting started

This repository currently contains the reusable timer core and native macOS source files. Xcode was not available in the environment used to prepare the initial project.

### Download

The `release-3` branch includes a universal macOS DMG for the focus-timer companion app:

[Download Mac n' Focus 0.3.0](https://github.com/demorcuk/mac-n-focus/blob/release-3/dist/Mac-n-Focus-0.3.0-universal.dmg?raw=1)

The app is ad-hoc signed and not notarized, so macOS may require you to approve it under **System Settings → Privacy & Security**. This DMG contains the focus-timer companion app; the WidgetKit source is included separately and requires Xcode plus a configured App Group to build and share timer state.

1. Clone the repository.
2. Open `Package.swift` in Xcode or run `swift build`.
3. Create a macOS app project named **Mac n' Focus**.
4. Add the `FocusTimerCore` library to the app target.
5. Add `FocusTimerApp.swift` and `FocusTimerView.swift` to the app target.
6. Add `FocusTimerWidget.swift` to a new Widget Extension target.
7. Enable App Groups for both targets.
8. Register `group.com.demorcuk.MacNFocus` with your Apple Developer team and enable it for both targets.

## Development

```bash
swift build
swift test
Scripts/package-dmg.sh
```

## Roadmap

- [ ] Complete Xcode app and widget project
- [ ] Interactive widget controls
- [ ] Custom focus and break durations
- [ ] Focus session history
- [ ] Menu bar mode
- [ ] Notifications and sounds
- [ ] Widgets for control center
- [ ] iCloud sync

## Contributing

Bug reports and feature ideas are welcome. Open an issue with a clear description, the macOS version, and steps to reproduce any problem.

## License

Licensed under the [MIT License](LICENSE).
