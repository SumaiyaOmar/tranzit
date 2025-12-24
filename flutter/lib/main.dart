import 'package:flutter/material.dart';
import 'package:tranzit/screens/splash_screen.dart';
import 'package:tranzit/screens/auth_screen.dart';
import 'package:tranzit/screens/login_screen.dart';
import 'package:tranzit/screens/signup_screen.dart';
import 'package:tranzit/screens/home_screen.dart';
import 'package:tranzit/screens/hospital_results_screen.dart';
import 'package:tranzit/screens/hospital_profile_screen.dart';
import 'package:tranzit/screens/appointment_confirmation_screen.dart';
import 'package:tranzit/screens/user_profile_screen.dart';
import 'package:tranzit/screens/appointment_history_screen.dart';
import 'package:tranzit/screens/contact_us_screen.dart';
import 'package:tranzit/screens/setting_screen.dart';
import 'package:tranzit/screens/change_password_screen.dart';

void main() {
  runApp(const TranzitApp());
}

class TranzitApp extends StatelessWidget {
  const TranzitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tranzit',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/hospital-results': (context) => const HospitalResultsScreen(),
        '/hospital-profile': (context) => const HospitalProfileScreen(),
        '/appointment-confirmation': (context) =>
            const AppointmentConfirmationScreen(),
        '/user-profile': (context) => const UserProfileScreen(),
        '/appointment-history': (context) => const AppointmentHistoryScreen(),
        '/contact-us': (context) => const ContactUsScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/change-password': (context) => const ChangePasswordScreen(),
      },
    );
  }
}
