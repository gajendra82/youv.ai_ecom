import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SkinAnalysisWebViewPage extends StatefulWidget {
  const SkinAnalysisWebViewPage({super.key});

  @override
  State<SkinAnalysisWebViewPage> createState() =>
      _SkinAnalysisWebViewPageState();
}

class _SkinAnalysisWebViewPageState
    extends State<SkinAnalysisWebViewPage> {

  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() {
              _loading = false;
            });
          },
        ),
      )
      ..loadRequest(
        Uri.parse(
          'https://akumentis.youv.ai/',
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skin Analysis'),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}