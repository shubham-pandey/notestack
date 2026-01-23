import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CircularsScreen extends StatefulWidget {
  final String? url;
  
  const CircularsScreen({super.key, this.url});

  @override
  State<CircularsScreen> createState() => _CircularsScreenState();
}

class _CircularsScreenState extends State<CircularsScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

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
            // Inject JavaScript to show only the table and zoom it to fill padding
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
        ),
      )
      ..loadRequest(Uri.parse(
          widget.url ?? 'https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx'));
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
