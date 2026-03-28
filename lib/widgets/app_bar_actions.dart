import 'package:flutter/material.dart';
import 'package:tillmate/widgets/language_switch_button.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

/// Standard AppBar actions: language (EN/ES), POS shortcut, profile menu.
const List<Widget> kAppBarTrailingWithProfile = [
  LanguageSwitchButton(),
  PosMenuButton(),
  ProfileMenuButton(),
];

/// Language + profile only (e.g. tabs that embed list tables without a POS shortcut).
const List<Widget> kAppBarTrailingLanguageAndProfile = [
  LanguageSwitchButton(),
  ProfileMenuButton(),
];
