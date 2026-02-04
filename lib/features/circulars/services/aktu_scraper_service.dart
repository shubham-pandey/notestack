import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'dart:math';
import 'package:notestack/core/models/circular.dart';
import 'package:notestack/shared/services/supabase_service.dart';

class AktuScraperService {
  static const String aktuUrl =
      'https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx';

  static final AktuScraperService _instance = AktuScraperService._internal();

  factory AktuScraperService() {
    return _instance;
  }

  AktuScraperService._internal();

  final SupabaseService _supabaseService = SupabaseService();

  Future<List<Map<String, dynamic>>> fetchAktuCirculars() async {
    try {
      print('[AKTU Scraper] Starting to fetch circulars from AKTU website...');

      final client = http.Client();
      
      final urlWithParams = Uri.parse(aktuUrl).replace(
        queryParameters: {
          ...Uri.parse(aktuUrl).queryParameters,
          'AspxAutoDetectCookieSupport': '1',
        },
      );

      try {
        final request = http.Request('GET', urlWithParams);
        request.headers.addAll({
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
          'Accept-Encoding': 'gzip, deflate, br',
          'Accept-Language': 'en-US,en;q=0.9',
          'Cache-Control': 'max-age=0',
          'Upgrade-Insecure-Requests': '1',
          'Sec-Fetch-Dest': 'document',
          'Sec-Fetch-Mode': 'navigate',
          'Sec-Fetch-Site': 'none',
          'Sec-Fetch-User': '?1',
        });

        final streamedResponse = await client.send(request).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('AKTU website took too long to respond');
          },
        );

        var response = await http.Response.fromStream(streamedResponse);
        
        if (response.statusCode >= 300 && response.statusCode < 400) {
          print('[AKTU Scraper] ⚠️ Got redirect: ${response.statusCode}');
          print('[AKTU Scraper] Location: ${response.headers['location']}');
          if (response.headers['location'] != null) {
            final redirectUrl = response.headers['location']!;
            final followRequest = http.Request('GET', Uri.parse(redirectUrl));
            followRequest.headers.addAll(request.headers);
            final followResponse = await client.send(followRequest);
            response = await http.Response.fromStream(followResponse);
          }
        }

        if (response.statusCode != 200) {
          print('[AKTU Scraper] ❌ Failed to fetch page. Status: ${response.statusCode}');
          print('[AKTU Scraper] Response preview: ${response.body.substring(0, min(500, response.body.length))}');
          return [];
        }

        print('[AKTU Scraper] ✅ Page fetched successfully (${response.body.length} bytes)');

        final document = html_parser.parse(response.body);

        final table = document.getElementById('ctl00_ContentPlaceHolder1_grdCircular');

        if (table == null) {
          print('[AKTU Scraper] ❌ Circular table not found');
          
          final tables = document.querySelectorAll('table');
          print('[AKTU Scraper] Found ${tables.length} tables total');
          
          for (var t in tables) {
            final rows = t.querySelectorAll('tr');
            if (rows.length > 2) {
              print('[AKTU Scraper] Found table with ${rows.length} rows (possible target)');
            }
          }
          
          return [];
        }

        print('[AKTU Scraper] ✅ Table found');

        final rows = table.querySelectorAll('tr');
        print('[AKTU Scraper] Found ${rows.length} rows');

        final circulars = <Map<String, dynamic>>[];

        for (int i = 1; i < rows.length; i++) {
          try {
            final cells = rows[i].querySelectorAll('td');

            if (cells.length < 4) continue;

            final title = cells[1].text.trim();
            final issueDate = cells[2].text.trim();
            final description = cells[3].text.trim();

            String pdfUrl = '';
            final viewButton = cells[cells.length - 1].querySelector('a');
            if (viewButton != null) {
              pdfUrl = viewButton.attributes['href'] ?? '';
              if (pdfUrl.isNotEmpty && !pdfUrl.startsWith('http')) {
                pdfUrl = 'https://erp.aktu.ac.in${pdfUrl}';
              }
            }

            if (title.isEmpty) continue;

            final circular = {
              'title': title,
              'description': description.isNotEmpty ? description : title,
              'pdf_url': pdfUrl,
              'issue_date': _parseDate(issueDate),
              'department': _extractDepartment(title),
            };

            print('[AKTU Scraper] Parsed circular: ${circular['title']}');
            circulars.add(circular);
          } catch (e) {
            print('[AKTU Scraper] Error parsing row $i: $e');
            continue;
          }
        }

        print('[AKTU Scraper] ✅ Parsed ${circulars.length} circulars');
        client.close();
        return circulars;
      } catch (e) {
        print('[AKTU Scraper] ❌ Request error: $e');
        client.close();
        return [];
      }
    } catch (e) {
      print('[AKTU Scraper] ❌ Error: $e');
      print('[AKTU Scraper] Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  Future<void> syncCircularsToSupabase() async {
    try {
      print('[AKTU Syncer] Starting sync process...');

      final aktuCirculars = await fetchAktuCirculars();

      if (aktuCirculars.isEmpty) {
        print('[AKTU Syncer] ⚠️ No circulars fetched from AKTU');
        return;
      }

      print('[AKTU Syncer] Got ${aktuCirculars.length} circulars from AKTU');

      final existingCirculars = await _supabaseService.fetchCirculars();
      print('[AKTU Syncer] Found ${existingCirculars.length} existing circulars');

      int addedCount = 0;
      int skippedCount = 0;

      for (final aktuCircular in aktuCirculars) {
        final exists = existingCirculars.any((c) =>
            c.title.toLowerCase() ==
                (aktuCircular['title'] as String).toLowerCase() &&
            c.issueDate == aktuCircular['issue_date']);

        if (exists) {
          print('[AKTU Syncer] ⏭️ Skipped (already exists): ${aktuCircular['title']}');
          skippedCount++;
          continue;
        }

        final circular = Circular(
          id: 0,
          title: aktuCircular['title'] as String,
          description: aktuCircular['description'] as String,
          pdfUrl: aktuCircular['pdf_url'] as String,
          issueDate: aktuCircular['issue_date'] as String,
          department: aktuCircular['department'] as String?,
          createdAt: DateTime.now(),
        );

        final success = await _supabaseService.createCircular(circular);

        if (success) {
          print('[AKTU Syncer] ✅ Added: ${aktuCircular['title']}');
          addedCount++;
        } else {
          print('[AKTU Syncer] ❌ Failed to add: ${aktuCircular['title']}');
        }
      }

      print('[AKTU Syncer] ✅ Sync complete! Added: $addedCount, Skipped: $skippedCount');
    } catch (e) {
      print('[AKTU Syncer] ❌ Error syncing: $e');
      print('[AKTU Syncer] Stack trace: ${StackTrace.current}');
    }
  }

  String _parseDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      print('[AKTU Scraper] Warning: Could not parse date "$dateStr", using today\'s date');
      final today = DateTime.now();
      return '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    }
  }

  String? _extractDepartment(String title) {
    title = title.toLowerCase();

    if (title.contains('exam') || title.contains('schedule')) {
      return 'Academics';
    } else if (title.contains('admission') || title.contains('apply')) {
      return 'Admissions';
    } else if (title.contains('fee') || title.contains('payment')) {
      return 'Finance';
    } else if (title.contains('hostel')) {
      return 'Hostel';
    } else if (title.contains('placement') || title.contains('recruitment')) {
      return 'Placements';
    } else if (title.contains('scholarship')) {
      return 'Scholarships';
    } else if (title.contains('library')) {
      return 'Library';
    } else if (title.contains('sport')) {
      return 'Sports';
    }

    return null;
  }
}
