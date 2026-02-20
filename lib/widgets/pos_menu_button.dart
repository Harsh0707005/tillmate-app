/*
  POS button for AppBar - navigates to POS screen.
  Matches web navbar POS button with #404040 background.
  Icon: Icons.point_of_sale (Material) - pos.svg in assets/icons/ is the web SVG but
  stroke-based SVGs can render invisibly with ColorFilter, so we use Material icon for reliability.
*/

import 'package:flutter/material.dart';
import 'package:tillmate/screens/pos/pos_screen.dart';

/// POS button with #404040 background. Use in AppBar actions.
class PosMenuButton extends StatelessWidget {
  const PosMenuButton({super.key});

  static const Color _kPosButtonBg = Color(0xFF404040);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Use pushReplacement to avoid keeping the previous screen in memory.
        // Two heavy screens (e.g. CustomViewScreen + POS) can cause the app to be killed on low memory.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const POSScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _kPosButtonBg,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.point_of_sale,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            const Text(
              'POS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
