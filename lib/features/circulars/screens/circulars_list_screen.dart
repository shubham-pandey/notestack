import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'circulars_screen.dart';

class CircularsListScreen extends StatefulWidget {
  const CircularsListScreen({super.key});

  @override
  State<CircularsListScreen> createState() => _CircularsListScreenState();
}

class _CircularsListScreenState extends State<CircularsListScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF3F4F6))
      ..setUserAgent('Mozilla/5.0 (iPhone; CPU iPhone OS 13_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/13.0.5 Mobile/15E148 Safari/604.1')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
              });
            }
          },
          onPageFinished: (String url) async {
            await _controller.runJavaScript("""
              var table = document.getElementById('ctl00_ContentPlaceHolder1_grdCircular');
              if (table) {
                // Hide all body elements except the table
                var bodyElements = document.body.children;
                for (var i = 0; i < bodyElements.length; i++) {
                  if (bodyElements[i] !== table) {
                    bodyElements[i].style.display = 'none';
                  }
                }
                // Style the table and zoom it to fill space
                table.style.margin = '0';
                table.style.padding = '0';
                table.style.width = '100%';
                table.style.overflow = 'visible';
                document.body.style.margin = '0';
                document.body.style.padding = '0';
                document.body.style.background = '#F3F4F6';
                document.body.style.overflow = 'visible';
                document.documentElement.style.margin = '0';
                document.documentElement.style.padding = '0';
                document.documentElement.style.zoom = '1.5';
              }
            """);
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.contains('pdf') || request.url.contains('circular')) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CircularsScreen(url: request.url),
                ),
              );
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(
          'https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx'));
  }

  Future<void> _manualSync() async {
    try {
      setState(() {
        _isSyncing = true;
      });

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('Syncing AKTU circulars...'),
                  ],
                ),
              ),
            );
          },
        );
      }

      final response = await Supabase.instance.client.functions
          .invoke('sync-aktu-circulars');

      if (mounted) {
  Navigator.pop(context);
      }

      if (response.status == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Sync completed successfully!'),
              duration: Duration(seconds: 3),
              backgroundColor: Colors.green,
            ),
          );
          
          await _controller.reload();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Sync failed: ${response.status}'),
              duration: const Duration(seconds: 3),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
  Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'AKTU Circulars',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: _isSyncing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.refresh, color: Colors.black),
              onPressed: _isSyncing ? null : _manualSync,
              tooltip: 'Sync AKTU Circulars',
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _manualSync,
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
