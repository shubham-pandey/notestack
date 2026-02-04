class PYQData {
  static const Map<String, List<Map<String, String>>> firstYearPYQs = {
    'Math-1': [
      {'year': '2024-25', 'url': 'https://drive.google.com/file/d/1eyS4HB-4hfuCcNW-oGZHOTEZP3q6eUXX/view?usp=sharing'},
      {'year': '2023-24', 'url': 'https://drive.google.com/file/d/1oCESwzkGKWMsKgv_F41tOOewx6nc5LqE/view?usp=drive_link'},
      {'year': '2022-23', 'url': 'https://drive.google.com/file/d/1e9YRRzDv7TsxJ-SM1-DA6spkw_bCuCx3/view?usp=drive_link'},
      {'year': '2021-22', 'url': 'https://drive.google.com/file/d/1XE9T71jprSNVny-ICqVXq8zylW4MM3rL/view?usp=drive_link'},
      {'year': '2020-21', 'url': 'https://drive.google.com/file/d/1TJ8ixHqIQ5hzpF-U4TSHwb9Lhs8YNRiZ/view?usp=drive_link'},
      {'year': '2019-20', 'url': 'https://drive.google.com/file/d/1OwL02L7I7ucWKAj0RW6gusSOEKEHz2we/view?usp=drive_link'},
      {'year': '2018-19', 'url': 'https://drive.google.com/file/d/1OIX1xcyTY2Ad4am5i_kwblosxuNHYhH3/view?usp=drive_link'},
      {'year': '2017-18', 'url': 'https://drive.google.com/file/d/1GXdrBqir3UV6KqrX2kRvKke3CLuWSZ8u/view?usp=drive_link'},
    ],
  };

  static List<Map<String, String>>? getPYQs(String subject, String semester, String branch) {
    final key = _normalizeSubject(subject);

    if (semester == '1' || semester == '2' || branch == 'Common') {
      final direct = firstYearPYQs[key] ?? firstYearPYQs[subject];
      if (direct != null) return direct;

      for (final entry in firstYearPYQs.entries) {
        if (_normalizeSubject(entry.key) == key) return entry.value;
      }
      return null;
    }
    
    return null;
  }

  static bool hasPYQs(String subject, String semester, String branch) {
    return getPYQs(subject, semester, branch) != null;
  }

  static String _normalizeSubject(String s) {
    return s
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}