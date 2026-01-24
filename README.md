# NoteStack

A modern Flutter application designed to help students stay on top of their studies with easy access to resources, attendance tracking, and AKTU circulars.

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

- **Welcome Dashboard**: A clean and intuitive home screen with quick access to key features.
- **Resources Section**: Access to notes and past year question papers (PYQs).
- **Attendance Tracking**: Manual attendance tracking for better academic management.
- **Live AKTU Circulars**: 
    - Real-time scraping of circulars from the official university website.
    - **Smart Background Sync**: Automatically checks for new circulars in the background.
    - **Offline Access**: Circulars and PDF files are cached locally for viewing without internet.
    - **PDF Sharing**: Share circular PDFs directly via native system share sheet.
- **User Profile**: Complete profile management with editing capabilities.
- **Authentication**: Secure access via Google Sign-in.

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── circular.dart         # Data model for circulars
├── screens/
│   ├── home_screen.dart      # Main dashboard
│   ├── aktu_live_circulars_screen.dart # Live circulars with sync logic
│   ├── circulars_screen.dart # PDF viewer with sharing
│   ├── login_screen.dart     # Authentication screen
│   └── profile_screen.dart   # User profile management
└── services/
    ├── supabase_service.dart # Supabase database interaction
    └── aktu_scraper_service.dart # Web scraping logic
```

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Backend**: Supabase (Database & Authentication)
- **Web Scraping**: `webview_flutter` with JavaScript injection
- **Networking**: `http` & `dio` for API calls and file downloads
- **Local Storage**: `path_provider` for caching PDFs
- **Sharing**: `share_plus` for native file sharing
- **State Management**: StatefulWidget/StatelessWidget
- **Platform**: iOS, Android, Web, macOS, Linux, Windows

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  # Networking & Scraping
  http: ^1.2.1
  html: ^0.15.4
  webview_flutter: ^4.8.0
  # Backend
  supabase_flutter: ^2.2.0
  flutter_dotenv: ^5.1.0
  # Utilities
  url_launcher: ^6.3.0
  share_plus: ^12.0.1
  path_provider: ^2.1.2
  permission_handler: ^11.3.0
  intl: ^0.19.0
  # UI
  cupertino_icons: ^1.0.8
```

## 🚀 Getting Started

1.  **Clone the repository**

    ```bash
    git clone https://github.com/shubham-pandey/notestack.git
    cd notestack
    ```

2.  **Install dependencies**
```bash
flutter pub get
```

3.  **Run the app**
```bash
flutter run
```

## 📱 Screens


### Login Screen
- Google Sign-in integration
- Clean and modern UI

![Login Screen](lib/screenshots/login_screen.png)

### Home Screen (NoteStack)
- Welcome message
- Quick action cards (Resources, Attendance)
- Live AKTU circulars feed embedded in a WebView
- Pull-to-refresh functionality

![Home Screen](lib/screenshots/home_screen.png)


### Profile Screen
- User profile display
- Bio and account information editing
- Account management options
- Delete account functionality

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

- **Color Scheme**: Minimalist with accent colors (Blue, Green, Red)
- **Typography**: Material Design 3 compliant
- **Layout**: Responsive design that works across all screen sizes
- **Cards**: Clean card-based UI for better content organization

## ⚙️ Build Configuration

### Android
- Minimum SDK: 21
- Target SDK: Latest

### iOS
- Minimum Deployment Target: 11.0

## 📝 Key Implementation Details

### WebView Configuration
```dart
WebViewController()
  ..setJavaScriptMode(JavaScriptMode.unrestricted)
  ..setBackgroundColor(const Color(0xFFF3F4F6))
  ..setNavigationDelegate(NavigationDelegate(...))
  ..loadRequest(Uri.parse(url))
```

### JavaScript Injection
The app injects JavaScript to hide non-essential page elements and display only the circulars table:
```javascript
var table = document.getElementById('ctl00_ContentPlaceHolder1_grdCircular');
// JavaScript to hide other elements and style the table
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
- [ ] Email alerts for administrators
- [ ] Search and filter functionality
- [ ] Circular categories and tags
- [ ] PDF preview within the app
- [ ] Advanced attendance analytics
- [ ] Offline caching for circulars
- [ ] Dark mode support

## 🐛 Known Issues

- WebView content may take a few seconds to load on first startup
- Some circular PDFs may not open directly in the app (redirects to browser)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Author

**Shubham Pandey**
- GitHub: [@shubham-pandey](https://github.com/shubham-pandey)

## 📞 Support

For support, email support@notestack.com or open an issue in the repository.

## 🙏 Acknowledgments

- Dr. A.P.J. Abdul Kalam Technical University for the circulars data
- Flutter and Dart communities for excellent documentation
- Material Design team for UI/UX guidelines

---

**Last Updated**: January 23, 2026

**Status**: 🟢 Active Development
