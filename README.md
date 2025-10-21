# 🚀 Leetingo - LeetCode Streak Tracker

**A beautiful Flutter mobile app that tracks your LeetCode progress with real-time streak updates!**

📱 **[Download APK](Leetingo.apk)** 

> 💡 **Quick Start**: Download `Leetingo.apk` from this repository and install on your Android device - no building required!

</div>

---

## 📖 Overview

**Leetingo** is a complete Flutter mobile application that connects to the LeetCode GraphQL API to display your coding journey. Track your daily streaks with real-time submission checking, monitor your problem-solving progress, and stay motivated with home-screen widgets and dark mode support!

### ✨ Key Highlights

- ✅ **Real-Time Streak Tracking** - Instantly see if you've solved today's problem
- 📊 **Comprehensive Stats** - View your Easy/Medium/Hard problem counts, global ranking, and more
- 🏠 **Home Screen Widget** - Beautiful Android widget with emoji indicators (✅ solved, ⚠️ pending)
- 📴 **Offline Support** - Access cached data even without internet
- 🎨 **Dark/Light Theme** - Beautiful Material 3 design with theme toggle
- ⚡ **Fast Updates** - Checks recent submissions for immediate streak feedback
- 🚀 **Easy Sharing** - Share the APK with friends so they can track their own progress!

---

## 🎯 Features

### 1. **Authentication**
- Simple login screen where users enter their LeetCode username
- Secure storage using SharedPreferences
- Support for logout and account switching
- Automatic redirect to dashboard after login

### 2. **Dashboard Screen**
- **Profile Display**: Avatar, username, and global ranking
- **Problem Stats**: Total problems solved broken down by difficulty (Easy/Medium/Hard)
- **Real-Time Streak**: Shows LeetCode official streak with instant today's completion status
- **Emoji Indicators**: ✅ if solved today, ⚠️ if not solved yet
- **Local Streak Calculation**: Counts consecutive days from recent submissions
- **Manual Refresh**: Pull down or tap button to fetch latest data
- **Settings Access**: Quick access to theme toggle and account settings
- **Material 3 Design**: Beautiful, modern UI with dark/light theme support

### 3. **Real-Time Submission Checking**
- Fetches your last 100 accepted submissions via LeetCode GraphQL API
- Instantly checks if you solved any problem today (UTC timezone)
- Calculates local streak from actual submission dates
- Updates home widget immediately when you solve a problem
- No waiting for LeetCode's slow calendar updates!

### 4. **Smart Streak Calculation**
- **Current Streak**: Calculated from submission calendar (more accurate)
- **Longest Streak**: Finds maximum consecutive days from your history
- **Today Status**: Real-time check using recent submissions API
- **Timezone Aware**: Uses UTC for consistent date comparisons

### 5. **Home-Screen Widget (Android)**
- **Emoji-Based Design**: 
  - ✅ Check mark when today's problem is solved
  - ⚠️ Warning emoji when not solved yet
  - Shows current streak count and username
- **Auto-Updates**: Refreshes automatically and on manual refresh
- **Interactive**: Tap to open the app
- Powered by `home_widget` package

### 6. **Dark/Light Theme**
- Full dark mode support with beautiful Material 3 colors
- Theme toggle in settings screen
- Persists theme preference across app restarts
- Smooth theme transitions

### 7. **Settings Screen**
- **Theme Toggle**: Switch between dark and light mode
- **Account Info**: View current username
- **Clear Cache**: Remove all cached data
- **Logout**: Sign out and switch accounts
- **App Version**: Display current version

### 8. **Networking & API**
- Connects to `https://leetcode.com/graphql`
- Three main queries:
  - `getUserProfile`: Profile, ranking, and stats
  - `getUserStreak`: Calendar and streak data
  - `getRecentSubmissions`: Last 100 accepted submissions
- Local caching for offline access
- Graceful error handling with fallback to cached data
- Uses `http` package with custom GraphQL queries

### 9. **Offline Support**
- Cached profile, stats, and streak available offline
- Cached today's status for instant display
- Seamless sync when connection restored
- Cache validation with timestamps

### 10. **Architecture**
- **State Management**: Provider for clean state handling
- **Services Layer**: API, Cache, Submission, and Widget services
- **Models**: Profile, Stats, Streak, Submission, TodayStatus
- **Async Operations**: All network calls use Future and async/await
- **Local Storage**: SharedPreferences for caching
- **Modular Structure**: Well-organized code for easy maintenance

### 11. **Build & Share**
- Configured for standalone Android builds
- Generate signed APK or App Bundle
- **Share with friends** - They can install and track their own LeetCode progress!
- No backend required - connects directly to LeetCode's public API

