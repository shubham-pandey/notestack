import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/providers/attendance_provider.dart';
import 'package:notestack/features/home/screens/home_screen.dart';
import 'package:notestack/features/attendance/screens/erp_login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceNotifier = ref.watch(attendanceProvider.notifier);
    final currentUser = attendanceNotifier.currentUser;
    
    if (currentUser != null) {
      return const HomeScreen();
    }
    
    return const ErpLoginScreen();
  }
}
