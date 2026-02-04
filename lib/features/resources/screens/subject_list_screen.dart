import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:notestack/core/data/resource_data.dart';
import 'package:notestack/core/data/pyq_data.dart';

class SubjectListScreen extends StatefulWidget {
  final String course;
  final String semester;
  final String branch;
  final String resourceType;

  const SubjectListScreen({
    super.key,
    required this.course,
    required this.semester,
    required this.branch,
    required this.resourceType,
  });

  @override
  State<SubjectListScreen> createState() => _SubjectListScreenState();
}

class _SubjectListScreenState extends State<SubjectListScreen> {
  String get _resourceTypeKey {
    return widget.resourceType.trim().toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), '');
  }

  bool get _isPyq => _resourceTypeKey == 'pyq' || _resourceTypeKey == 'pyqs';

  Future<void> _openUrl(String url) async {
    Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid link')),
        );
      }
      return;
    }

    final canLaunch = await canLaunchUrl(uri);
    if (!canLaunch) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open: $url')),
        );
      }
      return;
    }

    final launchedExternal = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launchedExternal) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  void _handleSubjectTap(String subjectName) {
  if (_isPyq) {
      final pyqs = PYQData.getPYQs(subjectName, widget.semester, widget.branch);
      if (pyqs != null && pyqs.isNotEmpty) {
        _showPYQSelector(subjectName, pyqs);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$subjectName ${widget.resourceType} coming soon...')),
    );
  }

  void _showPYQSelector(String subjectName, List<Map<String, String>> pyqs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                '$subjectName - Previous Year Questions',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Select year to download',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: pyqs.length,
                  itemBuilder: (context, index) {
                    final pyq = pyqs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.picture_as_pdf, color: Colors.red),
                        ),
                        title: Text(
                          pyq['year'] ?? 'Unknown Year',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Tap to open'),
                        trailing: const Icon(Icons.open_in_new, size: 20),
                        onTap: () {
                          Navigator.pop(ctx);
                          _openUrl(pyq['url']!);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isAvailable(String subject) {
  if (_isPyq) {
      return PYQData.hasPYQs(subject, widget.semester, widget.branch);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ResourceData.getSubjects(widget.branch, widget.semester);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.resourceType,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Semester ${widget.semester}${widget.branch != 'Common' ? ' • ${widget.branch}' : ''}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: subjects.isEmpty
          ? const Center(child: Text('No subjects found.'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                itemCount: subjects.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final subjectName = subjects[index];
                  final isAvailable = _isAvailable(subjectName);

                  final colors = [
                    const Color(0xFFE0F2FE),
                    const Color(0xFFF0F9FF),
                    const Color(0xFFFEF2F2),
                    const Color(0xFFFFF7ED),
                  ];
                  final color = colors[index % colors.length];

                  return _buildSubjectCard(subjectName, color, isAvailable);
                },
              ),
            ),
    );
  }

  Widget _buildSubjectCard(String subject, Color bgColor, bool isAvailable) {
    return GestureDetector(
      onTap: () => _handleSubjectTap(subject),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isAvailable ? Colors.green.shade300 : Colors.grey.shade300,
            width: isAvailable ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Opacity(
          opacity: isAvailable ? 1.0 : 0.6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  subject,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Icon(
                  _getIconForType(),
                  size: 50,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.black54, thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        isAvailable ? 'Available' : 'Coming soon...',
                        style: TextStyle(
                          fontSize: 10,
                          color: isAvailable ? Colors.green[700] : Colors.grey[600],
                          fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Colors.black54, thickness: 1)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType() {
    switch (_resourceTypeKey) {
      case 'notes':
        return Icons.menu_book;
      case 'pyq':
      case 'pyqs':
        return Icons.history_edu;
      case 'syllabus':
        return Icons.list_alt;
      case 'quantum':
        return Icons.auto_stories;
      default:
        return Icons.description;
    }
  }
}