---

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point with theme provider
├── screens/
│   ├── login_screen.dart          # Username login screen
│   ├── dashboard_screen.dart      # Main stats dashboard
│   └── settings_screen.dart       # Settings and theme toggle
├── providers/
│   ├── user_provider.dart         # User data state management
│   └── theme_provider.dart        # Theme state management
├── services/
│   ├── api_service.dart           # LeetCode GraphQL API handler
│   ├── cache_service.dart         # Local data caching
│   ├── submission_service.dart    # Real-time submission checking
│   └── widget_service.dart        # Home widget updates
├── widgets/
│   ├── streak_widget.dart         # Streak display with emoji
│   ├── stats_card.dart            # Problem stats card
│   └── profile_header.dart        # User profile header
├── models/
│   ├── profile.dart               # User profile model
│   ├── stats.dart                 # Problem stats model
│   ├── streak.dart                # Streak data model (with calculations)
│   └── submission.dart            # Submission and TodayStatus models
└── utils/
    ├── constants.dart             # App constants, API queries, and keys
    └── theme.dart                 # Material 3 light/dark themes
```

---

## 🛠️ Installation

### Option 1: Download Ready-to-Use APK (Recommended for Users)

**Just want to use the app?** Download and install the pre-built APK:

1. **Download**: Get `Leetingo.apk` from the repository
2. **Install**: Transfer to your Android device and install
3. **Done**: Open the app and enter your LeetCode username!

> 💡 **No coding required!** The APK is ready to use out of the box.

### Option 2: Build from Source (For Developers)

#### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android device or emulator (API level 21+)

#### Setup Steps

1. **Clone or download this project**
   ```bash
   cd Leetingo
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Android permissions**
   Ensure `android/app/src/main/AndroidManifest.xml` includes:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
   <uses-permission android:name="android.permission.VIBRATE" />
   <uses-permission android:name="android.permission.WAKE_LOCK" />
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 📱 Usage

### First Launch
1. Open the app
2. Enter your LeetCode username on the login screen
3. Tap "Login" to proceed

### Dashboard
- View your profile, stats, and current streak
- Check if today's daily challenge is completed
- Pull down to refresh data manually
- Monitor your global ranking

### Adding Home Widget (Android)
1. Long-press on your home screen
2. Select "Widgets"
3. Find "Leetingo"
4. Drag the Leetingo streak widget to your home screen
5. Widget will display your current streak and status

### Notifications
- Receive a reminder at 8 PM if you haven't completed today's challenge
- Tap the notification to open the app

### Logout / Switch Accounts
- Use the logout option in the dashboard menu
- Enter a different LeetCode username to track another account

---

## 🏗️ Architecture

### State Management
- **Provider** or **Riverpod** for reactive state management
- Centralized state for user data, stats, and app settings

### Data Flow
```
User Input → API Service → Models → Provider/State → UI
                ↓
          Cache Service (Offline Support)
```

### Key Packages

| Package | Purpose |
|---------|---------|
| `http` | HTTP requests to LeetCode GraphQL API |
| `shared_preferences` | Local caching and settings storage |
| `home_widget` | Android home screen widget |
| `provider` | State management |

---

## 🔧 Dependencies

Add these to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
  shared_preferences: ^2.3.0
  home_widget: ^0.6.0
  provider: ^6.1.2
```

---

## 🚀 Build & Share

### Generate Debug APK
```bash
flutter build apk --debug
```

### Generate Release APK (Unsigned)
```bash
flutter build apk --release
```

### Generate Signed APK

1. **Create a keystore** (first time only):
   ```bash
   keytool -genkey -v -keystore ~/leetingo-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias leetingo
   ```

2. **Create `android/key.properties`**:
   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=leetingo
   storeFile=<path-to-keystore>/leetingo-key.jks
   ```

3. **Build signed APK**:
   ```bash
   flutter build apk --release
   ```

4. **Find APK at**: `build/app/outputs/flutter-apk/app-release.apk`

### Share with Friends
- Send the APK file directly via email, messaging apps, or file sharing
- Friends install the APK on their Android devices
- They enter their own LeetCode username to track their progress
- **No backend server needed** - everyone connects directly to LeetCode's API!

---

## 🎨 Customization

### Change App Theme
Edit `lib/utils/theme.dart` to customize colors, fonts, and Material 3 styling.

### Adjust Notification Time
Modify the notification scheduling logic in your notification service to change the 8 PM default reminder time.

### Widget Layout
Customize the home widget appearance in the widget configuration files.

---

## 🐛 Troubleshooting

### Common Issues

**Problem**: Widget not updating
- **Solution**: Check widget update intervals and ensure background permissions are granted

**Problem**: Network errors
- **Solution**: Verify internet connection and that LeetCode's GraphQL endpoint is accessible

**Problem**: Login fails
- **Solution**: Ensure the username is valid and exists on LeetCode

**Problem**: Notifications not working
- **Solution**: Check notification permissions in Android settings

---

## 🤝 Contributing

Contributions are welcome! Feel free to:
- Report bugs
- Suggest new features
- Submit pull requests
- Improve documentation

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

## 🙏 Acknowledgments

- **LeetCode** - For providing the GraphQL API
- **Duolingo** - Inspiration for the streak widget design
- **Flutter Community** - For excellent packages and support

---

## 📞 Contact & Support

If you have questions or need help:
- Open an issue on GitHub
- Check existing issues for solutions
- Review the Flutter and package documentation

---