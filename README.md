# NoteStack

A comprehensive academic resource platform designed specifically for AKTU (Dr. A.P.J. Abdul Kalam Technical University) students. Access study materials, track attendance, view previous year questions, and stay updated with university circulars - all in one place.

<p align="center">
  <img src="lib/screenshots/loading_screen.png" alt="Loading Screen" width="200"/>
  &nbsp;
  <img src="lib/screenshots/login_screen.png" alt="Login Screen" width="200"/>
  &nbsp;
  <img src="lib/screenshots/home_screen.png" alt="Home Screen" width="200"/>
  &nbsp;
  <img src="lib/screenshots/circulars.png" alt="Circulars Screen" width="200"/>
</p>

## 📋 Features

### Core Features
- **Welcome Dashboard**: Clean and intuitive home screen with quick access to all features
- **Side Navigation Drawer**: Easy access to Profile, About, and Sign Out options
- **Resources Section**: 
  - Complete AKTU curriculum for First Year (10 subjects)
  - Direct access to official syllabus PDFs
  - Previous Year Questions (PYQs) for odd and even semesters
  - Organized by subject with official AKTU codes
- **Attendance Tracking**: 
  - Smart attendance tracker with color-coded warnings
  - Visual indicators: Green (≥90%), Blue (75-89%), Yellow (60-74%), Red (<60%)
  - Add, delete, and manage attendance records
- **Live AKTU Circulars**: 
  - Real-time scraping of circulars from official university website
  - **Smart Background Sync**: Automatically checks for new circulars daily
  - **Offline Access**: Circulars and PDFs cached locally
  - **PDF Sharing**: Share circulars via native system share sheet
- **User Profile Management**:
  - View and edit profile information (Name, Username, Email)
  - Change password functionality
  - Sign out with confirmation
  - Profile data synced with Supabase
- **About Section**:
  - App information and features
  - Developer credits: Cloud Computing Cell, AKGEC
  - Version information
- **Authentication**: Secure email/password authentication via Supabase

### First Year Subjects (All with PYQs)
1. **Mathematics-I** (KAS-101T/KAS-103T) - Odd & Even Semester PYQs
2. **Mathematics-II** (KAS-201T/KAS-203T) - Odd & Even Semester PYQs
3. **Physics** (KAS-102T/KAS-104T) - Odd & Even Semester PYQs
4. **Chemistry** (KAS-202T/KAS-204T) - Odd & Even Semester PYQs
5. **Basic Electrical Engineering** (KAS-105T/KAS-205T) - Odd & Even Semester PYQs
6. **Basic Electronics Engineering** (KAS-106T/KAS-206T) - Odd & Even Semester PYQs
7. **Engineering Mechanics** (KAS-107T/KAS-207T) - Odd & Even Semester PYQs
8. **Programming for Problem Solving** (KAS-110T/KAS-210T) - Odd & Even Semester PYQs
9. **Engineering Graphics & Design** (KES-109T/KES-209T) - Odd & Even Semester PYQs
10. **Language Lab** (KNC-101/KNC-201) - Odd & Even Semester PYQs

## 🏗️ Project Structure

```
lib/
├── main.dart                     # App entry point
├── core/
│   ├── providers/
│   │   └── auth_provider.dart    # Riverpod auth state management
│   └── data/
│       └── resource_data.dart    # AKTU curriculum and PYQ data
├── features/
│   ├── auth/
│   │   └── screens/
│   │       ├── login_screen.dart
│   │       └── signup_screen.dart
│   ├── home/
│   │   └── screens/
│   │       ├── home_screen.dart          # Main dashboard
│   │       ├── profile_screen.dart       # User profile with edit
│   │       └── about_screen.dart         # App info and credits
│   ├── resources/
│   │   └── screens/
│   │       ├── resource_selection_screen.dart  # Year/semester selection
│   │       └── subject_list_screen.dart        # Subject list with PYQs
│   ├── attendance/
│   │   └── screens/
│   │       └── attendance_screen.dart    # Attendance tracker
│   └── circulars/
│       └── screens/
│           └── aktu_live_circulars_screen.dart  # Live circulars
├── models/
│   ├── circular.dart             # Circular data model
│   └── attendance.dart           # Attendance data model
├── services/
│   ├── supabase_service.dart     # Supabase database interaction
│   └── aktu_scraper_service.dart # Web scraping logic
└── shared/
    └── widgets/
        └── app_drawer.dart       # Navigation drawer
```

## 🛠️ Tech Stack

- **Framework**: Flutter 3.10.7
- **Language**: Dart SDK
- **State Management**: flutter_riverpod ^2.5.1
- **Backend**: Supabase (Database & Authentication)
  - User authentication with email/password
  - Profiles table for user data
  - Circulars database with auto-sync
