import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewScreen extends StatefulWidget {
  const WebviewScreen({
    super.key,
    required this.url,
    required this.title,
    this.fullScreen = false,
    this.useAuthWrapper = true,
    this.showBackOnlyAppBar = false,
  });

  final String title;
  final String url;
  final bool fullScreen;
  final bool useAuthWrapper;
  final bool showBackOnlyAppBar;

  @override
  State<WebviewScreen> createState() => _WebviewScreenState();
}

class _WebviewScreenState extends State<WebviewScreen> {
  WebViewController? controller;

  @override
  void initState() {
    super.initState();
    loadWebView();
  }

  Future<void> loadWebView() async {
    final prefs = await SharedPreferences.getInstance();

    context.read<CommonDataProvider>().getData();

    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    // Remove trailing slash if present
    if (serverUrl.endsWith('/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 1);
    }

    // Replace '/api' with '' (remove it)
    serverUrl = serverUrl.replaceFirst('/api', '');

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {
            // Ensure viewport uses full width (no CSS manipulation - only viewport meta)
            if (controller != null) {
              controller!.runJavaScript('''
                (function() {
                  var meta = document.querySelector('meta[name="viewport"]');
                  if (!meta) {
                    meta = document.createElement('meta');
                    meta.name = 'viewport';
                    document.head.appendChild(meta);
                  }
                  meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                })();
              ''');
            }
          },
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      );
    if (widget.useAuthWrapper) {
      controller!.loadRequest(
        Uri.parse(
          '$serverUrl/webview/auth?redirect=${Uri.encodeComponent(widget.url)}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
    } else {
      controller!.loadRequest(Uri.parse(widget.url));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final body = controller == null
        ? Center(
            child: CircularProgressIndicator.adaptive(),
          )
        : widget.fullScreen
            ? SizedBox.expand(
                child: WebViewWidget(
                  controller: controller!,
                ),
              )
            : SafeArea(
                // Don't add horizontal padding so webview uses full width on tablets
                left: false,
                right: false,
                child: SizedBox.expand(
                  child: WebViewWidget(
                    controller: controller!,
                  ),
                ),
              );

    if (widget.showBackOnlyAppBar) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(widget.title),
        ),
        body: body,
      );
    }

    if (widget.fullScreen) {
      return Scaffold(body: body);
    }

    return Scaffold(
      appBar: AppBar(
        actions: const [PosMenuButton(), ProfileMenuButton()],
        title: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              widget.title,
            ).animate().slideX(
                  begin: -1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: body,
    );
  }
}
