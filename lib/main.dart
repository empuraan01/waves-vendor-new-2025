import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:waves_vendor/firebase_options.dart';
import 'package:waves_vendor/screens/login_screen.dart';
import 'package:waves_vendor/screens/polled_transactions.dart';
import 'services/services.dart';

Future<void> main() async {
  print('Application starting...');
  WidgetsFlutterBinding.ensureInitialized();
  print('Flutter binding initialized');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Error initializing Firebase: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionManager()),
      ],
      child: const MyApp(),
    ),
  );
  print('MyApp started');
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() {
    print('Creating MyApp state');
    return _MyAppState();
  }
}

class _MyAppState extends State<MyApp> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _isSignedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    print('Initializing MyApp state');
    super.initState();
    _checkSignInStatus();
  }

  Future<void> _checkSignInStatus() async {
    print('Checking sign-in status...');
    try {
      final GoogleSignInAccount? googleUser =
          await _googleSignIn.signInSilently();

      print(
          'Silent sign-in result: ${googleUser != null ? 'Success' : 'No user found'}');

      if (googleUser != null) {
        print('User found: ${googleUser.email}');
        setState(() {
          _isSignedIn = true;
          _isLoading = false;
        });
        print('State updated: SignedIn=$_isSignedIn, Loading=$_isLoading');

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PolledTransactions(),
          ),
        );
        print('Navigated to PolledTransactions screen');
      } else {
        print('No user found, staying on login screen');
      }
    } catch (e) {
      print('Error during sign-in check: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Building MyApp widget');
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
