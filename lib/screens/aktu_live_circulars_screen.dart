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
  bool _isBackgroundSyncing = true;
  double _syncProgress = 0.0; // Track progress
  int _retryCount = 0;
  bool _extractionStarted = false;
  Timer? _refreshTimer; // Timer for periodic refresh

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadCachedData();
    _initializeWebView();
    // Start periodic background refresh
    _startBackgroundRefresh();
  }

  Future<void> _loadCachedData() async {
    try {
      final data = await _supabaseService.fetchCirculars();
      if (mounted) {
        setState(() {
          _allCirculars = data;
          _filteredCirculars = data;
        });
      }
    } catch (e) {
      debugPrint('Error loading cached data: $e');
    }
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted && _isBackgroundSyncing) {
              setState(() {
                // Map loading progress to 0.0 - 0.5 range
                _syncProgress = (progress / 100) * 0.5;
              });
            }
          },
          onPageStarted: (url) {
            // Started loading
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _syncProgress = 0.5);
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
      if (mounted) {
        setState(() => _isBackgroundSyncing = false);
        // Show error only if no data at all
        if (_allCirculars.isEmpty) {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Failed to load circulars. Please check your connection.')),
           );
        }
      }
      return;
    }

    _retryCount++;
    // Background sync - no progress updating needed here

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
      
      int addedCount = 0;
      int total = data.length;
      
      if (mounted) setState(() => _syncProgress = 0.6);

      for (var i = 0; i < total; i++) {
        var item = data[i];
        
        // Update progress based on processed items (map to 0.6 - 1.0)
        if (mounted) {
          setState(() {
            _syncProgress = 0.6 + ((i / total) * 0.4);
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

      if (mounted) {
        setState(() {
           _isBackgroundSyncing = false;
           _syncProgress = 1.0;
        });
        if (addedCount > 0) {
           await _loadCachedData();
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('$addedCount new circulars found!')),
           );
        }
      }

    } catch (e) {
      await Future.delayed(const Duration(seconds: 2));
      _extractionStarted = false; 
      _attemptExtraction(); 
    }
  }

  void _finishSyncAndLoadData({String? error}) async {
      if(mounted) setState(() => _isBackgroundSyncing = false);
      _loadCachedData();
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

  void _startBackgroundRefresh() {
    // Refresh every 30 seconds if syncing is finished
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!_isBackgroundSyncing && mounted) {
        setState(() {
          _isBackgroundSyncing = true;
          _syncProgress = 0.0; // Reset progress
          _retryCount = 0;
          _extractionStarted = false;
        });
        _controller.reload();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Live Circulars', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: _isBackgroundSyncing 
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2.0),
                child: LinearProgressIndicator(
                  value: _syncProgress, // Use determinate progress
                  minHeight: 2.0,
                ),
              )
            : null,
      ),
      body: Stack(
        children: [
          // Hidden WebView for scraping
          SizedBox(
            height: 1, 
            width: 1, 
            child: WebViewWidget(controller: _controller),
          ),
          
          if (_allCirculars.isEmpty && _isBackgroundSyncing)
             const Center(child: Text("Syncing initial data..."))
          else if (_allCirculars.isEmpty)
             const Center(child: Text("No circulars found."))
          else
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search circulars...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                         _isBackgroundSyncing = true;
                         _syncProgress = 0.0;
                         _retryCount = 0;
                         _extractionStarted = false;
                      });
                      _controller.reload();
                    },
                    child: _filteredCirculars.isEmpty 
                      ? ListView(
                          children: const [
                            SizedBox(height: 50),
                            Center(child: Text("No matching circulars found.")),
                          ],
                        )
                      : ListView.builder(
                        itemCount: _filteredCirculars.length,
                        itemBuilder: (context, index) {
                          final circular = _filteredCirculars[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              title: Text(circular.title),
                              subtitle: Text('${circular.issueDate} • ${circular.department ?? "General"}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                 Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CircularsScreen(url: circular.pdfUrl),
                                    ),
                                 );
                              },
                            ),
                          );
                        },
                      ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
