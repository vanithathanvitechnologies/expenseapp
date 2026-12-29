import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api/api_config.dart';
import 'providers/auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/language_provider.dart';
import 'utils/app_theme.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/upgrade_plan_screen.dart';
import 'views/main_navigation_screen.dart';
import 'views/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.loadConfig();

  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'Thanvibiz Expense Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _showSplash
                  ? SplashScreen(
                      key: const ValueKey('splash_screen'),
                      onFinished: () {
                        if (mounted) {
                          setState(() => _showSplash = false);
                        }
                      },
                    )
                  : (auth.isAuthenticated
                      ? const MainNavigationScreen(
                          key: ValueKey('main_nav_screen'),
                        )
                      : (auth.isPlanExpired
                          ? const UpgradePlanScreen(
                              key: ValueKey('upgrade_plan_screen'),
                              isExpiredGate: true,
                            )
                          : const LoginScreen(
                              key: ValueKey('mobile_auth_screen'),
                            ))),
            ),
          );
        },
      ),
    );
  }
}
