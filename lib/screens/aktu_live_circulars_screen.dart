import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/circular.dart';
import '../services/supabase_service.dart';
import 'circulars_screen.dart';

class AktuLiveCircularsScreen extends StatefulWidget {
  const AktuLiveCircularsScreen({super.key});

  @override
  State<AktuLiveCircularsScreen> createState() => _AktuLiveCircularsScreenState();
}

class _AktuLiveCircularsScreenState extends State<AktuLiveCircularsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  
  // -- UI State --
  List<Circular> _allCirculars = [];
  List<Circular> _filteredCirculars = [];
  final TextEditingController _searchController = TextEditingController();
  
  // -- Sync/WebView State --
  late final WebViewController _controller;
  bool _isSyncing = true;
  double _progressValue = 0.0; // 0.0 to 1.0
  int _retryCount = 0;
  bool _extractionStarted = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            // Mapping WebView load (0-100) to Progress bar (0.0 - 0.5)
            if (mounted && progress < 100) {
              setState(() {
                _progressValue = (progress / 100) * 0.5;
              });
            }
          },
          onPageStarted: (url) {
            // Started loading
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _progressValue = 0.5); // Halfway done
            _startExtractionLoop();
          },
          onWebResourceError: (error) {},
        ),
      )
      ..loadRequest(Uri.parse('https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx'));
  }

  void _startExtractionLoop() {
    if (_extractionStarted) return;
    _extractionStarted = true;
    _retryCount = 0;
    _attemptExtraction();
  }

  Future<void> _attemptExtraction() async {
    if (!mounted) return;

    if (_retryCount >= 15) { 
      _finishSyncAndLoadData(error: "Website timeout. Showing cached data.");
      return;
    }

    _retryCount++;
    if (mounted) {
       setState(() {
         // Tiny progress bump during scanning phases
         if (_progressValue < 0.6) _progressValue += 0.01;
       });
    }

    try {
      const jsQuery = """
        (function() {
          var table = document.getElementById('tbList');
          if (!table) return '[]'; 
          
          var rows = table.getElementsByTagName('tr');
          var data = [];
          
          for(var i=1; i<rows.length; i++) {
             var cells = rows[i].getElementsByTagName('td');
             if(cells.length < 5) continue;
             
             var dept = cells[1].innerText.trim();
             var title = cells[2].innerText.trim();
             var date = cells[3].innerText.trim();
             var linkTag = cells[4].getElementsByTagName('a')[0];
             var href = linkTag ? linkTag.getAttribute('href') : null;
             
             if(href) {
                if(!href.startsWith('http')) {
                   href = 'https://erp.aktu.ac.in/Webpages/Public/Circular/' + href;
                }
                data.push({
                  title: title,
                  dateStr: date,
                  department: dept,
                  pdfUrl: href
                });
             }
          }
          return JSON.stringify(data);
        })();
      """;

      final result = await _controller.runJavaScriptReturningResult(jsQuery);
      
      String jsonStr = result.toString();
      if (jsonStr.startsWith('"') && jsonStr.endsWith('"')) {
        jsonStr = jsonStr.substring(1, jsonStr.length - 1);
        jsonStr = jsonStr.replaceAll(r'\"', '"').replaceAll(r'\\', r'\');
      }

      List<dynamic> data = [];
      try { data = jsonDecode(jsonStr); } catch (_) {}
      
      if (data.isEmpty) {
        await Future.delayed(const Duration(seconds: 2));
        _extractionStarted = false; 
        _attemptExtraction();
        return;
      }

      // --- Data Found ---
      if (mounted) setState(() => _progressValue = 0.6);

      int addedCount = 0;
      int total = data.length;

      for (var i = 0; i < total; i++) {
        var item = data[i];
        
        // Update progress bar
        if (mounted) {
          setState(() {
            _progressValue = 0.6 + ((i / total) * 0.3); // Map 0->100% of items to 0.6->0.9
          });
        }

        final title = item['title'];
        final dateStr = item['dateStr'];
        final pdfUrl = item['pdfUrl'];
        final dept = item['department'];

        String isoDate = DateTime.now().toIso8601String();
        try {
           final parts = dateStr.toString().split('-');
           if (parts.length == 3) {
             final months = {'jan':'01','feb':'02','mar':'03','apr':'04','may':'05','jun':'06',
                             'jul':'07','aug':'08','sep':'09','oct':'10','nov':'11','dec':'12'};
             final month = months[parts[1].toLowerCase()] ?? '01';
             isoDate = "${parts[2]}-$month-${parts[0]}";
           }
        } catch (_) {}

        String department = dept.toString().length > 2 ? dept : 'General';

        try {
          final existing = await _supabaseService.client
              .from('circulars')
              .select('id')
              .eq('title', title)
              .eq('issue_date', isoDate)
              .maybeSingle();

          if (existing == null) {
            await _supabaseService.client.from('circulars').insert({
              'title': title,
              'issue_date': isoDate,
              'description': title,
              'pdf_url': pdfUrl,
              'department': department,
              'created_at': DateTime.now().toIso8601String(),
            });
            addedCount++;
          }
        } catch (e) {
          // ignore error
        }
      }

      if (mounted) setState(() => _progressValue = 1.0);
      
      // Delay slightly so user sees 100%
      await Future.delayed(const Duration(milliseconds: 500));
      _finishSyncAndLoadData(successMessage: addedCount > 0 ? "Added $addedCount new circulars" : null);

    } catch (e) {
      // Retry
      await Future.delayed(const Duration(seconds: 2));
      _extractionStarted = false; 
      _attemptExtraction();
    }
  }

  Future<void> _finishSyncAndLoadData({String? error, String? successMessage}) async {
    try {
      final newCirculars = await _supabaseService.fetchCirculars();
      if (mounted) {
        setState(() {
          _allCirculars = newCirculars;
          _filteredCirculars = newCirculars;
          _isSyncing = false; 
        });
        
        if (error != null) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.orange));
        } else if (successMessage != null) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMessage), backgroundColor: Colors.green));
        }
      }
    } catch (e) {
      if (mounted) {
         setState(() {
           _isSyncing = false; 
         });
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCirculars = _allCirculars;
      } else {
        _filteredCirculars = _allCirculars
            .where((circular) =>
                circular.title.toLowerCase().contains(query) ||
                circular.description.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('AKTU Circulars', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // 1. Hidden WebView
          SizedBox(height: 1, width: 1, child: WebViewWidget(controller: _controller)),

          // 2. Content
          _isSyncing ? _buildSyncLoadingScreen() : _buildDataListScreen(),
        ],
      ),
    );
  }

  Widget _buildSyncLoadingScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            
            // Replaced dynamic text with static message
            const Text(
              "Loading latest circulars...", 
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            
            const SizedBox(height: 20),
            
            // Linear Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progressValue,
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataListScreen() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search circulars...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: _filteredCirculars.isEmpty
              ? const Center(child: Text("No circulars found."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredCirculars.length,
                  itemBuilder: (context, index) {
                    final circular = _filteredCirculars[index];
                    return CircularCard(circular: circular);
                  },
                ),
        ),
      ],
    );
  }
}

class CircularCard extends StatelessWidget {
  final Circular circular;

  const CircularCard({super.key, required this.circular});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: InkWell(
        onTap: () {
          // Navigate to PDF viewer if URL exists
          if (circular.pdfUrl.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CircularsScreen(url: circular.pdfUrl),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                circular.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Description
              if (circular.description.isNotEmpty)
                Text(
                  circular.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              // Date and Department
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    circular.issueDate,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  if (circular.department != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        circular.department!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
