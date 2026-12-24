import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Opens the exact live marketplace website inside the app.
/// Native Flutter screens remain available alongside this complete web experience.
class WebsiteExperienceScreen extends StatefulWidget {
  const WebsiteExperienceScreen({super.key});

  @override
  State<WebsiteExperienceScreen> createState() => _WebsiteExperienceScreenState();
}

class _WebsiteExperienceScreenState extends State<WebsiteExperienceScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _failed = false;

  static final Uri _site = Uri.parse('https://sanchorebazaar.bg5.net/');

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF7F8FA))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (mounted) setState(() {
              _failed = false;
              _progress = 0;
            });
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _progress = 100);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _failed = true);
            }
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            if (uri.scheme == 'http' || uri.scheme == 'https') {
              return NavigationDecision.navigate;
            }
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(_site);
  }

  Future<bool> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (!didPop && await _controller.canGoBack()) {
            await _controller.goBack();
          } else if (!didPop && context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Sanchore Bazaar • पूरी वेबसाइट'),
            actions: [
              IconButton(
                tooltip: 'रीफ्रेश',
                onPressed: () {
                  setState(() {
                    _failed = false;
                    _progress = 0;
                  });
                  _controller.reload();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
            bottom: _progress < 100
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(3),
                    child: LinearProgressIndicator(value: _progress / 100),
                  )
                : null,
          ),
          body: _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48),
                        const SizedBox(height: 12),
                        const Text(
                          'वेबसाइट अभी नहीं खुल सकी। इंटरनेट जाँचें और दोबारा प्रयास करें।',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _failed = false;
                              _progress = 0;
                            });
                            _controller.loadRequest(_site);
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('दोबारा खोलें'),
                        ),
                      ],
                    ),
                  ),
                )
              : WebViewWidget(controller: _controller),
        ),
      );
}
