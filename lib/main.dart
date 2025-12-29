import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:myapp/daftar.dart';
import 'package:myapp/firebase_options.dart';
import 'package:myapp/landing.dart';
import 'package:myapp/login.dart';
import 'package:myapp/notification_service.dart';
import 'package:myapp/styles/theme.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:myapp/user_profile_provider.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/navigation_provider.dart';

// A simple splash screen to show while the app is loading.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

GoRouter _router(UserProfileProvider userProfileProvider) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const LandingScreen();
        },
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: '/daftar',
        builder: (BuildContext context, GoRouterState state) {
          return const DaftarPage();
        },
      ),
      GoRoute(
        path: '/home',
        builder: (BuildContext context, GoRouterState state) {
          return const BottomNavBar();
        },
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final bool isLoggedIn = userProfileProvider.isLoggedIn;
      final String location = state.matchedLocation;

      final isAuthRoute = location == '/login' || location == '/daftar';
      final isLandingRoute = location == '/';

      // If the user is logged in...
      if (isLoggedIn) {
        // ...and they are on the landing, login, or daftar page, redirect to home.
        if (isLandingRoute || isAuthRoute) {
          return '/home';
        }
      } 
      // If the user is NOT logged in...
      else {
        // ...and they are trying to access a protected route,
        // redirect them to the landing page.
        if (!isLandingRoute && !isAuthRoute) {
          return '/';
        }
      }

      // No redirect needed.
      return null;
    },
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  NotificationService.initialize();

  if (defaultTargetPlatform == TargetPlatform.iOS) {
    await NotificationService.requestIOSPermissions();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => UserProfileProvider()),
        ChangeNotifierProvider(create: (context) => NavigationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final userProfileProvider = Provider.of<UserProfileProvider>(context);
    
    // While the user profile is loading, show a splash screen.
    if (userProfileProvider.isLoading) {
      return const SplashScreen();
    }

    final router = _router(userProfileProvider);

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      title: 'WalkMate',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('id', ''),
      ],
    );
  }
}
