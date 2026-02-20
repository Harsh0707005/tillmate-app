/*
  Profile menu button for AppBar - dropdown with Profile and Logout.
  Similar to web navbar profile dropdown.
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/widgets/webview_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Profile icon button that shows a dropdown with Profile and Logout.
/// Use in AppBar actions.
class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.person_outline),
      tooltip: 'Profile',
      onSelected: (value) => _onSelected(context, value),
      itemBuilder: (context) => [
        const PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20),
              SizedBox(width: 12),
              Text('Profile'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20),
              SizedBox(width: 12),
              Text('Logout'),
            ],
          ),
        ),
      ],
    );
  }

  void _onSelected(BuildContext context, String value) {
    if (value == 'profile') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const WebviewScreen(
            title: 'Account Settings',
            url: 'setting/account_setting',
          ),
        ),
      );
    } else if (value == 'logout') {
      _performLogout(context);
    }
  }

  Future<void> _performLogout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.loginKey);
    Loading.stop(context);
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }
}
