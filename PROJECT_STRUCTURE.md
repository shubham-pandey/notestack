# NoteStack Project Structure

## Overview
The codebase has been reorganized into a feature-based architecture for better maintainability and scalability.

## Directory Structure

```
lib/
├── main.dart                          # App entry point
│
├── core/                              # Core domain logic
│   ├── data/                          # Static data files
│   │   ├── pyq_data.dart             # Previous Year Questions data
│   │   └── resource_data.dart         # Academic resources data
│   │
│   └── models/                        # Data models
│       └── circular.dart              # Circular/Notice model
│
├── features/                          # Feature modules
│   ├── auth/                          # Authentication feature
│   │   └── screens/
│   │       ├── auth_gate.dart        # Auth routing logic
│   │       ├── login_screen.dart     # Email/password login
│   │       ├── signup_screen.dart    # User registration
│   │       └── email_verification_screen.dart
│   │
│   ├── circulars/                     # AKTU Circulars feature
│   │   ├── screens/
│   │   │   ├── aktu_live_circulars_screen.dart    # Live scraping + display
│   │   │   ├── aktu_sync_webview.dart             # Background sync
│   │   │   ├── circulars_list_screen.dart         # List view
│   │   │   ├── circulars_screen.dart              # PDF viewer
│   │   │   ├── supabase_circulars_screen.dart     # Supabase data view
│   │   │   └── admin_sync_screen.dart             # Admin sync tool
│   │   │
│   │   └── services/
│   │       └── aktu_scraper_service.dart          # Web scraping logic
│   │
│   ├── resources/                     # Academic Resources feature
│   │   ├── screens/
│   │   │   ├── resource_selection_screen.dart     # Course/semester selection
│   │   │   ├── resource_type_screen.dart          # Notes/PYQ/Syllabus selector
│   │   │   ├── subject_list_screen.dart           # Subject grid view
│   │   │   ├── resource_viewer_screen.dart        # Resource viewer
│   │   │   └── coming_soon_screen.dart            # Placeholder screen
│   │   │
│   │   └── widgets/
│   │       └── app_page_route.dart               # Custom page transitions
│   │
│   └── home/                          # Home & Profile features
│       └── screens/
│           ├── splash_screen.dart    # App splash screen
│           ├── home_screen.dart      # Main dashboard
│           └── profile_screen.dart   # User profile
│
└── shared/                            # Shared utilities
    └── services/
        ├── supabase_service.dart     # Supabase client wrapper
        └── supabase_test.dart        # Connection testing utility
```

## Import Convention

All imports use the `package:notestack/` prefix for consistency:

### Examples:
```dart
// Core imports
import 'package:notestack/core/models/circular.dart';
import 'package:notestack/core/data/pyq_data.dart';

// Feature imports
import 'package:notestack/features/auth/screens/login_screen.dart';
import 'package:notestack/features/circulars/services/aktu_scraper_service.dart';
import 'package:notestack/features/resources/screens/subject_list_screen.dart';

// Shared imports
import 'package:notestack/shared/services/supabase_service.dart';
```

## Feature Modules

### 1. **Auth** (`features/auth/`)
- User authentication and authorization
- Email/password login and signup
- Session management via AuthGate

### 2. **Circulars** (`features/circulars/`)
- AKTU university circulars/notices
- Web scraping from official website
- PDF viewing and sharing
- Background sync functionality

### 3. **Resources** (`features/resources/`)
- Academic resources (Notes, PYQs, Syllabus, Quantum)
- Course/branch/semester selection
- Subject-wise resource access
- PDF links to Google Drive

### 4. **Home** (`features/home/`)
- App entry and navigation
- User profile management
- Dashboard with feature cards

## Benefits of This Structure

1. **Feature Isolation**: Each feature is self-contained
2. **Scalability**: Easy to add new features without affecting existing ones
3. **Maintainability**: Related files are grouped together
4. **Clear Dependencies**: Import paths show feature relationships
5. **Team Collaboration**: Different developers can work on different features

## Migration Notes

- All file locations have been updated
- All import statements have been corrected
- No breaking changes to functionality
- Flutter analyzer shows no import errors (120 pre-existing style warnings remain)
