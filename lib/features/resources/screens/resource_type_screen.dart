import 'package:flutter/material.dart';
import 'subject_list_screen.dart';
import '../widgets/app_page_route.dart';

class ResourceTypeScreen extends StatelessWidget {
  final String course;
  final String semester;
  final String branch;

  const ResourceTypeScreen({
    super.key,
    required this.course,
    required this.semester,
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Resources', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            Text(
              '$course • Sem $semester${branch != 'Common' ? ' • $branch' : ''}', 
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildResourceCard(
              context, 
              title: 'Notes', 
              icon: Icons.note_alt_outlined, 
              color: const Color(0xFF1E3A8A),
              onTap: () => _navigateToSubjects(context, 'Notes'),
            ),
            const SizedBox(height: 16),
            _buildResourceCard(
              context, 
              title: "PYQ's", 
              icon: Icons.description_outlined, 
              color: const Color(0xFF1E3A8A),
              onTap: () => _navigateToSubjects(context, "PYQ's"),
            ),
             const SizedBox(height: 16),
            _buildResourceCard(
              context, 
              title: 'Syllabus', 
              icon: Icons.list_alt, 
              color: const Color(0xFF1E3A8A),
              onTap: () => _navigateToSubjects(context, 'Syllabus'),
            ),
             const SizedBox(height: 16),
            _buildResourceCard(
              context, 
              title: 'Quantum', 
              icon: Icons.book_outlined, 
              color: const Color(0xFF1E3A8A),
              onTap: () => _navigateToSubjects(context, 'Quantum'),
            ),
             const SizedBox(height: 10),
             const Text(
               'Different For All Branches',
               style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
             ),
          ],
        ),
      ),
    );
  }

  void _navigateToSubjects(BuildContext context, String resourceType) {
      pushAnimated(
        context,
        SubjectListScreen(
          course: course,
          semester: semester,
          branch: branch,
          resourceType: resourceType,
        ),
        transition: AppRouteTransition.slideRight,
      );
  }

  Widget _buildResourceCard(BuildContext context, {
    required String title, 
    required IconData icon, 
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
