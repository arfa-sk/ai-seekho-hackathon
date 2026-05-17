import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:xidmat_app/core/theme/app_theme.dart';
import 'package:xidmat_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:xidmat_app/features/home/presentation/screens/home_screen.dart';
import 'package:xidmat_app/features/auth/presentation/screens/login_screen.dart';
import 'package:xidmat_app/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:xidmat_app/features/booking/presentation/screens/intent_confirmation_screen.dart';
import 'package:xidmat_app/features/booking/presentation/screens/provider_profile_screen.dart';
import 'package:xidmat_app/features/history/presentation/screens/feedback_screen.dart';
import 'package:xidmat_app/features/history/presentation/screens/dispute_screen.dart';
import 'package:xidmat_app/features/history/presentation/screens/history_screen.dart';
import 'package:xidmat_app/features/booking/presentation/screens/provider_list_screen.dart';
import 'package:xidmat_app/features/booking/presentation/screens/booking_confirmation_screen.dart';
import 'package:xidmat_app/features/booking/presentation/screens/booking_detail_screen.dart';
import 'package:xidmat_app/features/tracking/presentation/screens/tracking_screen.dart';

import 'package:provider/provider.dart';
import 'package:xidmat_app/core/providers/booking_provider.dart';
import 'package:xidmat_app/core/providers/user_provider.dart';

import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase initialization: Use Web config for Web, Native config for Mobile
  if (Firebase.apps.isEmpty) {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyC0m_Tao1qUpglxl-G5f3709VzzkwynVyc",
          authDomain: "hackathon-app-fe165.firebaseapp.com",
          projectId: "hackathon-app-fe165",
          storageBucket: "hackathon-app-fe165.firebasestorage.app",
          messagingSenderId: "169165339541",
          appId: "1:169165339541:web:101842497dcbce8621d49c",
          measurementId: "G-PFYHL2LP1Q",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
  }
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const XidmatApp(),
    ),
  );
}

class XidmatApp extends StatelessWidget {
  const XidmatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xidmat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/profile-setup': (context) => const ProfileSetupScreen(),
        '/intent-confirmation': (context) => const IntentConfirmationScreen(),
        '/home': (context) => const HomeScreen(),
        '/providers': (context) => const ProviderListScreen(),
        '/provider-profile': (context) => const ProviderProfileScreen(),
        '/booking-detail': (context) => const BookingDetailScreen(),
        '/confirmation': (context) => const BookingConfirmationScreen(),
        '/tracking': (context) => const TrackingScreen(),
        '/history': (context) => const HistoryScreen(),
        '/feedback': (context) => const FeedbackScreen(),
        '/dispute': (context) => const DisputeScreen(),
      },
    );
  }
}
