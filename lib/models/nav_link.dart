/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: nav_link
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/nav_links.dart';

class NavLink {
  final String title;
  final String? type;
  final dynamic icon;
  final String iconType;
  final bool group;
  final List<NavLink>? links;
  final Function(BuildContext context)? onTap;
  final String? path;
  final bool replaceScreen;
  final Widget? screen;
  final String? apiUrl;
  final String? action;

  static const String materialIcon = "materialicon";
  static const String fontAwesomeIcon = "fontawesome";
  static const String heroIcon = "heroicon";
  static const String assetIcon = "asset";
  static const String svgIcon = "svg";

  NavLink({
    this.onTap,
    this.type,
    this.path,
    this.replaceScreen = false,
    required this.title,
    this.icon,
    this.iconType = "materialicon",
    required this.group,
    this.screen,
    this.links,
    this.action,
    this.apiUrl,
  });

  factory NavLink.fromJson(Map json) {
    return NavLink(
      type: json['type'],
      path: json['path'],
      replaceScreen: json['replace_screen'] ?? false,
      title: json['title'],
      icon: icons[json['icon']]?['icon'],
      iconType: icons[json['icon']]?['icon_type'].toString() ?? "materialicon",
      group: json['group'] ?? false,
      screen: customScreens[json['screen']],
      links: (json['links'] as List?)
          ?.map((link) => NavLink.fromJson(link))
          .toList(),
      action: json['action'],
      apiUrl: json['api_url'],
    );
  }
}
