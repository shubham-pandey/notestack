class Circular {
  final int id;
  final String title;
  final String description;
  final String pdfUrl;
  final String issueDate;
  final String? department;
  final DateTime createdAt;

  Circular({
    required this.id,
    required this.title,
    required this.description,
    required this.pdfUrl,
    required this.issueDate,
    this.department,
    required this.createdAt,
  });

  // Convert JSON to Circular object
  factory Circular.fromJson(Map<String, dynamic> json) {
    return Circular(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      pdfUrl: json['pdf_url'] ?? '',
      issueDate: json['issue_date'] ?? '',
      department: json['department'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  // Convert Circular object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'pdf_url': pdfUrl,
      'issue_date': issueDate,
      'department': department,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
