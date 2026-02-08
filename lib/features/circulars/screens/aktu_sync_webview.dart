import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:notestack/shared/services/supabase_service.dart';

class AktuSyncWebView extends StatefulWidget {
  const AktuSyncWebView({super.key});

  @override
  State<AktuSyncWebView> createState() => _AktuSyncWebViewState();
}

class _AktuSyncWebViewState extends State<AktuSyncWebView> {
  late final WebViewController _controller;
  final SupabaseService _supabaseService = SupabaseService();
  bool _isSaving = false;
  String _status = "Initializing...";
  double _progress = 0.0;
  int _retryCount = 0;

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context, 0);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign out failed')),
      );
    }
  }

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted && !_isSaving) setState(() => _progress = progress / 100);
          },
          onPageStarted: (String url) {
            if (mounted) setState(() => _status = "Loading page...");
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => _status = "Waiting for data...");
            _startExtractionLoop();
          },
          onWebResourceError: (WebResourceError error) {
            print("WebView Sync Error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse('https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx'));
  }

  void _startExtractionLoop() {
    if (_isSaving) return;
    _retryCount = 0;
    _attemptExtraction();
  }

  Future<void> _attemptExtraction() async {
    if (!mounted || _isSaving) return;

    if (_retryCount >= 15) { 
      if (mounted) setState(() => _status = "Timed out. Could not find circulars table.");
      return;
    }

    _retryCount++;
    if (mounted) setState(() => _status = "Scanning page... (Attempt $_retryCount)");

    try {
      const jsQuery = """
        (function() {
          // 1. Target the specific table ID from your source code
          var table = document.getElementById('tbList');
          
          if (!table) return '[]'; 
          
          var rows = table.getElementsByTagName('tr');
          var data = [];
          
          // 2. Loop through rows (skip header row 0)
          for(var i=1; i<rows.length; i++) {
             var cells = rows[i].getElementsByTagName('td');
             // We know there are exactly 5 columns based on your HTML
             if(cells.length < 5) continue;
             
             // Column 1: Department (Index 1)
             // Column 2: Title (Index 2)
             // Column 3: Date (Index 3)
             // Column 4: Link (Index 4)

             var dept = cells[1].innerText.trim();
             var title = cells[2].innerText.trim();
             var date = cells[3].innerText.trim();
             
             // Extract Link from the Anchor tag in the last cell
             var linkTag = cells[4].getElementsByTagName('a')[0];
             var href = linkTag ? linkTag.getAttribute('href') : null;
             
             if(href) {
                // Ensure absolute URL
                if(!href.startsWith('http')) {
                   href = 'https://erp.aktu.ac.in/Webpages/Public/Circular/' + href;
                }
                
                data.push({
                  title: title,
                  dateStr: date,
                  department: dept, // Capture actual department too!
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
      try {
        data = jsonDecode(jsonStr);
      } catch (e) {
      }
      
      if (data.isEmpty) {
        await Future.delayed(const Duration(seconds: 2));
        _attemptExtraction();
        return;
      }

      if (mounted) {
        setState(() {
        _isSaving = true;
        _status = "Found ${data.length} circulars! Saving...";
      });
      }

      int addedCount = 0;
      print("📝 [AKTU Sync] Starting save process for ${data.length} items...");

      for (var i = 0; i < data.length; i++) {
        var item = data[i];
        
        try {
          final title = item['title'];
          final dateStr = item['dateStr'];
          final pdfUrl = item['pdfUrl'];
          final dept = item['department'];

          print("🔹 Processing item ${i+1}: $title ($dateStr)");

          String isoDate = DateTime.now().toIso8601String();
          try {
             final parts = dateStr.toString().split('-');
             if (parts.length == 3) {
               final day = parts[0];
               final monthStr = parts[1].toLowerCase();
               final year = parts[2];
               
               const months = {
                 'jan': '01', 'feb': '02', 'mar': '03', 'apr': '04', 
                 'may': '05', 'jun': '06', 'jul': '07', 'aug': '08', 
                 'sep': '09', 'oct': '10', 'nov': '11', 'dec': '12'
               };
               
               final month = months[monthStr] ?? '01';
               isoDate = "$year-$month-$day";
             }
          } catch (e) {
            print("⚠️ Date parse error for '$dateStr': $e");
          }

          String department = dept.toString().length > 2 ? dept : 'General';
          
          print("   Checking duplicate...");
          final existing = await _supabaseService.client
              .from('circulars')
              .select()
              .eq('title', title)
              .eq('issue_date', isoDate)
              .maybeSingle()
              .timeout(const Duration(seconds: 5));

          if (existing == null) {
            print("   ✨ Inserting new record...");
            await _supabaseService.client.from('circulars').insert({
              'title': title,
              'issue_date': isoDate,
              'description': title,
              'pdf_url': pdfUrl,
              'department': department,
              'created_at': DateTime.now().toIso8601String(),
            }).timeout(const Duration(seconds: 5));
            addedCount++;
          } else {
            print("   ⏭️ Skipped (Exists)");
          }
        } catch (e, stack) {
          print("❌ Error saving item $i: $e");
          print(stack);
        }
        
        if (mounted && i % 2 == 0) {
           setState(() => _status = "Saving ${i+1}/${data.length}...");
        }
      }
      
      print("✅ [AKTU Sync] Finished! Added $addedCount new circulars.");

      if (mounted) {
        if (Navigator.canPop(context)) {
          Navigator.pop(context, addedCount);
        }
      }

    } catch (e, stack) {
      print("❌ [AKTU Sync] CRITICAL ERROR: $e");
      print(stack);
      if (mounted && !_isSaving) {
         await Future.delayed(const Duration(seconds: 2));
         _attemptExtraction();
      } else if (mounted) {
         setState(() => _status = "Error saving: $e");
         await Future.delayed(const Duration(seconds: 3));
         if (Navigator.canPop(context)) Navigator.pop(context, 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Syncing AKTU Data"), 
  automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          SizedBox(
            height: 1, 
            width: 1, 
            child: WebViewWidget(controller: _controller),
          ),
          
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isSaving) 
                    const Icon(Icons.cloud_upload_outlined, size: 64, color: Colors.blue)
                  else 
                    const SizedBox(height: 64, width: 64, child: CircularProgressIndicator()),
                  
                  const SizedBox(height: 24),
                  Text(
                    _status, 
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  
                  const SizedBox(height: 48),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context, 0),
                    child: const Text("Cancel"),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isSaving ? null : _signOut,
                    child: const Text('Sign out'),
                  ),
                  const SizedBox(height: 12),
                  if (_progress < 1.0)
                    Text(
                      "Loading Site: ${(_progress * 100).toInt()}%",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}