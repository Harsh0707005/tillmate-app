import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/providers/locale_provider.dart';

/// AppBar action button to toggle EN ↔ ES.
class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key});

  static const _supported = [
    {'code': 'en', 'label': 'EN', 'flag': '🇺🇸', 'name': 'English'},
    {'code': 'es', 'label': 'ES', 'flag': '🇪🇸', 'name': 'Español'},
  ];

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleProvider>().locale.languageCode;
    final onAppBar = Theme.of(context).appBarTheme.foregroundColor ??
        Theme.of(context).colorScheme.onSurface;
    
    final currentLangInfo = _supported.firstWhere(
      (lang) => lang['code'] == current,
      orElse: () => _supported.first,
    );

    return PopupMenuButton<String>(
      tooltip: AppLocalizations.of(context).language,
      offset: const Offset(0, 48),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(
            color: onAppBar.withOpacity(0.5),
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(currentLangInfo['flag']!, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              currentLangInfo['name']!,
              style: TextStyle(
                color: onAppBar,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: onAppBar, size: 16),
          ],
        ),
      ),
      onSelected: (code) {
        context.read<LocaleProvider>().setLocale(Locale(code));
      },
      itemBuilder: (_) => _supported.map((lang) {
        final isActive = lang['code'] == current;
        return PopupMenuItem<String>(
          value: lang['code'],
          child: Row(
            children: [
              Text(lang['flag']!, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Text(
                lang['name']!,
                style: TextStyle(
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (isActive) ...[
                const Spacer(),
                const Icon(Icons.check, size: 16, color: Color(0xFF16A34A)),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
