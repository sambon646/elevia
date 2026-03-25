import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/programs_screen.dart';
import 'screens/meditations_screen.dart';
import 'screens/coach_ai_screen.dart';
import 'screens/video_call_screen.dart';
import 'screens/human_coach_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
        GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/programs',
          builder: (context, state) => const ProgramsScreen(),
        ),
        GoRoute(
          path: '/meditations',
          builder: (context, state) => const MeditationsScreen(),
        ),
        GoRoute(
          path: '/coach-ai',
          builder: (context, state) => const CoachAIScreen(),
        ),

        // Video call and coaching routes
        GoRoute(
          path: '/call',
          builder: (context, state) => const VideoCallScreen(),
        ),
        GoRoute(
          path: '/human-coach',
          builder: (context, state) => const HumanCoachScreen(),
        ),
      ],
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>(
          create: (_) {
            final provider = LocaleProvider();
            provider.loadLocale();
            return provider;
          },
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'ELEVIA',

            theme: ThemeData(primarySwatch: Colors.blue),

            locale: localeProvider.locale,

            supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],

            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            routerConfig: router,
          );
        },
      ),
    );
  }
}
