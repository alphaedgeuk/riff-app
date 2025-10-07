# Riff - AI-Powered Banking & Savings Platform

A modern, mobile-first banking application built with Flutter, featuring AI-powered savings agents and seamless account management. Integrated with Firebase for authentication and Griffin Banking API for account onboarding.

![Riff Banking App](assets/logos/riff_logo.svg)

## Features

### 🏠 Home Dashboard
- **Portfolio Overview**: Total value display with weighted interest rates
- **Banking Split**: Categorized view of accounts (Everyday, Instant Access, Term Saving)
- **Recent Transactions**: Quick access to transaction history
- **Analytics & Budgeting**: Spending vs. income analysis

### 🤖 AI Agent
- **Smart Saver Types**: Low, Average, and High saver profiles
- **Account Management**: Automated settings for Current, ISA, and Term accounts
- **Live Decisions**: Real-time agent recommendations for optimal savings
- **Portfolio Optimization**: Intelligent allocation across different account types

### 💰 Payments
- **Account Selector**: Easy switching between accounts
- **Multiple Payment Options**:
  - Pay someone (bank transfer/QR code)
  - Request money from friends
  - Transfer between accounts
- **Balance Tracking**: Monitor amounts owed to/from friends

### ⚙️ Settings
- Personal Details management
- Change Passcode
- Bank account connections
- Notification preferences
- Documents & statements
- Help & support
- Account closure options

### 🚀 Onboarding Flow
- Step-by-step account creation (6 steps)
- Griffin Banking API integration
- Veriff identity verification
- **Persistent Progress**: Automatic saving to local storage
- Resume from any step

## Tech Stack

- **Framework**: Flutter 3.9+
- **Language**: Dart
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Banking API**: Griffin Banking
- **Identity Verification**: Veriff
- **State Management**: StatefulWidget
- **Local Storage**: shared_preferences
- **Fonts**: Google Fonts (Inter)

## Project Structure

```
lib/
├── config/
│   ├── app_theme.dart          # App-wide theme configuration
│   └── firebase_config.dart    # Firebase initialization
├── screens/
│   ├── home/
│   │   └── home_page.dart      # Home dashboard
│   ├── agents/
│   │   └── agents_page.dart    # AI agent management
│   ├── pay/
│   │   └── pay_page.dart       # Payment interface
│   ├── settings/
│   │   └── settings_page.dart  # Account settings
│   ├── profile/
│   │   └── profile_page.dart   # User profile
│   ├── onboarding/
│   │   └── onboarding_flow.dart # Account creation flow
│   ├── auth/
│   │   ├── auth_gate.dart      # Authentication wrapper
│   │   └── email_verification_screen.dart
│   └── main_scaffold.dart      # Main app structure
├── widgets/
│   └── profile/
│       ├── profile_photo_upload_widget.dart
│       └── profile_name_widget.dart
└── main.dart                   # App entry point
```

## Getting Started

### Prerequisites

- Flutter SDK 3.9.2 or higher
- Dart SDK 3.9.2 or higher
- Firebase account and project
- Griffin Banking API credentials (for production)
- Veriff API credentials (for identity verification)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd firepit
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Add your Firebase configuration files:
     - `google-services.json` (Android)
     - `GoogleService-Info.plist` (iOS)
     - Firebase config in `web/index.html` (Web)

4. **Run the app**
```bash
# Development
flutter run

# Web
flutter run -d chrome

# Specific device
flutter run -d <device-id>
```

## Building for Production

### Web Deployment

Use the provided build script to ensure all icons are included:

**Windows:**
```bash
build_web.bat
```

**Mac/Linux:**
```bash
chmod +x build_web.sh
./build_web.sh
```

Or manually:
```bash
flutter build web --release --no-tree-shake-icons
```

### Deploy to Firebase Hosting

```bash
firebase deploy --only hosting
```

### Android

```bash
# APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## Configuration

### Theme Customization

The app uses Riff brand colors defined in `lib/config/app_theme.dart`:

- **Riff Green**: `#48D168`
- **Primary Black**: `#000000`
- **Accent Blue**: `#0099FF`
- **Background Gray**: `#F2F2F2`

### Firebase Configuration

Update Firebase settings in `lib/config/firebase_config.dart` and ensure your `firebase_options.dart` is properly configured.

## Key Features Implementation

### Local Storage
Onboarding progress is automatically saved using `shared_preferences`:
- User inputs persist across sessions
- Resume from last completed step
- Automatic data clearing on completion

### Responsive Design
- Mobile-first approach
- iPhone frame simulation on larger screens (>600px width)
- Optimized for 428x926 (iPhone 14 Pro Max)

### Navigation
- Bottom tab bar with 4 main sections
- Profile accessible from top-right icon
- Back navigation within profile stays in iPhone frame

## Development Notes

### Icon Tree-Shaking
By default, Flutter web builds use tree-shaking for icons. This project disables it to ensure all Material Icons are available. Use the provided build scripts or add `--no-tree-shake-icons` flag.

### Hot Reload/Restart
After adding plugins (like `shared_preferences`), a full app restart is required:
```bash
flutter run
```

Hot reload won't register native plugins.

## Troubleshooting

### Missing Icons in Web Build
- Use the build scripts or add `--no-tree-shake-icons` flag
- Clear browser cache with Ctrl+F5 (Windows) or Cmd+Shift+R (Mac)

### MissingPluginException
- Run `flutter clean`
- Run `flutter pub get`
- Fully restart the app (not just hot reload)

### Firebase Initialization Errors
- Verify Firebase configuration files are in place
- Check Firebase project settings match your app
- Ensure all required Firebase services are enabled

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Design Brief Compliance

This app implements the complete design brief including:

✅ Tab structure (Home, Agent, Pay, Settings)
✅ Portfolio overview with rates
✅ Banking split widgets
✅ Transactions list
✅ Analytics & budgeting
✅ Agent saver toggles and settings
✅ Payment flows (Pay, Request, Transfer)
✅ Complete settings menu
✅ Griffin onboarding integration
✅ Veriff identity verification
✅ Riff branding and color scheme

## License

This project is private and proprietary.

## Contact

For questions or support, please contact the development team.

---

Built with ❤️ using Flutter and Firebase
