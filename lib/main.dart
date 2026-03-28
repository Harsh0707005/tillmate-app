/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: main
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/theme_appearence.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/theme_colors.dart';
import 'package:tillmate/constants/theme_fonts.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/providers/debug_provider.dart';
import 'package:tillmate/providers/locale_provider.dart';
import 'package:tillmate/providers/theme_provider.dart';
import 'package:tillmate/screens/auth/welcome.dart';
import 'package:tillmate/themes/dark_theme.dart';
import 'package:tillmate/themes/light_theme.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:tillmate/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Disable edge-to-edge so system bars don't overlap content
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CommonDataProvider()),
        ChangeNotifierProvider(create: (_) => DebugProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const SaleProApp(),
    ),
  );
}

class SaleProApp extends StatefulWidget {
  const SaleProApp({super.key});

  @override
  State<SaleProApp> createState() => _SaleProAppState();
}

class _SaleProAppState extends State<SaleProApp> {
  @override
  void initState() {
    super.initState();

    fetchTheme(context);
    initializeOnesignal();
  }

  Future<void> fetchTheme(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String themeAppearance =
        prefs.getString(THEME_APPEARANCE) ?? 'system';
    final String themeColor = prefs.getString(THEME_COLOR) ?? 'greyscale';
    final String themeFont = prefs.getString(THEME_FONT) ?? 'jost';

    context.read<ThemeProvider>().changeThemeAppearence(themeAppearance);

    context.read<ThemeProvider>().changeThemeColor(themeColor);

    context.read<ThemeProvider>().changeThemeFont(themeFont);
  }

  Future<void> initializeOnesignal() async {
    OneSignal.initialize("56d01fad-2269-4680-aec4-e6e67a67e364");
    await OneSignal.Notifications.requestPermission(true);
  }

  @override
  Widget build(BuildContext context) {
    // Get text direction from general settings
    final isRTL =
        context.watch<CommonDataProvider>().generalSetting?.isRTL ?? false;
    final textDirection = isRTL ? TextDirection.rtl : TextDirection.ltr;

    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Salepro POS",
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Apply RTL to the entire app using builder
      builder: (context, child) {
        return Directionality(
          textDirection: textDirection,
          child: child ?? const SizedBox(),
        );
      },
      home: WelcomeScreen(),
      theme: lightTheme(
        color: getThemeColor(context),
        font: themeFonts[context.watch<ThemeProvider>().themeFont],
      ),
      // Dark theme not supported for now - always use light
      // darkTheme: darkTheme(
      //   color: getThemeColor(context),
      //   font: themeFonts[context.watch<ThemeProvider>().themeFont],
      //   bg: AppColors.darkBG[getThemeColorKey(context)],
      // ),
      // themeMode: themeApperance[context.watch<ThemeProvider>().themeAppearence],
      themeMode: ThemeMode.light,
    );
  }
}
