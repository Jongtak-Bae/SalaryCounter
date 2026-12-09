

# MotivCount – Real-Time Salary Tracker

**MotivCount** is an iOS app that visualizes your earnings in real time. Instead of waiting for your next payday, see how much you've earned throughout the day, right from your iPhone Home Screen or Lock Screen.

Designed to make your work feel tangible, MotivCount turns your salary into a live, continuously updating experience.

## Features

### Real-Time Earnings Tracking
- Calculate earnings based on salary, working hours, and work schedule.
- Watch your earnings accumulate in real time.
- Track progress throughout your working day.
- Support different salary periods and work schedules.

### Interactive Widgets
- **Home Screen Widgets:** Keep your earnings visible at a glance.
- **Lock Screen Widgets:** Check your earnings without unlocking your iPhone.
- **StandBy Widgets:** Display your earnings while your iPhone is charging.
- Multiple widget styles and layouts to suit different preferences.

### Personalization
- Choose from multiple visual styles.
- Customize widget backgrounds, fonts, and progress indicators.
- Adjust display preferences to create your own earnings dashboard.
- Preview and configure widget appearances through the built-in customizer.

### Designed for iOS
- Built entirely with SwiftUI.
- Native iOS interface and interactions.
- Dynamic widget updates powered by WidgetKit.
- Support for iOS Dynamic Type and accessibility considerations.

## Screenshots
<img width="1200" height="800" alt="Frame 231" src="https://github.com/user-attachments/assets/a8c9787d-ce3f-44fe-a053-0231b00108c6" />
<img width="1200" height="800" alt="Frame 16" src="https://github.com/user-attachments/assets/7f89582e-2f30-42d4-9734-345f566e248c" />


## Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Core application logic |
| SwiftUI | User interface |
| WidgetKit | Home Screen, Lock Screen, and StandBy widgets |
| App Intents | Interactive widget configuration |
| App Groups | Shared data between the main app and widgets |
| StoreKit | In-app purchases |

## Architecture Highlights

**Real-Time Earnings Calculation**

The app calculates accumulated earnings based on configurable salary and working schedules, providing a continuously updated representation of earned income.

**Widget Architecture**

WidgetKit extensions display earnings information across different iOS surfaces. App Groups enable data sharing between the main application and widget extensions.

**Configurable Widget System**

A reusable customization system allows users to configure different widget appearances, including backgrounds, typography, progress indicators, and display options.

## Requirements

- iOS 17.0+
- iPhone
- Xcode (for development)


## Monetization

MotivCount offers an optional premium upgrade through in-app purchases.

MotivCount Plus unlocks additional personalization options and premium experiences, including:
- Additional widget styles.
- Lock Screen widget customization.
- Premium app icons.
- Access to future premium features and updates.

## Product Philosophy

MotivCount explores a simple idea: making the invisible progress of work visible.

By turning time and salary into a continuously evolving visual experience, the app offers a different perspective on everyday work and personal productivity.

---

**Built with SwiftUI. Designed for iOS.**
