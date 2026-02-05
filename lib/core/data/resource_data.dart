class ResourceData {
  static const List<String> courses = ['B.Tech'];
  static const List<String> semesters = ['1st Year', '3', '4', '5', '6', '7', '8'];
  static const List<String> branches = ['CSE', 'IT', 'ECE', 'EE', 'CIVIL', 'ME'];

  // First Year Syllabus (Common for all branches except AG & BT)
  static const String firstYearSyllabusUrl = 
      'https://aktu.ac.in/pdf/syllabus/syllabus2223/Syllabus_BTech_First_Yr_Common_other_than_AG_&_BT_effective_from_2022_23_R.pdf';

  // Math-1 PYQ Links for First Year (Odd Semester papers)
  static const Map<String, String> math1PyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1GXdrBqir3UV6KqrX2kRvKke3CLuWSZ8u/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/1OIX1xcyTY2Ad4am5i_kwblosxuNHYhH3/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1OwL02L7I7ucWKAj0RW6gusSOEKEHz2we/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1TJ8ixHqIQ5hzpF-U4TSHwb9Lhs8YNRiZ/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1XE9T71jprSNVny-ICqVXq8zylW4MM3rL/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/1e9YRRzDv7TsxJ-SM1-DA6spkw_bCuCx3/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1oCESwzkGKWMsKgv_F41tOOewx6nc5LqE/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1eyS4HB-4hfuCcNW-oGZHOTEZP3q6eUXX/view?usp=sharing',
  };

  // Math-2 PYQ Links for First Year (Even Semester papers)
  static const Map<String, String> math2PyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1LA_VVFIRhouebJ7fVCFNc8Ie-B8_i1Y-/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/1p70VVKuK_OhXCdkTAzOlql1MKB-Vq75J/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/13lGqWls04UvdKC7c0kfRDI6Hjrv5pPUX/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/1PTEDXLe0L8QeHzhUvHlwrlDTUPeoiNPF/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1vgx7rd--H8YEeoLveUGjAHrMd2K1hKAZ/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1h1mUPpzmhcphcKWl4SnyptksPCUninWA/view?usp=sharing',
  };

  // Physics PYQ Links for First Year (Odd Semester papers)
  static const Map<String, String> physicsOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1nPVDujaVI9aYJknJWAxGzqx2RYLfHCh_/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/126U3hEd_a7ASZYDmgIg9ONVLKNWlB7Po/view?usp=sharing',
    '2019-20': 'https://drive.google.com/file/d/1k8KEF_w3d3ODkEiDy1PawYqHVeszT0GF/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1lcYytMeZsgCJZuSibFIeTzRcA-FKwjNO/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1AnOB4kdJHUas4r3WH6-QMOP32uDOss87/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/121vfLOX3b0U4NEvcmLN05FlF48fJ1YDh/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1hrAS7qLguPGyQMpsua555Ers7LS9myjr/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/11z7kQww-FKt3rQCDeOeI4e4n4W2o7Onj/view?usp=sharing',
  };

  // Physics PYQ Links for First Year (Even Semester papers)
  static const Map<String, String> physicsEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/129BE_hUwXbSWdwpVebGAybMW9EEjnfLS/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/1HV4676Rn_AbuRGepit4M1oAjCnhZ2iNr/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/12ACjwqGcBpmEvevGS7FFQRO1j14_HBSX/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/1USUWafS09ne0FuJY_vN0Joygfb-e7dNS/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/12BFN72oBO9QOdkau6zBUw5W0ncnGI6ww/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/1brvcHQ-CHB3t9Rb0OFdxqfdNmVb2OPKE/view?usp=sharing',
  };

  // Chemistry PYQ Links for First Year (Odd Semester papers)
  static const Map<String, String> chemistryOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/10YuAQ5a9a86WdDoc64RFWltIlpM2ytiP/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/1rodjkW9y5Wsk_pvms3W5VivbtayUSwwT/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/141QNx8sGTPTsbIq_Ia4m_EdWPb9JP2oY/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1zrxdOici3cXqv4RiL4F8S2BR7cxjZetn/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1oXYDnB9VWW7B7CmZpMqJ2RIPZ637NZjf/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/10b8LIjfhVsxyPZ7kcLgY0tHd2Y7FDM0P/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1psmqK-p4j1N29T9IL2irli5LfpYNmy_D/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/10j7hWHH8e0-tiB-1MLvTQvxH0pCZxgjS/view?usp=sharing',
  };

  // Chemistry PYQ Links for First Year (Even Semester papers)
  static const Map<String, String> chemistryEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1YGXnDkSy_z0t4t8QLFRnebSRtisGGG5W/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/10TLE0hgomAAiela0vxKDU330oWbMH3DK/view?usp=sharing',
    '2021-22': 'https://drive.google.com/file/d/10Oha_VeGEUd1L5VsHYL_Rn2GiiBO1uYH/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/1LVJmL7kdMsANF0tGBcE0NujSzxho1G53/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/108ScezSrLoAy8jnEmzhixIl4tTqwNZUd/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/1LGCMDHJqqfm0LiTQe6f6eMY7UE4Bw5pt/view?usp=drive_link',
  };

  // Basic Electrical Engineering PYQ Links (Odd Semester papers)
  static const Map<String, String> beeOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/17PRqkxMGnrUWWafUSalQ0L9pMcMULoUy/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/1vcC6lSrh8yPcHtJucCzi_yMhc4kvWvmA/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1iVlyFdfA_d-3RaNWH3S4mr53sZwvQdYy/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1-R3Qcc3kFaiYb38EzQkbAmHxpwcOO9c_/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1h7b4H26KOpsdDP17mEVtyprt-Riomw7H/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/17Y_q4tiN20hPVqHe3Fn8XsKL5LmUAJyN/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1dGk5D73UQoiiNgZYTLN_T81YkU5znJSf/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/17ZAXI9AZ6CEjIzabOLVGUyyuKukttF7b/view?usp=sharing',
  };

  // Basic Electrical Engineering PYQ Links (Even Semester papers)
  static const Map<String, String> beeEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1fSClVrs2jnmoiiI9EMaYTxgmyQgG91KK/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/17bEdSC8I1uHo5fqyp2m8G_g3WZOSyuDr/view?usp=sharing',
    '2021-22': 'https://drive.google.com/file/d/17eoh_DkvO9Fh57WX0oFs3Gg2W-l9UYj_/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/1oM6zH1Qo8wiDT3IQUID2zRz5nhFiXUTZ/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/17fMXwSSknVbI2RuAIq4rkF_ia6KPjLbz/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/1z9f0t86Wa78LEXFeJP_V2CYUTVeyM_l4/view?usp=sharing',
  };

  // Basic Electronics Engineering PYQ Links (Odd Semester papers)
  static const Map<String, String> beecOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/174qSGLu_YKWq6BLZLkOEVcQP3-WgOzCi/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/1fnwdm-XqWd4358kULDQY78AmpQkwVSoZ/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1ct3hywUapBNNAd2MuYBW47CF-3Yq5rv0/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/11fdr5z54whfI5rrXhcR1O1kSp9W3e_GJ/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/177mI3Jy0gDUz4ievyqYnTbTBAIbZ8oAn/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/17BqaB90ZXBzKJC5EfP8aFPj8hW7jnJLf/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/17154gR9K4eIOfBx1un2hz9WqRrMClBzB/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/17HgHnFTU5Z6s_lNVKiVjqGBEJWrpmP5b/view?usp=sharing',
  };

  // Basic Electronics Engineering PYQ Links (Even Semester papers)
  static const Map<String, String> beecEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1o4OFU16VOJ-Nrm5T8PMQM2W-blCCLvg1/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/17I7FvzKJ3PT2tGoVRNxwPGGyOy4tM3Hd/view?usp=sharing',
    '2021-22': 'https://drive.google.com/file/d/14IfCS21l4REz2qaNON7pU0xdTVimLrGz/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/1kUHaxBCDcrsQ_In-lZPTzbUAVjnWq4J4/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1j63nijwpOLG09o_rIjq1AQwwCk_JlwQX/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1z9f0t86Wa78LEXFeJP_V2CYUTVeyM_l4/view?usp=sharing',
  };

  // Engineering Mechanics PYQ Links (Odd Semester papers)
  static const Map<String, String> mechanicsOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/19jYxsfAm0GAgEa2_x0flHTt9B0sJdF2h/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1aBizrBIdmOrGbVQ1a8Q9yFautRAn6R8s/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1s97V-yDwJT39i6WFJgxOwAhdZ9PUC7-L/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1glQoDbo9g6iunpNu8tPWAv7MlymY27gu/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/15bBo4YAQnR5pdNlHxQi_zj6QHTUVlOL_/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1d7lE3UuJyLcZDYKnv-s2U9BcZL9cK8Xg/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/1hLgWHTg7e1VapF3MOH97DCl3zz5mBUat/view?usp=sharing',
  };

  // Engineering Mechanics PYQ Links (Even Semester papers)
  static const Map<String, String> mechanicsEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/15b4bCsdWfe6SKMw4Tph5PuhLufSKwLHJ/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/1Y012Fe5VNhspXudqJZEkTVhPKs11--o6/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/15YkvMvfMash7VPPQENwp34PcXctGSjjV/view?usp=sharing',
    '2021-22': 'https://drive.google.com/file/d/15apXcMcveu1c9IY7mkXC3d28ddrRbzSr/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/1pB6SrQQ7oKo7vKqgRV5r7LREEnjFmsrt/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1qZzNfpH0lfrkYfU-E2WCO2t03dJSaHc2/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/1kTnJ3fTD6aUNNJe3k0cOtumsdrKH3aCI/view?usp=sharing',
  };

  // Programming for Problem Solving PYQ Links (Odd Semester papers)
  static const Map<String, String> ppsOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1B1AArha-ElLcCECsmcP-JIPHrNwaVHIk/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/1Chns5hZOXPkv6pTkTNDGitXZBBejFn_F/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1ETNGmmiX9Bn-kgVZFv5KkubCucWdOMWD/view?usp=drive_link',
    '2020-21': 'https://drive.google.com/file/d/1XoHZVerxshyviDrw4bDlnJd36ENckuML/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/18pYuoopf2uXNrHHE1V6uNC2qGSoZ_77I/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/12HthW-PW4bocw2tHAAnyy6LMcPFInR7x/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/12EuoeaOLCEqgCgtyhl-5BWU24pjMuhvK/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/12LEXffhzRc-bRbhQn4GQZPp59OEYs45t/view?usp=drive_link',
  };

  // Programming for Problem Solving PYQ Links (Even Semester papers)
  static const Map<String, String> ppsEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1T-4AOJR51qUQXZX0nJ8nL1JfbPcQq8Dg/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/11nEcxNvwvU-FYWxQdLrqYv7qLVzgKNpu/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1T-1fccKxxfI7U30gTKU6U5J-1n7_2eU1/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/1UEhWJhiMFZ_h8vAuuxmN35XOGiL74VgI/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1rVzSa0bOqmD3RaiBjELhbNwuNaZNMcYX/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1uOEWa9mRJYwBu2pZZGGt-qTAQH66yw2A/view?usp=sharing',
  };

  // Engineering Graphics & Design PYQ Links (Odd Semester papers)
  static const Map<String, String> egdOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/1VXFC9jDpYQZnS7eHWcoyjXExx6ggGSep/view?usp=drive_link',
    '2018-19': 'https://drive.google.com/file/d/1o3dhqZgaHOkAkScr4NPWlpNjHKHdvmGN/view?usp=drive_link',
    '2019-20': 'https://drive.google.com/file/d/1p9qXz59mKLyi6WdHp9dpEJOqFHb1m1C6/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/1uV_vTQPiUPhoi-SnYtJrgJvET8Gc2t2f/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/1hhHbD38vqm968THAwbYqVLDG04K5np65/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1GWOwPdQhTLSxNqkNwA_Ebmekq5LVQyB6/view?usp=drive_link',
  };

  // Engineering Graphics & Design PYQ Links (Even Semester papers)
  static const Map<String, String> egdEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/14flgnH-ZPWeHB5CjnW7YKPdCUdLEaV5Z/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/13Sk3slBAnITFSQvFCwReQ3QgHYeHum7K/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1ZsEqd1a55NauGqNGHFBpFxUWeAB2dIUx/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1AXxHlUmn6-WnBojyAmbdXrmTgMfYluIY/view?usp=sharing',
  };

  // Language/Communication Skills PYQ Links (Odd Semester papers)
  static const Map<String, String> languageOddPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/16Se9AI_62ah1ulLbC4Ql5vCh29pfHx40/view?usp=sharing',
    '2020-21': 'https://drive.google.com/file/d/1FpYXH0cc-Cns_v9ysre6gysSPDCEkqSd/view?usp=drive_link',
    '2021-22': 'https://drive.google.com/file/d/1tyyM-vv8fh9RTrd9sr2xnJS5ALBGsza3/view?usp=drive_link',
    '2022-23': 'https://drive.google.com/file/d/1npvrEX_Rpb5EIEq7Bd7kVIFF337Pcmuq/view?usp=drive_link',
    '2023-24': 'https://drive.google.com/file/d/16fEQ9eC_16jnpJB3NozNhFPaYq2goJvP/view?usp=sharing',
    '2024-25': 'https://drive.google.com/file/d/16adZKCZfW18FEX8_PPbrkadIh28Hd4xd/view?usp=sharing',
  };

  // Language/Communication Skills PYQ Links (Even Semester papers)
  static const Map<String, String> languageEvenPyqLinks = {
    '2017-18': 'https://drive.google.com/file/d/16Xl2xMohGIm3L09LDCQ7jShWBHKw9bcg/view?usp=sharing',
    '2018-19': 'https://drive.google.com/file/d/16TjB9KR59RtrF1WkKeAexICwtfh_Xp_-/view?usp=sharing',
    '2021-22': 'https://drive.google.com/file/d/16_uA8VYX1Cp_W0Fs98VrTX5r8b19QTCc/view?usp=sharing',
    '2022-23': 'https://drive.google.com/file/d/16_4mWEMBvfm4hdkr0EWdINllXmAvdpgZ/view?usp=sharing',
    '2023-24': 'https://drive.google.com/file/d/1Lhk8JrKmsegRs8QCcbKDIQu9DA1JPOSt/view?usp=drive_link',
    '2024-25': 'https://drive.google.com/file/d/1zAN0Y7XlG7HPIgleMpOL_L18ONUdmG9j/view?usp=sharing',
  };

  // First Semester Subjects (Common for all branches)

  // First Semester Subjects (Common for all branches)
  static const List<Map<String, String>> _semester1Subjects = [
    {
      'code': 'KAS101T/KAS201T',
      'name': 'Mathematics-I',
      'type': 'Theory',
    },
    {
      'code': 'KPH101T/KPH201T',
      'name': 'Physics',
      'type': 'Theory',
    },
    {
      'code': 'KCH101T/KCH201T',
      'name': 'Chemistry',
      'type': 'Theory',
    },
    {
      'code': 'KES101T/KES201T',
      'name': 'Basic Electrical Engineering',
      'type': 'Theory',
    },
    {
      'code': 'KPH102P/KPH202P',
      'name': 'Physics Lab',
      'type': 'Practical',
    },
    {
      'code': 'KCH102P/KCH202P',
      'name': 'Chemistry Lab',
      'type': 'Practical',
    },
    {
      'code': 'KES102P/KES202P',
      'name': 'Basic Electrical Engineering Lab',
      'type': 'Practical',
    },
    {
      'code': 'KAS103P/KAS203P',
      'name': 'Language Lab',
      'type': 'Practical',
    },
    {
      'code': 'KMC101T/KMC201T',
      'name': 'Manufacturing Practices / Workshop',
      'type': 'Practical',
    },
  ];

  // Second Semester Subjects (Common for all branches)
  static const List<Map<String, String>> _semester2Subjects = [
    {
      'code': 'KAS102T/KAS202T',
      'name': 'Mathematics-II',
      'type': 'Theory',
    },
    {
      'code': 'KVE101T/KVE201T',
      'name': 'Environmental Science',
      'type': 'Theory',
    },
    {
      'code': 'KEC101T/KEC201T',
      'name': 'Basic Electronics Engineering',
      'type': 'Theory',
    },
    {
      'code': 'KME101T/KME201T',
      'name': 'Engineering Mechanics',
      'type': 'Theory',
    },
    {
      'code': 'KCS101T/KCS201T',
      'name': 'Programming for Problem Solving',
      'type': 'Theory',
    },
    {
      'code': 'KEC102P/KEC202P',
      'name': 'Basic Electronics Engineering Lab',
      'type': 'Practical',
    },
    {
      'code': 'KCS102P/KCS202P',
      'name': 'Programming for Problem Solving Lab',
      'type': 'Practical',
    },
    {
      'code': 'KME102P/KME202P',
      'name': 'Engineering Graphics & Design Lab',
      'type': 'Practical',
    },
    {
      'code': 'KNC101T/KNC201T',
      'name': 'Soft Skills',
      'type': 'Audit Course',
    },
    {
      'code': 'KNC102T/KNC202T',
      'name': 'Pedagogy Study',
      'type': 'Audit Course',
    },
  ];

  static List<Map<String, String>> getSubjectsWithDetails(String branch, String semester) {
    // First Year includes both semester 1 and 2 subjects
    if (semester == '1st Year' || semester == '1' || semester == '2') {
      // Combine both semesters for first year and filter out practical subjects
      final allSubjects = [..._semester1Subjects, ..._semester2Subjects];
      return allSubjects.where((subject) => subject['type'] != 'Practical').toList();
    }
    
    // For other semesters, return the old format converted to new format
    final oldSubjects = _getOldFormatSubjects(branch, semester);
    return oldSubjects.map((name) => {
      'code': '',
      'name': name,
      'type': 'Theory',
    }).toList();
  }

  // Keep backward compatibility
  static List<String> getSubjects(String branch, String semester) {
    return getSubjectsWithDetails(branch, semester)
        .map((subject) => subject['name']!)
        .toList();
  }

  static List<String> _getOldFormatSubjects(String branch, String semester) {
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
        return ['EM-1', 'DE', 'NAS', 'UHV', 'OE'];
      }
    }

    return [];
  }
}
