import 'package:flutter/material.dart';
import 'dart:io' show File, Platform;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class CircularsScreen extends StatefulWidget {
  final String? url;
  
  const CircularsScreen({super.key, this.url});

  @override
  State<CircularsScreen> createState() => _CircularsScreenState();
}

class _CircularsScreenState extends State<CircularsScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _localFilePath;

  @override
  void initState() {
    super.initState();
    _checkForCachedFile();
    _initializeWebViewController();
  }

  void _initializeWebViewController() {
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
              // Replace any HTTP images with HTTPS versions to avoid mixed content
              var images = document.getElementsByTagName('img');
              for (var i = 0; i < images.length; i++) {
                var src = images[i].src;
                if (src && src.startsWith('http://')) {
                  images[i].src = src.replace('http://', 'https://');
                }
              }
              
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
        ),
      )
      ..loadRequest(Uri.parse(
          widget.url ?? 'https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx'));
  }

  Future<void> _checkForCachedFile() async {
    if (widget.url == null) return;
    
    try {
      final filename = path.basename(Uri.parse(widget.url!).path);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$filename');
      
      if (await file.exists()) {
        setState(() {
          _localFilePath = file.path;
        });
        debugPrint('File found in cache: $_localFilePath');
      } else {
        _downloadAndCacheFile();
      }
    } catch (e) {
      debugPrint('Error checking cache: $e');
    }
  }

  Future<void> _downloadAndCacheFile() async {
    if (widget.url == null) return;

    try {
      debugPrint('Downloading file to cache...');
      final response = await http.get(Uri.parse(widget.url!));
      
      if (response.statusCode == 200) {
        final filename = path.basename(Uri.parse(widget.url!).path);
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsBytes(response.bodyBytes);
        
        if (mounted) {
          setState(() {
            _localFilePath = file.path;
          });
          debugPrint('File downloaded and cached: $_localFilePath');
        }
      }
    } catch (e) {
      debugPrint('Error downloading file: $e');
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
          if (widget.url != null)
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(
                    Platform.isIOS ? Icons.ios_share : Icons.share,
                    color: Colors.black,
                  ),
                  onPressed: () async {
                    debugPrint('Share button clicked.');

                    try {
                      if (_localFilePath != null && await File(_localFilePath!).exists()) {
                        debugPrint('Sharing local file: $_localFilePath');
                        
                        final xFile = XFile(_localFilePath!);
                        
                        final box = context.findRenderObject() as RenderBox?;
                        final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

                        final result = await Share.shareXFiles(
                          [xFile],
                          sharePositionOrigin: rect,
                        );
                        debugPrint('File shared. Result: ${result.status}');
                      } else {
                        final urlToShare = widget.url!;
                        debugPrint('Local file not ready. Sharing URL: $urlToShare');

                        final box = context.findRenderObject() as RenderBox?;
                        final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

                        await Share.share(
                          'Check out this circular: $urlToShare',
                          sharePositionOrigin: rect,
                        );
                      }
                    } catch (e, stackTrace) {
                      debugPrint('Error sharing content: $e');
                      debugPrint('Stack trace: $stackTrace');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to share: $e')),
                        );
                      }
                    }
                  },
                );
              }
            ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
