import 'package:checked/features/attendance/ui/dashboard_screen.dart';
import 'package:checked/features/auth/ui/login_biometric_screen.dart';
import 'package:checked/features/auth/ui/register_screen.dart';
// import 'package:checked/features/auth/ui/waiting_approval_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// void main() {
//   runApp(const MyApp());
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  await initializeDateFormatting('fr_FR', null);
  Intl.defaultLocale = 'fr_FR';

  final String? token = prefs.getString('auth_token');
  
  runApp(CheckedApp(token: token)); 
}

class CheckedApp extends StatelessWidget {
  const CheckedApp({super.key, this.token});

  final String? token;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Checked',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => InitialScreen(token: token),
        '/register': (context) => const RegisterScreen(),
        '/biometric': (context) => const LoginBiometricScreen(),
        '/dashboard': (context) {
          try {
            final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
            final userName = args?['name'] ?? 'Utilisateur';
            debugPrint('Building dashboard for $userName');
            return DashboardScreen(userName: userName);
          } catch (e) {
            debugPrint('Error building dashboard: $e');
            return Scaffold(body: Center(child: Text('Error: $e')));
          }
        },
      },
    );
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key, this.token});

  final String? token;

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.token != null && widget.token!.isNotEmpty) {
        navigatorKey.currentState!.pushReplacementNamed('/biometric');
      } else {
        navigatorKey.currentState!.pushReplacementNamed('/register');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}










class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Checked',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: RegisterScreen(),
      routes: {
        '/login': (context) => const RegisterScreen(),
      },
    );
  }
}
