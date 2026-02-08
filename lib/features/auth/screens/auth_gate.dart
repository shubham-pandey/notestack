import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/providers/attendance_provider.dart';
import 'package:notestack/features/home/screens/home_screen.dart';
import 'package:notestack/features/attendance/screens/erp_login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the attendance provider state to trigger rebuilds
    // when login completes and sets currentUser
    ref.watch(attendanceProvider);
    
    final currentUser = ref.read(attendanceProvider.notifier).currentUser;
    
    if (currentUser != null) {
      return const HomeScreen();
    }
    
    return const ErpLoginScreen();
  }
}
