/*
  Wallet Webview Screen
  Renders the web wallet directly in a webview (used when user navigates to
  Digital Wallet from the app). The native WalletOverviewScreen code is
  preserved in wallet_overview_screen.dart.
*/

import 'package:flutter/material.dart';
import 'package:tillmate/widgets/webview_screen.dart';

class WalletWebviewScreen extends StatelessWidget {
  const WalletWebviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WebviewScreen(
      title: 'Wallet',
      url: 'wallet',
    );
  }
}
