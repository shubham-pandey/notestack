import 'package:flutter/material.dart';
import 'package:notestack/core/data/resource_data.dart';
import 'resource_type_screen.dart';
import 'coming_soon_screen.dart';

class ResourceSelectionScreen extends StatefulWidget {
  const ResourceSelectionScreen({super.key});

  @override
  State<ResourceSelectionScreen> createState() => _ResourceSelectionScreenState();
}

class _ResourceSelectionScreenState extends State<ResourceSelectionScreen> {
  String? _selectedCourse;
  String? _selectedSemester;
  String? _selectedBranch;

  final _formKey = GlobalKey<FormState>();

  bool get _isFirstYear => _selectedSemester == '1' || _selectedSemester == '2';

  void _navigateToNext() {
    if (_formKey.currentState!.validate()) {
      
      final effectiveBranch = _isFirstYear ? 'Common' : _selectedBranch!;

      if (effectiveBranch == 'EE') {
         Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ComingSoonScreen()),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResourceTypeScreen(
            course: _selectedCourse!,
            semester: _selectedSemester!,
            branch: effectiveBranch,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Resources')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDropdown(
                label: 'Course',
                value: _selectedCourse,
                items: ResourceData.courses,
                onChanged: (val) {
                  setState(() {
                    _selectedCourse = val;
                    _selectedSemester = null;
                    _selectedBranch = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedCourse != null)
                _buildDropdown(
                  label: 'Semester',
                  value: _selectedSemester,
                  items: ResourceData.semesters,
                  onChanged: (val) {
                    setState(() {
                      _selectedSemester = val;
                      _selectedBranch = (_isFirstYear) ? null : _selectedBranch;
                    });
                  },
                ),
              
              const SizedBox(height: 16),
              
              if (_selectedSemester != null && !_isFirstYear)
                _buildDropdown(
                  label: 'Branch',
                  value: _selectedBranch,
                  items: ResourceData.branches,
                  onChanged: (val) => setState(() => _selectedBranch = val),
                ),

              const SizedBox(height: 32),
              
              if (_selectedSemester != null && (_isFirstYear || _selectedBranch != null))
                ElevatedButton(
                  onPressed: _navigateToNext,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Next', style: TextStyle(fontSize: 18)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
      validator: (val) => val == null ? 'Please select a $label' : null,
    );
  }
}