- **Web Scraping**: `webview_flutter` with JavaScript injection
- **Networking**: `http` & `dio` for API calls and file downloads
- **Local Storage**: `path_provider` for caching PDFs
- **PDF Viewing**: `flutter_pdfview` for in-app PDF viewing
- **Sharing**: `share_plus` for native file sharing
- **Platform Support**: iOS, Android, Web, macOS, Linux, Windows

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  # State Management
  flutter_riverpod: ^2.5.1
  # Backend & Authentication
  supabase_flutter: ^2.2.0
  flutter_dotenv: ^5.1.0
  # Networking & Scraping
  http: ^1.2.1
  html: ^0.15.4
  webview_flutter: ^4.8.0
  dio: ^5.4.1
  # PDF Handling
  flutter_pdfview: ^1.3.2
  # File System & Sharing
  path_provider: ^2.1.2
  share_plus: ^12.0.1
  permission_handler: ^11.3.0
  # UI & Utilities
  url_launcher: ^6.3.0
  intl: ^0.19.0
  cupertino_icons: ^1.0.8
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.7 or higher
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Supabase account (for backend setup)

### Installation

1.  **Clone the repository**

    ```bash
    git clone https://github.com/shubham-pandey/notestack.git
    cd notestack
    ```

2.  **Install dependencies**
    ```bash
    flutter pub get
    ```

