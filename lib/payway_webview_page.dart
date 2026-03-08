import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PayWayWebViewPage extends StatelessWidget {
  final String url;

  const PayWayWebViewPage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ABA QR Payment"),
      ),
      body: SafeArea(
        child: WebViewWidget(
          controller: WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..loadRequest(Uri.parse(url)),
        ),
      ),
    );
  }
}

