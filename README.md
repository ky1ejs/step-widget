# Step Widget

A beautiful iOS app that displays your daily step count with Home Screen and Lock Screen widgets, powered by Apple HealthKit.

![iOS](https://img.shields.io/badge/iOS-17.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange)
![Xcode](https://img.shields.io/badge/Xcode-15.4+-blue)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

- **📱 Main App**: Clean, modern interface showing your current daily step count
- **🏠 Home Screen Widgets**: Multiple sizes (small, medium, large) to fit your Home Screen
- **🔒 Lock Screen Widgets**: Circular, inline, and rectangular widgets for iOS 16+ lock screens
- **♥️ HealthKit Integration**: Securely reads step data from Apple Health
- **🔄 Real-time Updates**: Widgets update throughout the day with your latest step count
- **🎨 Beautiful Design**: Gradient backgrounds and modern SwiftUI design

## Screenshots

### Main App
Displays your current step count with a beautiful gradient interface and easy refresh button.

### Home Screen Widgets
- **Small Widget**: Compact step counter
- **Medium Widget**: Step count with timestamp
- **Large Widget**: Detailed view with progress bar toward 10,000 step daily goal

### Lock Screen Widgets
- **Circular**: Compact circular display perfect for lock screen corners
- **Inline**: Single line of text showing step count
- **Rectangular**: Detailed progress view with goal tracking

## Requirements

- iOS 17.0 or later
- Xcode 15.4 or later
- Swift 5.9 or later
- iPhone or iPad with HealthKit support
- Apple Health app with step tracking enabled

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/step-widget.git
cd step-widget
```

### 2. Open in Xcode

```bash
cd StepWidget
open StepWidget.xcodeproj
```

### 3. Configure Signing

1. Select the **StepWidget** target in Xcode
2. Go to **Signing & Capabilities**
3. Select your development team
4. Repeat for **StepWidgetExtension** target

### 4. Configure App Group

The app uses App Groups to share data between the main app and widgets.

1. In Xcode, select the **StepWidget** target
2. Go to **Signing & Capabilities**
3. Update the App Group identifier from `group.com.stepwidget.shared` to match your bundle ID
4. Repeat for **StepWidgetExtension** target
5. Update the App Group identifier in the code:
   - `StepWidget/Shared/HealthKitManager.swift` (line 66 and 72)

### 5. Build and Run

1. Select your target device or simulator
2. Click **Run** (⌘R)
3. Grant HealthKit permissions when prompted

## Adding Widgets

### Home Screen Widget

1. Long press on your Home Screen
2. Tap the **+** button in the top left
3. Search for **Step Counter**
4. Choose your preferred size
5. Tap **Add Widget**

### Lock Screen Widget (iOS 16+)

1. Long press on your Lock Screen
2. Tap **Customize**
3. Tap on the widget area
4. Search for **Steps**
5. Select your preferred style (circular, inline, or rectangular)

## Architecture

### Main Components

- **StepWidgetApp**: Main app entry point using SwiftUI App lifecycle
- **ContentView**: Main UI displaying step count with refresh functionality
- **HealthKitManager**: Singleton service managing HealthKit interactions
- **StepCountWidget**: Home Screen widget implementation
- **StepCountLockScreenWidget**: Lock Screen widget variants

### Data Flow

1. Main app requests HealthKit authorization on launch
2. HealthKit manager fetches current day's step count
3. Data is saved to shared App Group UserDefaults
4. Widgets read from shared UserDefaults
5. Timeline provider schedules widget updates throughout the day

### Technologies Used

- **SwiftUI**: Modern declarative UI framework
- **HealthKit**: Apple's health data framework
- **WidgetKit**: Home and Lock Screen widget framework
- **App Groups**: Data sharing between app and extension
- **Observation Framework**: New Swift observation for state management

## Testing

The project includes unit tests for the HealthKit manager.

### Run Tests

```bash
# In Xcode
⌘U

# Or via command line
xcodebuild test \
  -project StepWidget/StepWidget.xcodeproj \
  -scheme StepWidget \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## CI/CD

The project includes a GitHub Actions workflow that:
- Builds the app for iOS Simulator
- Runs all unit tests
- Performs SwiftLint code quality checks
- Generates code coverage reports

Workflow runs on:
- Push to `main`, `develop`, or `claude/**` branches
- Pull requests to `main` or `develop`

## Privacy

This app takes privacy seriously:
- **Read-only access**: Only reads step count data, never writes
- **On-device processing**: All data stays on your device
- **No data collection**: No analytics, tracking, or data transmission
- **Transparent permissions**: Clear HealthKit permission requests

## Configuration

### Daily Step Goal

The default goal is 10,000 steps. To change it:

1. Open `StepWidget/StepWidgetExtension/StepCountWidget.swift`
2. Find `private var dailyGoal: Int { 10000 }`
3. Change to your preferred goal
4. Repeat for `StepCountLockScreenWidget.swift`

### Widget Update Frequency

Widgets update every 15 minutes by default. To change:

1. Open `StepWidget/StepWidgetExtension/StepCountWidget.swift`
2. Find the `getTimeline` function in `StepProvider`
3. Modify `hourOffset * 15` to your preferred interval

## Troubleshooting

### Widgets Not Updating

1. Ensure the main app has HealthKit permissions
2. Open the main app to trigger a data refresh
3. Check that App Group identifiers match in both targets
4. Try removing and re-adding the widget

### HealthKit Permission Denied

1. Open Settings → Privacy & Security → Health
2. Find your app
3. Enable "Steps" permission

### Build Errors

1. Ensure you're using Xcode 15.4 or later
2. Clean build folder (⌘⇧K)
3. Delete DerivedData
4. Verify all targets have valid signing certificates

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Roadmap

- [ ] Weekly and monthly step statistics
- [ ] Customizable daily goals
- [ ] Different widget color themes
- [ ] Distance and calories burned
- [ ] Complications for Apple Watch
- [ ] Interactive widgets (iOS 17+)

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with Swift and SwiftUI
- Uses Apple's HealthKit framework
- Inspired by the iOS design guidelines

## Support

If you encounter any issues or have questions:
- Open an issue on GitHub
- Check the troubleshooting section above
- Review Apple's HealthKit documentation

## Author

Created with ❤️ for iOS developers who want to track their daily steps

---

**Note**: This app requires a physical iOS device with HealthKit support for full functionality. The iOS Simulator has limited HealthKit capabilities.
