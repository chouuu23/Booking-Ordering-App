import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'welcome_screen_2.dart';


void main() {
  runApp(const AUBApp());
}

class AUBApp extends StatelessWidget {
  const AUBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ACLEDA University of Business',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        fontFamily: 'KhmerMool1', // អាចបន្ថែម font Khmer នៅ pubspec.yaml
      ),
      home: const SplashScreen(),
    );
  }
}

/// ---------------- Splash Screen ----------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MojiFoodApp()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 140,
              child: Image.asset(
                'assets/images/Logo.jpg',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.school, size: 120, color: Colors.teal),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Moji Food',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.teal),
          ],
        ),
      ),
    );
  }
}

/// ---------------- Home Screen ----------------
// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("ACLEDA University of Business"),
//         centerTitle: true,
//       ),
//       body: const Center(
//         child: Text(
//           "Welcome to ACLEDA University of Business",
//           style: TextStyle(fontSize: 20),
//         ),
//       ),
//     );
//   }
// }
// lib/main.dart




class MojiFoodApp extends StatelessWidget {
  const MojiFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moji Food',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFFF7A00),
        scaffoldBackgroundColor: const Color(0xFFF7F3F1),
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isRegister = true;
  bool _passwordVisible = false;

  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
  if (!_formKey.currentState!.validate()) return;

  // Optional: still collect data if needed
  final username = _usernameCtrl.text.trim();
  final email = _emailCtrl.text.trim();
  final pwd = _passwordCtrl.text;

  // Navigate to Welcome Screen
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
  );
}


  @override
  Widget build(BuildContext context) {
    final topAreaHeight = MediaQuery.of(context).size.height * 0.36;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background rounded top area
            Column(
              children: [
                Container(
                  height: topAreaHeight,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD9B3),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Stack(
                      children: [
                        // Skip button top-right
                        Positioned(
                          right: 8,
                          top: 8,
                          child: TextButton(
                            onPressed: () {
                              // skip action
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Skipped')));
                            },
                            child: const Text(
                              'Skip',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                        // Title and logo
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 8),
                              const Text(
                                'MOJI FOOD',
                                style: TextStyle(
                                  fontSize: 30,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFCC6A2F),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Circular logo
                              Container(
                                width: 110,
                                height: 110,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(color: Color(0xFF2E9AFE).withOpacity(0.9), width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/Logo.jpg',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.restaurant_menu, size: 48, color: Colors.orange)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // The rest blank to allow card to overlay
                Expanded(child: Container(color: Colors.transparent)),
              ],
            ),

            // White card
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: topAreaHeight - 40, left: 18, right: 18),
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & subtitle
                          Text(
                            _isRegister ? 'Register or login' : 'Login',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Register now you will get Discount',
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                          const SizedBox(height: 14),

                          // Form
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // Username (only shown when registering)
                                if (_isRegister) ...[
                                  TextFormField(
                                    controller: _usernameCtrl,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: 'Username',
                                    ),
                                    validator: (v) {
                                      if (_isRegister && (v == null || v.trim().isEmpty)) {
                                        return 'Please enter username';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Email
                                TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: 'Email',
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) return 'Please enter email';
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) return 'Invalid email';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                // Password
                                TextFormField(
                                  controller: _passwordCtrl,
                                  obscureText: !_passwordVisible,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    hintText: 'Password',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _passwordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: Colors.black54,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _passwordVisible = !_passwordVisible;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'Please enter password';
                                    if (v.length < 6) return 'Password must be at least 6 characters';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),

                                // Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _submit,
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 6,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                    ),
                                    child: Ink(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFB8A3A), Color(0xFFE96B2E)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text(
                                          _isRegister ? 'Register' : 'Login',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // Toggle link
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isRegister ? 'Already have an account? ' : 'Don\'t have an account? ',
                                      style: const TextStyle(fontSize: 13, color: Colors.black54),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isRegister = !_isRegister;
                                        });
                                      },
                                      child: Text(
                                        _isRegister ? 'Login' : 'Register',
                                        style: const TextStyle(fontSize: 13, color: Color(0xFFFF7A00), fontWeight: FontWeight.w700),
                                      ),
                                    )
                                  ],
                                ),

                                const SizedBox(height: 14),

                                // Terms
                                const Text(
                                  'By continuing, you agree to Foodgo\'s Terms & Condition and Privacy Policy.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Optional floating action or bottom decoration can go here
          ],
        ),
      ),
    );
  }
}


