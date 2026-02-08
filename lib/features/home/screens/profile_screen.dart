import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/providers/attendance_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceNotifier = ref.watch(attendanceProvider.notifier);
    final user = attendanceNotifier.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
      ),
      body: user == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No user data available'),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header with avatar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue, Colors.blueAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: Text(
                            user.firstName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.admissionNumber,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Profile Information
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Academic Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildInfoCard(
                          icon: Icons.school,
                          label: 'Course',
                          value: user.courseName ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.badge,
                          label: 'Admission Number',
                          value: user.admissionNumber,
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.numbers,
                          label: 'Roll Number',
                          value: user.rollNumber,
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.class_,
                          label: 'Batch/Section',
                          value: user.sectionName ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.calendar_today,
                          label: 'Semester',
                          value: user.semester?.toString() ?? 'Not available',
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildInfoCard(
                          icon: Icons.person,
                          label: 'Gender',
                          value: user.gender ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.cake,
                          label: 'Date of Birth',
                          value: user.dob ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.email,
                          label: 'Email',
                          value: user.email,
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.phone,
                          label: 'Mobile',
                          value: user.smsMobileNumber ?? 'Not available',
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Family Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildInfoCard(
                          icon: Icons.person,
                          label: "Father's Name",
                          value: user.fatherName ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.person,
                          label: "Mother's Name",
                          value: user.motherName ?? 'Not available',
                        ),
                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.phone,
                          label: 'Parent Mobile',
                          value: user.parentMobileNumber ?? 'Not available',
                        ),
                        const SizedBox(height: 24),

                        // Logout Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showSignOutDialog(context, ref),
                            icon: const Icon(Icons.logout, color: Colors.red),
                            label: const Text(
                              'Logout',
                              style: TextStyle(color: Colors.red),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog

              // Logout from ERP
              await ref.read(attendanceProvider.notifier).logout();

              // Navigate back to root (removes all screens from stack)
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
