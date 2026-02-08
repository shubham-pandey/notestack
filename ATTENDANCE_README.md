# Attendance Feature - AKGEC ERP Integration

## Overview
The attendance feature integrates with the AKGEC ERP system to fetch real-time attendance data for students.

## Features
- ✅ Secure ERP authentication with credential storage
- ✅ Real-time attendance fetching from ERP API
- ✅ Subject-wise attendance display
- ✅ Overall attendance calculation
- ✅ Automatic session restoration
- ✅ Graceful handling of missing attendance data
- ✅ "Remember me" functionality

## Architecture

### Files Created/Modified

1. **API Service** (`lib/shared/services/erp_api_service.dart`)
   - Handles ERP authentication
   - Fetches user profile and attendance data
   - Manages authentication tokens (Bearer, X_Token, SessionId)

2. **Models** (`lib/core/models/erp_models.dart`)
   - `ErpUser`: User profile information
   - `ErpBatch`: Semester/batch information
   - `ErpSubjectAttendance`: Subject attendance data
   - `ErpCredentials`: Secure credential storage model

3. **Storage Service** (`lib/shared/services/erp_storage_service.dart`)
   - Secure credential storage using `flutter_secure_storage`
   - User profile caching with `shared_preferences`
   - Session management

4. **Attendance Provider** (`lib/core/providers/attendance_provider.dart`)
   - State management for attendance data
   - Login/logout functionality
   - Automatic session restoration
   - Handles empty/null attendance states

5. **ERP Login Screen** (`lib/features/attendance/screens/erp_login_screen.dart`)
   - User-friendly login interface
   - Form validation
   - Error handling
   - Loading states

6. **Updated Attendance Screen** (`lib/features/attendance/screens/attendance_screen.dart`)
   - Login prompt for unauthenticated users
   - Empty state when no attendance data is available
   - User profile display
   - Logout functionality

## How to Use

### For Students

1. **First Time Login**
   - Open the app and navigate to Attendance section
   - Click "Login to ERP"
   - Enter your AKGEC ERP username and password
   - Optionally check "Remember me" to stay logged in
   - Click Login

2. **Viewing Attendance**
   - Once logged in, your attendance will be fetched automatically
   - Pull down to refresh attendance data
   - Tap on any subject to see detailed attendance

3. **When No Attendance Data**
   - If teachers haven't uploaded attendance yet, you'll see a message
   - The app will handle this gracefully with an informative screen
   - You can refresh to check for updates

4. **Logout**
   - Click the logout icon in the app bar
   - Confirm logout
   - Your credentials will be cleared

### For Developers

#### API Endpoints Used

1. **Login**: `POST /Token`
   - Form data: `grant_type=password&username={user}&password={pass}`
   - Returns: Bearer token and user info

2. **User Profile**: `GET /api/User/GetByUserId/{userId}?y=0`
   - Headers: Authorization, X_Token, SessionId, etc.
   - Returns: Complete user profile

3. **Batches**: `GET /api/SubjectAttendance?userFromClient=0&userId={userId}`
   - Returns: List of semesters/batches

4. **Attendance**: `GET /api/StudentAttendance?batchId={id}&userId={id}`
   - Returns: Subject-wise attendance (when available)

#### Adding New Features

To fetch additional ERP data:

```dart
// In ErpApiService
Future<Map<String, dynamic>> getNewData(int userId) async {
  final response = await _dio.get(
    '/api/YourEndpoint',
    queryParameters: {'userId': userId},
    options: Options(headers: _buildAuthHeaders()),
  );
  return response.data;
}
```

## Security

- ✅ Credentials stored securely using Flutter Secure Storage
- ✅ Encrypted on Android using EncryptedSharedPreferences
- ✅ Keychain on iOS
- ✅ Credentials Manager on Windows
- ✅ Tokens automatically managed and refreshed

## Handling Missing Data

The system gracefully handles:
- **No login**: Shows login prompt
- **No attendance data**: Shows informative empty state
- **API errors**: Shows error with retry option
- **Network issues**: Proper error messages

## Current Limitations

1. **Attendance Data Structure Unknown**
   - The attendance parsing is flexible to handle various formats
   - Once attendance data is available, the parsing logic may need refinement
   - The `_parseAttendanceData` method in AttendanceProvider can be updated

2. **Token Expiration**
   - Currently no automatic token refresh
   - User will need to re-login if token expires
   - Can be enhanced with token refresh logic

## Future Enhancements

- [ ] Automatic token refresh
- [ ] Biometric authentication option
- [ ] Attendance notifications
- [ ] Historical attendance tracking
- [ ] Export attendance reports
- [ ] Offline mode with cached data

## Dependencies Added

```yaml
flutter_secure_storage: ^9.0.0
shared_preferences: ^2.2.2
```

## Testing

Since attendance data is not currently available in the ERP:

1. **Test Login**:
   - Verify login with valid credentials works
   - Verify error handling with invalid credentials
   - Test "Remember me" functionality

2. **Test Empty State**:
   - Verify the empty state UI appears correctly
   - Test pull-to-refresh functionality

3. **Test Once Data Available**:
   - The parsing logic will automatically work when API returns data
   - Monitor for any data structure issues

## Support

For issues or questions:
- Check ERP portal directly for comparison
- Verify credentials are correct
- Ensure network connection is stable
- Contact ERP administrators if data is not being uploaded
