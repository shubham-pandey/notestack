class ResourceData {
  static const List<String> courses = ['B.Tech'];
  static const List<String> semesters = ['1', '2', '3', '4', '5', '6', '7', '8'];
  static const List<String> branches = ['CSE', 'IT', 'ECE', 'EE', 'CIVIL', 'ME'];

  static const List<String> _firstYearSubjects = [
    'Math-1',
    'Math-2',
    'Physics',
    'Chemistry',
    'Electrical',
    'Electronics',
    'PPS',
    'Soft Skills',
    'Mechanics',
    'EVS',
  ];

  static List<String> getSubjects(String branch, String semester) {
    if (semester == '1' || semester == '2' || branch == 'Common') {
      return _firstYearSubjects;
    }

    if (branch == 'CSE' || branch == 'IT') {
      if (semester == '3') {
        return ['COA', 'DS', 'DSTL', 'Math-4', 'Python', 'Cyber Security', 'TC'];
      }
      if (semester == '4') {
        return ['OOP', 'OS', 'TAFL', 'Math-4', 'UHV', 'OE'];
      }
    }

    if (branch == 'ECE') {
      if (semester == '3') {
        return ['ED', 'DSD', 'NAS', 'Math-4', 'Python', 'Cyber Security', 'TC'];
      }
      if (semester == '4') {
        return ['CE', 'SS', 'AC', 'UHV', 'OE'];
      }
    }

    if (branch == 'CIVIL') {
      if (semester == '3') {
        return ['Engg. Mech.', 'Fluid Mech.', 'Survey & Geo', 'Math-3', 'Python', 'Cyber Security', 'TC'];
      }
      if (semester == '4') {
        return ['Mat. Testing', 'Hydaulic Engg.', 'Solid Mech.', 'UHV', 'OE'];
      }
    }

    if (branch == 'ME') {
      if (semester == '3') {
        return ['FMFM', 'Mat. Engg.', 'Thermodynamics', 'Math-4', 'Python', 'Cyber Security', 'TC'];
      }
      if (semester == '4') {
        return ['Applied Thermo', 'SOM', 'MP', 'UHV', 'OE'];
      }
    }

    if (branch == 'EE') {
      if (semester == '3') {
        return ['EMFT', 'EMI', 'BSS', 'Math-4', 'Python', 'Cyber Security', 'TC'];
      }
      if (semester == '4') {
        return ['NAS', 'EM-1', 'DE', 'UHV', 'OE'];
      }
    }

    return [];
  }
}
