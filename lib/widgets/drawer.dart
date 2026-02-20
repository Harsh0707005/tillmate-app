/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: drawer

  Revamped to match web sidebar design (sidebar.blade.php):
  - Background: #f7f7fb
  - Section labels: uppercase, letter-spacing, #99a1af
  - Menu items: 40px height, 8px border-radius, #707070 default
  - Active/Hover: white bg, #efefef border, subtle shadow, #111827 text
  - Submenu: indented (padding-left), #6a7282 text, #EFEFEF active bg
  - Collapse arrow for expandable groups
*/

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/models/nav_link.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/utils/get_nav_link.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

/// Web sidebar color palette (from sidebar.blade.php)
class _WebSidebarColors {
  static const Color background = Color(0xFFF7F7FB);
  static const Color sectionLabel = Color(0xFF99A1AF);
  static const Color menuItemDefault = Color(0xFF707070);
  static const Color menuItemActiveText = Color(0xFF111827);
  static const Color border = Color(0xFFEFEFEF);
  static const Color activeBg = Color(0xFFFFFFFF);
  static const Color activeParentBg = Color(0xFFFAFAFA);
  static const Color submenuText = Color(0xFF6A7282);
  static const Color submenuActiveBg = Color(0xFFEFEFEF);
  static const Color collapseArrow = Color(0xFF9CA3AF);
  static BoxShadow get itemShadow => BoxShadow(
        color: const Color(0xFF2C3635).withValues(alpha: 0.03),
        blurRadius: 1.5,
        offset: const Offset(0, 1),
      );
}

bool _pathMatches(String? current, String? id) {
  if (current == null || id == null) return false;
  final c = current.replaceFirst(RegExp(r'^/'), '');
  final i = id.replaceFirst(RegExp(r'^/'), '');
  return c == i || c.startsWith('$i/') || i.startsWith('$c/');
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final navLinks = context
        .watch<CommonDataProvider>()
        .drawer
        .map((d) => NavLink.fromJson(d))
        .where((navLink) => navLink.type?.toString().toLowerCase() != "wholesale") // Commented out wholesale option
        .toList();

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          color: useThemeMode(
            context,
            light: _WebSidebarColors.background,
            dark: AppColors.darkBG[getThemeColorKey(context)] ?? const Color(0xFF111827),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
                child: Image.asset(
                  getAppLogo(context)!,
                  height: 36,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (int i = 0; i < navLinks.length; i++) ...[
                      DrawerCard(
                        navLink: navLinks[i],
                        type: "navlink",
                        isLast: i == navLinks.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawerCard extends StatefulWidget {
  const DrawerCard({
    super.key,
    required this.navLink,
    required this.type,
    this.isLast = false,
  });

  final NavLink navLink;
  final String type;
  final bool isLast;

  @override
  State<DrawerCard> createState() => _DrawerCardState();
}

class _DrawerCardState extends State<DrawerCard> {
  String? _getCurrentPath(BuildContext context) {
    final route = ModalRoute.of(context);
    return route?.settings.name;
  }

  String? _getNavIdentifier(NavLink link) {
    // api_url/path for API screens; title for custom screens (e.g. Departments)
    return link.apiUrl ?? link.path ?? link.title;
  }

  bool _isActive(BuildContext context, NavLink link) {
    return _pathMatches(_getCurrentPath(context), _getNavIdentifier(link));
  }

  bool _hasActiveChild(NavLink link) {
    if (link.links == null) return false;
    for (final child in link.links!) {
      if (_pathMatches(_getCurrentPath(context), _getNavIdentifier(child))) {
        return true;
      }
      if (_hasActiveChild(child)) return true;
    }
    return false;
  }

  void _navigate(BuildContext context) {
    final navLink = widget.navLink;
    final identifier = _getNavIdentifier(navLink);

    void doPush(Widget screen) {
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: RouteSettings(name: identifier ?? navLink.title),
          builder: (ctx) => screen,
        ),
      );
    }

    void doReplace(Widget screen) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          settings: RouteSettings(name: identifier ?? navLink.title),
          builder: (ctx) => screen,
        ),
      );
    }

    if (navLink.onTap != null) {
      navLink.onTap!(context);
      return;
    }

    if (navLink.path != null && navLink.screen == null) {
      if (navLink.replaceScreen) {
        Navigator.of(context).pushReplacementNamed(navLink.path!);
      } else {
        Navigator.of(context).pushNamed(navLink.path!);
      }
    } else if (navLink.path == null && navLink.screen != null) {
      if (navLink.replaceScreen) {
        doReplace(navLink.screen!);
      } else {
        doPush(navLink.screen!);
      }
    } else {
      doPush(getNavScreen(context, navLink));
    }
  }

  @override
  Widget build(BuildContext context) {
    final navLink = widget.navLink;
    final isDarkMode = isDark(context);

    // Section header (Core Modules, Insights, System)
    if (navLink.type == 'header') {
      return Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6, left: 12, right: 12),
        child: Text(
          navLink.title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.56,
            color: useThemeMode(
              context,
              light: _WebSidebarColors.sectionLabel,
              dark: AppColors.greyscaleColor[300]!,
            ),
          ),
        ),
      );
    }

    // Expandable group
    if (navLink.group && (navLink.links ?? []).isNotEmpty) {
      final isExpanded = _hasActiveChild(navLink);
      return Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: _WebSidebarExpansionTile(
          initiallyExpanded: isExpanded,
          navLink: navLink,
          type: widget.type,
          isActive: _hasActiveChild(navLink),
          onSubLinkTap: (childLink) => _navigateFromSubLink(context, childLink),
          getCurrentPath: _getCurrentPath,
          getNavIdentifier: _getNavIdentifier,
          isLast: widget.isLast,
        ),
      );
    }

    // Direct link (non-group)
    final isActive = _isActive(context, navLink);
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isLast ? 24 : 4),
      child: _WebSidebarMenuItem(
        title: navLink.title,
        icon: DrawerIcon(
          iconType: navLink.iconType,
          icon: navLink.icon,
          isActive: isActive,
          isDarkMode: isDarkMode,
        ),
        isActive: isActive,
        isDarkMode: isDarkMode,
        onTap: () => _navigate(context),
      ),
    );
  }

  void _navigateFromSubLink(BuildContext context, NavLink childLink) {
    final identifier = _getNavIdentifier(childLink);

    void doPush(Widget screen) {
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: RouteSettings(name: identifier ?? childLink.title),
          builder: (ctx) => screen,
        ),
      );
    }

    if (childLink.onTap != null) {
      childLink.onTap!(context);
      return;
    }
    if (childLink.path != null && childLink.screen == null) {
      if (childLink.replaceScreen) {
        Navigator.of(context).pushReplacementNamed(childLink.path!);
      } else {
        Navigator.of(context).pushNamed(childLink.path!);
      }
    } else if (childLink.screen != null) {
      doPush(childLink.screen!);
    } else {
      doPush(getNavScreen(context, childLink));
    }
  }
}

