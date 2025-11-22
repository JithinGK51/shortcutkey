import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/shortcut_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_drawer_widget.dart';
import 'widgets/drawer_controller.dart' as drawer_ctrl;
import 'services/ads_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Initialize ads service
  await AdsService().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ShortcutProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          final accentColor = AppTheme.getAccentColor(settings.accentColorIndex);
          return MaterialApp(
            title: 'Keyboard Shortcuts Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getLightTheme(accentColor),
            darkTheme: AppTheme.getDarkTheme(accentColor),
            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            localizationsDelegates: const [
              // Add localization delegates here
            ],
            supportedLocales: const [
              Locale('en', 'US'),
              // Add more locales
            ],
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final drawer_ctrl.CustomDrawerController _drawerController = drawer_ctrl.CustomDrawerController();

  @override
  Widget build(BuildContext context) {
    return AnimatedDrawerWidget(
      drawerController: _drawerController,
      child: Builder(
        builder: (context) {
          return HomeScreen(
            onMenuTap: () {
              _drawerController.toggle();
            },
          );
        },
      ),
    );
  }
}