3.  **Set up Supabase**
    - Create a new project on [Supabase](https://supabase.com)
    - Create a `.env` file in the root directory
    - Add your Supabase credentials:
    ```env
    SUPABASE_URL=your_supabase_url
    SUPABASE_ANON_KEY=your_supabase_anon_key
    ```

4.  **Run the app**
    ```bash
    # For development
    flutter run
    
    # For release (Android APK)
    flutter build apk --release
    
    # For release (iOS)
    flutter build ios --release
    ```

## 📱 Screens

### Login/Signup Screen
- Email/password authentication
- New user registration
- Password validation
- Clean and modern UI with form validation

![Login Screen](lib/screenshots/login_screen.png)

### Home Screen
- Welcome message with user greeting
- Quick action cards:
  - **Resources**: Access study materials and PYQs
  - **Attendance**: Track class attendance
- **AKTU Circulars** button for latest updates
- Pull-to-refresh functionality
- Side navigation drawer

![Home Screen](lib/screenshots/home_screen.png)

### Resources Section
- **Year Selection**: First Year (consolidated Semester 1 & 2)
- **Subject List**: 10 theory subjects with official AKTU codes
- **Direct Syllabus Access**: Opens official AKTU syllabus PDFs
- **PYQ Selector**: Bottom sheets showing all available PYQs
- **Categorized by Semester**: Odd/Even semester organization
- Filters out practical subjects automatically

### Attendance Tracker
- Add new attendance records
- View all attendance with color-coded warnings:
  - 🟢 Green: ≥90% (Safe)
  - 🔵 Blue: 75-89% (Good)
  - 🟡 Yellow: 60-74% (Warning)
  - 🔴 Red: <60% (Critical)
- Delete attendance records
- Visual percentage display

### Profile Screen
- User avatar with initial
- Display user information:
  - Full Name
  - Username
  - Email address
- **Change Password** button with validation
- **Sign Out** button with confirmation dialog
- Fetches real-time data from Supabase profiles table
- Loading and error states

### About Screen
- App description and purpose
- Key features list with icons
- **Developer Information**:
  - Cloud Computing Cell
  - AKGEC (Ajay Kumar Garg Engineering College)
  - College address and details
- Version information (1.0.0)
- Copyright and credits

### Navigation Drawer
- User profile header with avatar, name, and email
- Menu options:
  - **Profile**: View and edit profile
  - **About**: App information
  - **Sign Out**: Logout with confirmation
- App version in footer

## 🔄 AKTU Circulars Integration

The app displays AKTU circulars using a WebView that loads content from:
```
https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx
```

**Features:**
- Real-time updates from the official AKTU portal
- JavaScript injection to display only the circulars table
- Responsive and scrollable interface
- Loading indicator during page render

## 🎨 UI/UX Design

- **Design Language**: Material Design 3
- **Color Scheme**: 
  - Primary: Blue (#2196F3)
  - Accent: Blue Accent
  - Success: Green
  - Warning: Yellow
  - Error: Red
- **Typography**: Roboto (default Material font)
- **Layout**: Responsive design that adapts to all screen sizes
- **Components**: 
  - Card-based UI for better content organization
  - Bottom sheets for contextual actions
  - Gradient headers for visual appeal
  - Color-coded status indicators
- **Navigation**: Drawer-based navigation with AppBar
- **Feedback**: Loading states, error messages, confirmation dialogs

## ⚙️ Build Configuration

### Android
- Minimum SDK: 21
- Target SDK: Latest

### iOS
- Minimum Deployment Target: 11.0

## 📝 Key Implementation Details

### State Management with Riverpod
```dart
// Auth Provider
final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.maybeWhen(
    data: (state) => state.session?.user,
    orElse: () => null,
  );
});

// Profile Provider
final profileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final user = ref.watch(currentUserProvider);
  return await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('id', user.id)
      .single();
});
```

### Attendance Color Coding
```dart
Color _getAttendanceColor(double percentage) {
  if (percentage >= 90) return Colors.green;      // Safe
  if (percentage >= 75) return Colors.blue;       // Good
  if (percentage >= 60) return Colors.yellow[700]!; // Warning
  return Colors.red;                              // Critical
}
```

### WebView Configuration for Circulars
```dart
WebViewController()
  ..setJavaScriptMode(JavaScriptMode.unrestricted)
  ..setBackgroundColor(const Color(0xFFF3F4F6))
  ..setNavigationDelegate(NavigationDelegate(...))
  ..loadRequest(Uri.parse(aktaCircularsUrl))
```

### Password Change Implementation
```dart
await Supabase.instance.client.auth.updateUser(
  UserAttributes(password: newPassword),
);
```

## 🔐 Security & Best Practices

- Uses Material Design 3 for modern UI standards
- Proper error handling for network requests
- Safe navigation in WebView
- URL validation before launching external links

## � Automatic AKTU Sync (Production Ready)

### Architecture
The app uses Supabase Edge Functions for automatic AKTU circular synchronization:

```
User App → Supabase Database ← Edge Function (daily at 2 AM UTC)
                                     ↓
                            AKTU Website (scraper)
```

### Features
- ✅ **Automatic Daily Sync**: Runs automatically at 2 AM UTC via cron job
- ✅ **Manual Pull-to-Refresh**: Users can manually sync by pulling down
- ✅ **Manual Refresh Button**: Tap the refresh icon in app bar
- ✅ **Duplicate Prevention**: Smart detection prevents duplicate entries
- ✅ **Department Auto-Detection**: Automatically categorizes circulars
- ✅ **Real-time Updates**: Users see latest circulars instantly
- ✅ **Comprehensive Logging**: Full audit trail of all syncs

### Manual Sync in App
```dart
// Pull down to refresh
RefreshIndicator(
  onRefresh: _manualSync,
  child: CircularsList(),
)

// Or tap the refresh button in app bar
IconButton(
  icon: Icons.refresh,
  onPressed: _manualSync,
)
```

### Deployment Status
- ✅ Edge Function: Deployed and ACTIVE
- ✅ Cron Job: Created (0 2 * * * UTC)
- ✅ Secrets: Configured
- ✅ Database: Ready
- ✅ Manual Sync: Implemented in UI

### Cost Analysis
- **Monthly Cost**: $0 (Free Tier)
- **API Calls**: ~30/month (100,000 included)
- **Database**: ~1-2 MB (500 MB included)
- **Fully covered by Supabase Free Tier indefinitely**

## 📈 Future Enhancements

- [ ] Push notifications for new circulars
- [ ] Search functionality for subjects and PYQs
- [ ] Bookmark favorite resources
- [ ] Notes section with rich text editor
- [ ] Study timer and productivity tracker
- [ ] Timetable management
- [ ] Dark mode support
- [ ] Multi-language support
- [ ] Offline mode for all resources
- [ ] Social features (study groups, forums)
- [ ] Integration with AKTU ERP portal
- [ ] Grade calculator
- [ ] Advanced attendance analytics and predictions
- [ ] Export attendance reports as PDF
- [ ] Cloud backup for attendance data

## 🐛 Known Issues

- WebView content may take a few seconds to load on first startup
- Some circular PDFs may require external browser for viewing
- Profile avatar currently shows only the first letter of name
- Attendance data is stored locally (not synced with Supabase yet)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Developers

**Developed By**: Cloud Computing Cell, AKGEC

**Lead Developer**: Shubham Pandey
- GitHub: [@shubham-pandey](https://github.com/shubham-pandey)

**Organization**: Ajay Kumar Garg Engineering College (AKGEC)
- Location: 27th Km Milestone, Delhi-Meerut Expressway, Ghaziabad
- Website: [www.akgec.ac.in](https://www.akgec.ac.in)

## 📞 Support

For support, email support@notestack.com or open an issue in the repository.

## 🙏 Acknowledgments

- Dr. A.P.J. Abdul Kalam Technical University (AKTU) for curriculum data and circulars
- Cloud Computing Cell, AKGEC for development and support
- Flutter and Dart communities for excellent documentation
- Supabase team for the amazing backend platform
- Material Design team for UI/UX guidelines
- All contributors and testers

---

**Last Updated**: February 5, 2026

**Version**: 1.0.0

**Status**: 🟢 Active Development

**Made with ❤️ for AKTU students**