/// Menu item matching web sidebar style (40px height, 8px radius, hover/active states)
class _WebSidebarMenuItem extends StatefulWidget {
  const _WebSidebarMenuItem({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.isDarkMode,
    required this.onTap,
  });

  final String title;
  final Widget icon;
  final bool isActive;
  final bool isDarkMode;
  final VoidCallback onTap;

  @override
  State<_WebSidebarMenuItem> createState() => _WebSidebarMenuItemState();
}

class _WebSidebarMenuItemState extends State<_WebSidebarMenuItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final showActive = widget.isActive || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 40,
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: showActive
                  ? (widget.isDarkMode
                      ? Colors.white.withValues(alpha: 0.08)
                      : _WebSidebarColors.activeBg)
                  : Colors.transparent,
              border: Border.all(
                color: showActive ? _WebSidebarColors.border : Colors.transparent,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: showActive && !widget.isDarkMode
                  ? [_WebSidebarColors.itemShadow]
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(width: 32, child: widget.icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: showActive ? FontWeight.w600 : FontWeight.w500,
                      color: showActive
                          ? (widget.isDarkMode
                              ? Colors.white
                              : _WebSidebarColors.menuItemActiveText)
                          : (widget.isDarkMode
                              ? AppColors.greyscaleColor[300]
                              : _WebSidebarColors.menuItemDefault),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Expansion tile styled like web sidebar
class _WebSidebarExpansionTile extends StatefulWidget {
  const _WebSidebarExpansionTile({
    required this.navLink,
    required this.type,
    required this.isActive,
    required this.onSubLinkTap,
    required this.getCurrentPath,
    required this.getNavIdentifier,
    this.initiallyExpanded = false,
    this.isLast = false,
  });

  final NavLink navLink;
  final String type;
  final bool isActive;
  final Function(NavLink) onSubLinkTap;
  final String? Function(BuildContext) getCurrentPath;
  final String? Function(NavLink) getNavIdentifier;
  final bool initiallyExpanded;
  final bool isLast;

  @override
  State<_WebSidebarExpansionTile> createState() =>
      _WebSidebarExpansionTileState();
}

class _WebSidebarExpansionTileState extends State<_WebSidebarExpansionTile> {
  late bool _expanded;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  void didUpdateWidget(covariant _WebSidebarExpansionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep expanded when a child is active (current screen) - matches web behavior
    if (widget.initiallyExpanded && !_expanded) {
      setState(() => _expanded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = isDark(context);
    final showActive = widget.isActive || _hovered;

    return Column(
      children: [
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: showActive
                  ? (isDarkMode
                      ? Colors.white.withValues(alpha: 0.06)
                      : _WebSidebarColors.activeParentBg)
                  : Colors.transparent,
              border: Border.all(
                color: showActive ? _WebSidebarColors.border : Colors.transparent,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      color: _expanded && !isDarkMode
                          ? _WebSidebarColors.activeBg
                          : Colors.transparent,
                      border: Border.all(
                        color: _expanded ? _WebSidebarColors.border : Colors.transparent,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: _expanded && !isDarkMode
                          ? [_WebSidebarColors.itemShadow]
                          : null,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: DrawerIcon(
                            iconType: widget.navLink.iconType,
                            icon: widget.navLink.icon,
                            isActive: showActive,
                            isDarkMode: isDarkMode,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.navLink.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: (showActive || _expanded) ? FontWeight.w600 : FontWeight.w500,
                              color: showActive || _expanded
                                  ? (isDarkMode
                                      ? Colors.white
                                      : _WebSidebarColors.menuItemActiveText)
                                  : (isDarkMode
                                      ? AppColors.greyscaleColor[300]
                                      : _WebSidebarColors.menuItemDefault),
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 20,
                            color: showActive || _expanded
                                ? (isDarkMode ? Colors.white70 : _WebSidebarColors.menuItemActiveText)
                                : _WebSidebarColors.collapseArrow,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: (widget.navLink.links ?? [])
                          .where((link) => link.type?.toString().toLowerCase() != "wholesale") // Commented out wholesale option from nested links
                          .map(
                            (link) {
                              final current = widget.getCurrentPath(context);
                              final id = widget.getNavIdentifier(link);
                              final isActive = _pathMatches(current, id);
                              return _WebSidebarSubmenuItem(
                                navLink: link,
                                isActive: isActive,
                                isDarkMode: isDarkMode,
                                onTap: () => widget.onSubLinkTap(link),
                              );
                            },
                          )
                          .toList(),
                    ),
                  ),
                  crossFadeState:
                      _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: widget.isLast ? 24 : 4),
      ],
    );
  }
}

class _WebSidebarSubmenuItem extends StatefulWidget {
  const _WebSidebarSubmenuItem({
    required this.navLink,
    required this.isActive,
    required this.isDarkMode,
    required this.onTap,
  });

  final NavLink navLink;
  final bool isActive;
  final bool isDarkMode;
  final VoidCallback onTap;

  @override
  State<_WebSidebarSubmenuItem> createState() => _WebSidebarSubmenuItemState();
}

class _WebSidebarSubmenuItemState extends State<_WebSidebarSubmenuItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final showActive = widget.isActive || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: showActive
                    ? (widget.isDarkMode
                        ? Colors.white.withValues(alpha: 0.06)
                        : _WebSidebarColors.submenuActiveBg)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                boxShadow: showActive && !widget.isDarkMode
                    ? [_WebSidebarColors.itemShadow]
                    : null,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.navLink.title,
                  style: TextStyle(
                    fontSize: 13.6,
                    fontWeight: showActive ? FontWeight.w600 : FontWeight.w500,
                    color: showActive
                        ? (widget.isDarkMode
                            ? Colors.white
                            : _WebSidebarColors.menuItemActiveText)
                        : (widget.isDarkMode
                            ? AppColors.greyscaleColor[400]
                            : _WebSidebarColors.submenuText),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DrawerIcon extends StatelessWidget {
  const DrawerIcon({
    super.key,
    required this.iconType,
    this.icon,
    this.isActive = false,
    this.isDarkMode = false,
  });

  final String iconType;
  final dynamic icon;
  final bool isActive;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = isActive
        ? (isDarkMode ? Colors.white : _WebSidebarColors.menuItemActiveText)
        : (isDarkMode ? (AppColors.greyscaleColor[300] ?? Colors.grey) : _WebSidebarColors.menuItemDefault);

    switch (iconType) {
      case NavLink.heroIcon:
        return HeroIcon(
          icon,
          color: iconColor,
          size: 16,
        );
      case NavLink.assetIcon:
        return Image.asset(
          icon,
          color: iconColor,
          width: 16,
          height: 16,
        );
      case NavLink.fontAwesomeIcon:
        return Icon(
          icon,
          color: iconColor,
          size: 16,
        );
      case NavLink.svgIcon:
        return SvgPicture.asset(
          icon as String,
          width: 16,
          height: 16,
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        );
      default:
        return Icon(
          icon ?? Icons.circle,
          color: iconColor,
          size: 16,
        );
    }
  }
}
