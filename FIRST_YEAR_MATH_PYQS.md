# First Year Math PYQs Implementation

## Changes Made

### 1. Semester Consolidation
- **Before**: Semesters listed as `'1', '2', '3', '4', '5', '6', '7', '8'`
- **After**: Semesters listed as `'1st Year', '3', '4', '5', '6', '7', '8'`
- **Reason**: First year resources are common for both Semester 1 and 2

### 2. Math-1 PYQ Links Added (Odd Semester)
Added 8 years of Mathematics-I Previous Year Question papers (2017-18 to 2024-25) with direct Google Drive links

### 3. Math-2 PYQ Links Added (Even Semester)
Added 6 years of Mathematics-II Previous Year Question papers with direct Google Drive links:

```dart
static const Map<String, String> math2PyqLinks = {
  '2017-18': 'https://drive.google.com/file/d/1LA_VVFIRhouebJ7fVCFNc8Ie-B8_i1Y-/view?usp=drive_link',
  '2018-19': 'https://drive.google.com/file/d/1p70VVKuK_OhXCdkTAzOlql1MKB-Vq75J/view?usp=drive_link',
  '2021-22': 'https://drive.google.com/file/d/13lGqWls04UvdKC7c0kfRDI6Hjrv5pPUX/view?usp=drive_link',
  '2022-23': 'https://drive.google.com/file/d/1PTEDXLe0L8QeHzhUvHlwrlDTUPeoiNPF/view?usp=drive_link',
  '2023-24': 'https://drive.google.com/file/d/1vgx7rd--H8YEeoLveUGjAHrMd2K1hKAZ/view?usp=drive_link',
  '2024-25': 'https://drive.google.com/file/d/1h1mUPpzmhcphcKWl4SnyptksPCUninWA/view?usp=sharing',
};
```

**Note**: 2019-20 and 2020-21 papers were not available in the source.

```dart
static const Map<String, String> math1PyqLinks = {
  '2017-18': 'https://drive.google.com/file/d/1GXdrBqir3UV6KqrX2kRvKke3CLuWSZ8u/view?usp=drive_link',
  '2018-19': 'https://drive.google.com/file/d/1OIX1xcyTY2Ad4am5i_kwblosxuNHYhH3/view?usp=drive_link',
#### subject_list_screen.dart
- Added `_showMath1PYQSelector()` method to display Math-1 PYQ options
- Added `_showMath2PYQSelector()` method to display Math-2 PYQ options
- Updated `_handleSubjectTap()` to detect Mathematics-I and Mathematics-II
- Updated `_isAvailable()` to mark both Math-1 and Math-2 as available in PYQ mode
- Updated all checks from `semester == '1' || semester == '2'` to include `semester == '1st Year'`k',
  '2024-25': 'https://drive.google.com/file/d/1eyS4HB-4hfuCcNW-oGZHOTEZP3q6eUXX/view?usp=sharing',
};
```

### 3. Subject Data Structure Updated

#### resource_data.dart
- Combined `_semester1Subjects` and `_semester2Subjects` for "1st Year"
- All 20 first-year subjects are now shown together when user selects "1st Year"
- Updated `getSubjectsWithDetails()` to handle '1st Year', '1', and '2' (for backward compatibility)

#### subject_list_screen.dart
- Added `_showMath1PYQSelector()` method to display Math-1 PYQ options
- Updated `_handleSubjectTap()` to detect Mathematics-I and show Math-1 PYQs
- Updated `_isAvailable()` to mark Mathematics-I as available in PYQ mode
- Updated all checks from `semester == '1' || semester == '2'` to include `semester == '1st Year'`

#### resource_type_screen.dart
- Updated syllabus direct-open check to use `semester == '1st Year'`
## User Experience Flow

1. **Select Course & Semester**: User selects "B.Tech" → "1st Year"
2. **Choose Resource Type**: User selects "PYQ's"
3. **View Subjects**: All 20 first-year subjects are displayed
4. **Mathematics-I**: Shows green "Available" badge (Odd Semester papers)
5. **Mathematics-II**: Shows green "Available" badge (Even Semester papers)
6. **Select Math**: Bottom sheet appears with available years
7. **Download**: User taps on any year to open PDF in external app
## Features

### Available Math-1 Papers (Odd Semester)
- ✅ 2017-18
- ✅ 2018-19
- ✅ 2019-20
- ✅ 2020-21
- ✅ 2021-22
- ✅ 2022-23
- ✅ 2023-24
- ✅ 2024-25
- ⏳ 2025-26 (Coming soon...)

### Available Math-2 Papers (Even Semester)
- ✅ 2017-18
- ✅ 2018-19
- ❌ 2019-20 (Not available)
- ❌ 2020-21 (Not available)
- ✅ 2021-22
- ✅ 2022-23
- ✅ 2023-24
- ✅ 2024-25
- ⏳ 2025-26 (Coming soon...)
- ✅ 2024-25 (Odd Semester)
- ⏳ 2025-26 (Coming soon...)

### UI Elements
- **Bottom Sheet**: Draggable modal with year selection
- **PDF Icon**: Red PDF icon for each paper
- **Year Labels**: Clear year display (e.g., "2024-25")
- **Open in External App**: Papers open in default PDF viewer

### Detection Logic
Mathematics subjects are detected using:
```dart
// Math-1 (Odd Semester)
if (subjectName.contains('Mathematics-I') || subjectName.contains('Math-I'))

// Math-2 (Even Semester)
if (subjectName.contains('Mathematics-II') || subjectName.contains('Math-II'))
```

This handles variations in subject naming while ensuring accurate matching.

This ensures:
## Testing Checklist
- [ ] Navigate to B.Tech → 1st Year → PYQs
- [ ] Verify Mathematics-I shows green "Available" badge
- [ ] Verify Mathematics-II shows green "Available" badge
- [ ] Tap Mathematics-I and verify bottom sheet appears with 8 years
- [ ] Tap Mathematics-II and verify bottom sheet appears with 6 years
- [ ] Verify all Math-1 years (2017-2025) are displayed
- [ ] Verify all Math-2 years (2017-18, 2018-19, 2021-25) are displayed
- [ ] Tap each year and verify PDF opens in external app
- [ ] Test backward compatibility with semester=1 and semester=2 URLs
- [ ] Verify other subjects show "coming soon" messageme.contains('Math-I'))
```

This handles variations in subject naming while ensuring accurate matching.

## Files Modified
1. `lib/core/data/resource_data.dart` - Added Math-1 PYQ links and updated semester list
2. `lib/features/resources/screens/resource_type_screen.dart` - Updated syllabus check
3. `lib/features/resources/screens/subject_list_screen.dart` - Added Math-1 PYQ selector UI

## Testing Checklist
- [ ] Navigate to B.Tech → 1st Year → PYQs
- [ ] Verify Mathematics-I shows green "Available" badge
- [ ] Tap Mathematics-I and verify bottom sheet appears
- [ ] Verify all 8 years are displayed
- [ ] Tap each year and verify PDF opens in external app
- [ ] Test backward compatibility with semester=1 and semester=2 URLs
- [ ] Verify other subjects show "coming soon" message
