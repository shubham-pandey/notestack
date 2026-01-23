import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;

void main() async {
  print('Fetching AKTU circulars page...\n');
  
  try {
    final response = await http.get(Uri.parse('https://aktu.ac.in/circulars.html'));
    
    print('Status Code: ${response.statusCode}');
    print('Content Length: ${response.body.length} bytes\n');
    
    if (response.statusCode == 200) {
      final document = parser.parse(response.body);
      
      // Print page title
      print('Page Title: ${document.querySelector('title')?.text}\n');
      
      // Look for tables
      final tables = document.querySelectorAll('table');
      print('Found ${tables.length} table(s)\n');
      
      if (tables.isNotEmpty) {
        for (var i = 0; i < tables.length; i++) {
          print('--- Table $i ---');
          final table = tables[i];
          print('ID: ${table.attributes['id'] ?? "none"}');
          print('Class: ${table.attributes['class'] ?? "none"}');
          
          final rows = table.querySelectorAll('tr');
          print('Rows: ${rows.length}');
          
          if (rows.isNotEmpty) {
            print('\nFirst row structure:');
            final firstRow = rows.first;
            final cells = firstRow.querySelectorAll('td, th');
            print('  Cells: ${cells.length}');
            for (var j = 0; j < cells.length && j < 3; j++) {
              print('  Cell $j: ${cells[j].text.trim().substring(0, 50)}...');
            }
          }
          print('');
        }
      }
      
      // Look for links with PDF
      final allLinks = document.querySelectorAll('a');
      print('Total links found: ${allLinks.length}\n');
      
      // Print ALL links to see what's available
      print('ALL links on page:');
      for (var i = 0; i < allLinks.length; i++) {
        final link = allLinks[i];
        final href = link.attributes['href'] ?? '';
        final text = link.text.trim();
        if (href.isNotEmpty && !href.startsWith('#')) {
          print('  [$i] Text: "$text"');
          print('      Href: $href\n');
        }
      }
      
      // Check for divs, sections, or other containers
      print('\n--- Looking for content containers ---');
      final divs = document.querySelectorAll('div[id], div[class]');
      print('Found ${divs.length} divs with id or class\n');
      
      for (var i = 0; i < divs.length && i < 10; i++) {
        print('Div $i:');
        print('  ID: ${divs[i].attributes['id'] ?? "none"}');
        print('  Class: ${divs[i].attributes['class'] ?? "none"}');
      }
      
      // Look for iframes (content might be embedded)
      final iframes = document.querySelectorAll('iframe');
      print('\nFound ${iframes.length} iframe(s)');
      for (final iframe in iframes) {
        print('  Iframe src: ${iframe.attributes['src']}');
      }
      
      // Look for specific IDs mentioned in original code
      print('\n--- Checking specific selectors ---');
      final tbList = document.querySelector('#tbList');
      print('Found #tbList: ${tbList != null}');
      
      final rpAttachments = document.querySelectorAll('[id^="rpAttachments"]');
      print('Found elements with id starting with "rpAttachments": ${rpAttachments.length}');
      
    } else {
      print('Failed to fetch page. Status: ${response.statusCode}');
    }
    
  } catch (e) {
    print('Error: $e');
  }
}
