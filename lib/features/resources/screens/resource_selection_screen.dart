import 'package:flutter/material.dart';
import 'package:notestack/core/data/resource_data.dart';
import 'resource_type_screen.dart';
import 'coming_soon_screen.dart';
import '../widgets/app_page_route.dart';

class ResourceSelectionScreen extends StatefulWidget {
  const ResourceSelectionScreen({super.key});

  @override
  State<ResourceSelectionScreen> createState() => _ResourceSelectionScreenState();
}

class _ResourceSelectionScreenState extends State<ResourceSelectionScreen> {
  String? _selectedCourse;
  String? _selectedSemester;
  String? _selectedBranch;

  bool get _isFirstYear => _selectedSemester == '1st Year' || _selectedSemester == '1' || _selectedSemester == '2';

  void _navigateToNext() {
    final effectiveBranch = _isFirstYear ? 'Common' : _selectedBranch!;

    if (effectiveBranch == 'EE') {
      pushAnimated(
        context,
        const ComingSoonScreen(),
        transition: AppRouteTransition.slideUp,
      );
      return;
    }

    pushAnimated(
      context,
      ResourceTypeScreen(
        course: _selectedCourse!,
        semester: _selectedSemester!,
        branch: effectiveBranch,
      ),
      transition: AppRouteTransition.slideRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Resources'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedCourse,
              decoration: InputDecoration(
                labelText: 'Course',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: ResourceData.courses
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _selectedCourse = val;
                  _selectedSemester = null;
                  _selectedBranch = null;
                });
              },
            ),

            if (_selectedCourse != null) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedSemester,
                decoration: InputDecoration(
                  labelText: 'Semester',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: ResourceData.semesters
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s == '1st Year' ? '1st Year' : 'Semester $s'),
                        ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedSemester = val;
                    _selectedBranch = null;
                  });
                },
              ),
            ],

            if (_selectedSemester != null && !_isFirstYear) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedBranch,
                decoration: InputDecoration(
                  labelText: 'Branch',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: ResourceData.branches
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBranch = val;
                  });
                },
              ),
            ],

            const Spacer(),

            if (_selectedSemester != null && (_isFirstYear || _selectedBranch != null))
              ElevatedButton(
                onPressed: _navigateToNext,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Next', style: TextStyle(fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
}
