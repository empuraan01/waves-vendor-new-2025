import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:waves_vendor/screens/polled_transactions.dart';
import 'package:waves_vendor/services/new_services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  GoogleSignInAccount? _currentUser;
  String? accessToken;

  @override
  void initState() {
    super.initState();
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
      setState(() {
        _currentUser = account;
      });
    });
    _googleSignIn.signInSilently();
  }

  Future<void> _handleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        accessToken = googleAuth.idToken;

        if (accessToken != null) {
          // Call the auth function and unpack the result
          final Map<String, dynamic> authResult =
              await VendorService().vendorLogin(googleToken: accessToken!);
          String userType = authResult['role'] as String;
          String? returnedToken = authResult['accessToken'] as String?;

          if (returnedToken != null) {
            await _storage.write(key: 'access_token', value: returnedToken);
          }

          // Optionally copy token to clipboard for debugging
          // Clipboard.setData(ClipboardData(text: accessToken));
          // print(accessToken);

          // Check user type
          if (userType == 'vendor' && returnedToken != null) {
            // Navigate to transactions page if user is authorized as vendor
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PolledTransactions()));
          } else {
            // Navigate to unauthorized screen if user is a guest or not authenticated
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => UnauthorizedScreen()));
          }
        } else {
          // If no access token, treat as unauthorized
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => UnauthorizedScreen()));
        }
      }
    } catch (error) {
      print("the error is $error");
      // Navigate to unauthorized screen in case of an error
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => UnauthorizedScreen()));
    }
  }

  Future<void> _handleSignOut() async {
    await _googleSignIn.disconnect();
    await _storage.delete(key: 'access_token'); // Add this line
    setState(() {
      accessToken = null;
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Screen'),
      ),
      body: Center(
        child: accessToken != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  ListTile(
                    leading: GoogleUserCircleAvatar(identity: _currentUser!),
                    title: Text(_currentUser!.displayName ?? ''),
                    subtitle: Text(_currentUser!.email),
                  ),
                  ElevatedButton(
                    onPressed: _handleSignOut,
                    child: const Text('LOGOUT'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const PolledTransactions()));
                    },
                    child: const Text('TRANSACTIONS'),
                  ),
                ],
              )
            : ElevatedButton(
                onPressed: _handleSignIn,
                child: const Text('SIGN IN WITH GOOGLE'),
              ),
      ),
    );
  }
}

class UnauthorizedScreen extends StatefulWidget {
  UnauthorizedScreen({super.key});

  @override
  State<UnauthorizedScreen> createState() => _UnauthorizedScreenState();
}

class _UnauthorizedScreenState extends State<UnauthorizedScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  GoogleSignInAccount? _currentUser;

  Future<void> _handleSignOut() async {
    await _googleSignIn.disconnect();
    await _googleSignIn.signOut();
    await _storage.delete(key: 'access_token');
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unauthorized Access'),
      ),
      body: Center(
        child: Column(
          children: [
            const Text(
              'You are not authorized as a vendor. Please sign out and sign in with the correct account.',
              style: TextStyle(fontSize: 18, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Go back'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _handleSignOut,
              child: const Text('LOGOUT'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
